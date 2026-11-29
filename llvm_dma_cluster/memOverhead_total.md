# 논문 구현 전체 메모리 오버헤드 (baseline 대비, 클린 빌드)

`sumMemOver.md` 는 "자동 배치 vs 수동 배치" 의 차이만 다룬다. 이 문서는 **DMA 보호(논문 §3) 를 돌리는 데 실제로 필요한 코드·데이터 전부**
(중재자, ISR, 부팅 설정, 자동 배치, guard 블록, 커널 SVC 경로) 를 baseline 과 비교해 정리한다.

- 측정일 2026-11-29, 세 빌드 모두 클린 빌드
  - **baseline**: `git tag baseline` 을 별도 worktree 에서 `./build.sh clean && ./build.sh` (GCC 14.3, Secure -O0, NS -O1)
  - **현재 (최종 구성)**: `llvm_dma_cluster/scripts/build_all.sh` (자동 배치. Secure 는 GCC -O0, NS 는 clang -O2 Full LTO)
  - 참고: 현재 브랜치 GCC 프로젝트 `./build.sh clean && ./build.sh` (수동 배치)
- 다시 빌드한 `secure.elf`, `ns.elf` 는 a9b5a82 에 커밋된 것과 같다 (`git status` 변화 없음).
- 근거: `size -A`, 링커 map 의 입력 섹션 단위 크기 (`scripts/eval/map_sections.py`, `map_diff.py`). 모두 [실측: 정적]. 보드 실행 없음.

## 0. 먼저 알아둘 점: baseline 에 이미 중재자가 들어 있다

`baseline` 태그는 ST 원본 예제가 아니라 **작업 시작점 PoC** 다. `SECURE_dma_m2m_init/start`, `verify_inst`, DMA ISR,
`Secure_DMA_LockAllChannels`, `Secure_TZIC_Init` 이 이미 있다 (`baseline-original` 도 같은 PoC. ST v1.5.0 원본은
`~/STM32CubeL5` 7c246fa2 에 있다). 그래서

- **baseline 대비 차이 (§1)** 는 "PoC → 최종 구현" 동안 늘어난 양이다. 중재자 비용 전체가 아니다.
- **필요한 비용 전체 (§2)** 는 최종 빌드에서 DMA 보호에 필요한 함수·변수를 하나씩 골라 더한 값이다. 이것이 "DMA 보호가 없는 같은 시스템" 대비 오버헤드다.

ST 원본과 직접 비교하지 않은 이유: 원본은 FreeRTOS 버전과 MPU 사용 여부가 달라서, 커널 차이가 결과에 섞인다.

## 1. baseline 대비 차이 (섹션 단위)

### 1.1 Secure (같은 GCC 14.3 -O0 끼리 비교)

| 섹션 | baseline | 현재 (자동) | 차이 | 참고: 현재 GCC (수동) |
|---|---|---|---|---|
| `.text` | 9576 | 12664 | **+3088** | 11208 |
| `.rodata` | 80 | 160 | +80 | 144 |
| `.data` | 24 | 32 | +8 | 24 |
| `.gnu.sgstubs` (veneer, map 기준) | 112 (14 개) | 128 (16 개) | +16 | 128 |
| `.gbind_zero_table` | — | 16 | +16 | — |
| **Secure Flash 합계** (isr_vector, init/fini 포함) | **10328** | **13520** | **+3192** | 12024 |
| `.bss` | 10440 | 10448 | +8 | 10448 |
| `.gbind0/1` (Secure 데이터. 위치는 NS guard 블록 안) | — | 240 | Secure SRAM 은 0 | — |

`.text` +3088 의 내역 (map 입력 섹션 차이, 주요 항목):

| 늘어난 것 | B | 줄어든 것 | B |
|---|---|---|---|
| `dma_boot_config` + `prvSetTag` + `prvMaxTags` (자동 배치 부팅) | +912 | `SMPU_SetupProbeRegion` | −80 |
| `HAL_GTZC_MPCBB_ConfigMemAttributes` (guard MPCBB) | +492 | `SECURE_dma_m2m_busy` | −124 |
| TZIC 로그 D11 (`prvTzicLog`, `prvGuardDist`, `guard_bind_init`, `prvIsGuardBlock`) | +618 | `DMA1_Channel1_IRQHandler` (BLXNS → doorbell) | −80 |
| `SECURE_dma_m2m_start_table` + `verify_table(_search)` (비교 대상) | +372 | | |
| `SECURE_dma_m2m_start_svc`, `_start_asm` | +260 | | |
| `cmse_check_address_range` (libgcc, 상태 워드 검사) | +216 | | |
| `GTZC_IRQHandler` (D8 복구 +64, D11 +52) | +116 | | |
| NVIC 보조 (`SetTargetState`, `Set/ClearPendingIRQ`, -O0 static inline 사본) | +228 | | |
| `Secure_TZIC_ArmGuardIrqOnce` | +80 | | |
| `SECURE_dma_m2m_init` +40, `main` +20, `verify_inst` +14 | +74 | | |

### 1.2 Non-Secure

컴파일러가 달라서 (baseline GCC -O1, 현재 clang -O2 LTO) **섹션 합계를 빼서 비교하면 안 된다**. `.privileged_functions` 만 해도
25408 → 31424 B 로 6 KB 늘었는데, 대부분 컴파일러 차이다 [추정]. 그래서 NS 는 §2 에서 구성 요소별로 센다.
같은 GCC 끼리 비교하면 (baseline vs 현재 수동 빌드) 커널 쪽 증가는 `portasm.c` 의 SVC fast path **+20 B** 와 veneer stub +8 B 뿐이다.
나머지 증가분은 모두 데모 앱이다 (태스크 3 개, 태스크 스택, 수동 배치 `s_dmaTaskMem` 1536 B).

## 2. DMA 보호에 필요한 비용 전체 (최종 빌드, 구성 요소 단위)

넣은 기준: 빼면 논문 §3 의 보호가 동작하지 않는 것, 또는 기본 빌드가 실제로 쓰는 경로 (NS 가 호출하는 NSC 는
`SECURE_dma_m2m_init`, `SECURE_dma_m2m_start_svc` 둘뿐이다. ns.elf 의 thunk 와 호출 위치로 확인).

### 2.1 Secure (GCC -O0)

| 분류 | 구성 요소 | Flash B | SRAM B | 출처 |
|---|---|---|---|---|
| 부팅 | `Secure_DMA_LockAllChannels` (TZSC: DMA 채널 Secure) | 212 | | [실측: map] |
| 부팅 | `Secure_TZIC_Init` 92 + 이 함수용 NVIC 보조 3 개 (main.c 사본) 204 | 296 | | [실측: map] |
| 부팅 | `HAL_GTZC_MPCBB_ConfigMemAttributes` (guard 블록 MPCBB Secure) | 492 | | [실측: map] |
| 부팅 | `dma_boot_config` 804 + `prvSetTag` 64 + `prvMaxTags` 44 (manifest → S-MPU 태그, MPCBB) | 912 | | [실측: map] |
| 부팅 | `g_dma_boot_status` | | 4 | [실측: map] |
| 요청 | `SECURE_dma_m2m_start_svc` (중재자: TTAT×2, TTT×2, DMA 시작) | 130 | | [실측: map] |
| 요청 | `SECURE_dma_m2m_init` 256 + `Secure_TZIC_ArmGuardIrqOnce` 80 | 336 | | [실측: map] |
| 요청 | NVIC 보조 4 개 (`ClearTargetState`, `SetPriority`, `EnableIRQ`, `ClearPendingIRQ`) | 316 | | [실측: map] |
| 요청 | NSC veneer 2 개 | 16 | | [실측: map] |
| 요청 | `s_busy`, `s_ns_status` | | 5 | [실측: map] |
| 전송 | `DMA1_Channel1_IRQHandler` (완료·오류 시 채널 정지) | 112 | | [실측: map] |
| 전송 | `GTZC_IRQHandler` 중 원래 부분 (TZIC → 채널 정지) | 52 | | [실측: baseline 크기] |
| 완료 통지 | `cmse_check_address_range` (NS 상태 워드 검사) | 216 | | [실측: map] |
| 완료 통지 | `NVIC_SetTargetState` 108 + `__NVIC_SetPendingIRQ` 60 (doorbell) | 168 | | [실측: map] |
| | **Secure 소계** | **3258** | **9** | |

- 부팅 1912 B, 요청 798 B, 전송 164 B, 완료 통지 384 B.
- Secure 힙과 스택은 늘지 않는다. SVC 경로에서는 DMA 태스크가 Secure context 를 할당하지 않고 (VERIFY_LOG #33 에서 보드로 PSP_S = 0 확인 [실측]),
  중재자는 push 가 없는 naked asm 이다 (소스 확인 [아키텍처 도출]).
- 완료 통지 (doorbell, gap E) 는 논문에 없는 구현 선택이다. 그래도 NS 가 완료를 알려면 어떤 방식이든 필요해서 필요 비용에 넣었다.

### 2.2 Non-Secure (clang -O2 LTO)

| 분류 | 구성 요소 | Flash B | SRAM B | 출처 |
|---|---|---|---|---|
| 커널 | `SVC_Handler` 의 DMA fast path (asm, GCC 빌드에서도 같은 +20) | 20 | | [실측: map 차이] |
| 커널 | NSC 로의 long-branch thunk (lld) | 10 | | [실측: nm] |
| 완료 통지 | doorbell ISR `DFSDM1_FLT3_IRQHandler` | 100 | | [실측: nm] |
| 완료 통지 | `s_dmaStatusWord` | | 4 | [실측: nm] |
| 자동 배치 | `g_dma_manifest` (머리 12 + 8 칸 × 20) | 172 | | [실측: nm] |
| 자동 배치 | `.dma_zero_table` 16 + `dma_zero_clusters()` 76 | 92 | | [실측: map, nm] |
| 배치 | guard 블록 2 × 256 (MPCBB Secure. NS 데이터를 둘 수 없음) | | 512 | [실측: map] [논문] |
| 배치 | cluster 앞 칸 중 채우지 못한 부분 (c0 27 + c1 96) | | 123 | [실측: map, `dma_clusters.ld`] |
| | **NS 소계** | **394** | **639** | |

- 태스크 코드 (`vDmaTaskA/B`), 공격 시험 (`App_DmaAttackTests`), 태스크 스택, `xRegions` 표는 앱이므로 넣지 않았다.
- `svc #110` 호출 위치 (2 B × 요청 지점 수), 앱 init 의 doorbell NVIC 설정, `SECURE_dma_m2m_init` 호출은 LTO 로 앱 코드에 섞여서 따로 세지 않았다 (각각 수 B 수준 [추정]).

### 2.3 하드웨어 자원

| 자원 | 사용량 | 한도 | 출처 |
|---|---|---|---|
| S-MPU region | cluster 당 1 (지금 2, RNR4–5) | 8 (태그용 RNR4–7 = 4) | [실측] [논문] |
| MPCBB 블록 | guard 당 1 × 256 B (지금 2) | SRAM1 블록 수 | [실측] |
| NS-MPU region | 태스크당 +1 (앱 구조 때문. `sumMemOver.md` §2.4) | `portNUM_CONFIGURABLE_REGIONS` 3 | [실측] |
| NVIC | doorbell 용 미사용 IRQ 1 개 (105, DFSDM1_FLT3) | | [실측] |

### 2.4 합계

| | Flash | SRAM |
|---|---|---|
| Secure | 3258 | 9 |
| Non-Secure | 394 | 639 |
| **필요 비용 합계** | **3652 B** | **648 B** |

이 중 태스크 수에 따라 늘어나는 것은 guard 256 B + cluster 앞 칸 낭비 (0–224 B [추정], `sumMemOver.md` §2.1) + S-MPU 1 개뿐이다.
나머지는 태스크 수와 관계없는 고정 비용이다. 단 `dma_boot_config` 는 반복문이라 코드 크기가 일정하고, manifest 는 8 칸 고정이다.

## 3. 빌드에는 있지만 필요 비용에서 뺀 것

| 분류 | 구성 요소 | Flash B | SRAM B | 비고 |
|---|---|---|---|---|
| 비교 대상·측정용 | `SECURE_dma_m2m_start` 240 + `verify_inst` 50 (C 중재자) | 290 | | NS 호출 없음 |
| 비교 대상·측정용 | `SECURE_dma_m2m_start_asm` | 130 | | NS 호출 없음 |
| 비교 대상·측정용 | 테이블 방식 `start_table` 240 + `verify_table` 36 + `verify_table_search` 96 + `g_dma_tbl` 64 | 436 | | CLAUDE.md: 비교 대상으로 유지 |
| 비교 대상·측정용 | `SECURE_nop3` (빈 NSC) | 126 | | 측정 전용 |
| 비교 대상·측정용 | veneer 4 개 | 32 | | |
| 확장 D8 | `GTZC_IRQHandler` 위반 뒤 복구 (s_busy 해제, NS 통지) | 64 | | 없으면 NS 태스크가 계속 기다림 [실측: 보드 4단계] |
| 확장 D11 | TZIC 로그: `prvTzicLog` 300, `prvGuardDist` 58, GTZC +52, `guard_bind_init` 136, `prvIsGuardBlock` 124, rodata 16, `.gbind_zero_table` 16 | 702 | 0 | 로그 240 B 는 guard 안에 있어 SRAM 추가 없음 |
| 감사용 | `g_tzic_sr3_at_arm` | | 4 | GDB 로만 읽음. `EVAL_MEM` 이면 빠짐 |
| | **합계** | **1780** | **4** | |

- D8 은 실제로는 필요하다고 볼 수도 있다. 논문 §3.4 는 "채널을 멈춘다" 까지만 요구하므로 여기서는 확장으로 분류했다. 필요 비용에 넣으면 Flash 는 3716 B 가 된다.
- `sumMemOver.md` §2.3 은 `guard_bind_init` 을 자동 배치 비용에 넣었다. 이 함수는 guard 안의 Secure 데이터 (D11) 를 검증하고 0 으로 채우는 함수라서, 여기서는 D11 로 옮겼다.

Secure `.text` 12664 B 를 나누면: 필요 3242 (veneer 16 B 는 `.gnu.sgstubs` 에 있으므로 뺌) + 비교·측정 918 + D8/D11 734 + **나머지 7770 B**.
나머지는 HAL, startup, FreeRTOS Secure context, Secure 힙, libc, LED 예제 등 DMA 보호와 관계없는 코드다.

## 4. -O0 의 영향 (Secure)

Secure 는 CubeIDE 기본값 -O0 로 빌드한다. 같은 소스를 다시 컴파일해 함수 크기를 쟀다 (`scripts/eval/secure_opt_sizes.sh`, [실측: 오브젝트]):

| 함수 | -O0 | -O1 | -Os |
|---|---|---|---|
| `dma_boot_config` (+ 보조 2 개, -O1 부터 인라인) | 912 | 456 | 408 |
| `HAL_GTZC_MPCBB_ConfigMemAttributes` | 492 | 304 | 228 |
| `SECURE_dma_m2m_init` (+ ArmGuard, NVIC 보조 인라인) | 256 + 80 + 316 | 316 | 300 |
| `DMA1_Channel1_IRQHandler` | 112 | 80 | 76 |
| `SECURE_dma_m2m_start_svc` (asm) | 130 | 126 | 126 |

- -O0 에서는 CMSIS `static inline` NVIC 보조 함수가 번역 단위마다 따로 생긴다 (필요 비용 안에 688 B). -O1 부터는 호출한 곳에 인라인된다.
- `main.c` 의 부팅 함수는 -O1 부터 `main` 에 인라인되어 따로 셀 수 없다. 그래서 -Os 의 필요 비용 합계는 내지 않았다.
  위 표의 분리 가능한 항목만 보면 2298 B → 1138 B (−50 %) 다. 전체로도 Secure 필요 비용이 절반 가까이 줄 것으로 본다 [추정].

## 5. 요약

- 논문 구현에 필요한 메모리: **Flash 3652 B (Secure 3258 + NS 394), SRAM 648 B (Secure 9 + NS 639)**. GCC -O0 Secure 기준.
- SRAM 은 거의 전부 guard 블록 512 B (논문 설계상 고정, 태스크당 256 B) 와 배치 낭비 123 B 다. Secure SRAM 은 9 B 뿐이다.
- Flash 의 절반 이상 (1912 B) 이 부팅 때 한 번 도는 설정 코드다. 요청마다 도는 중재자 자체는 130 B 다.
- baseline 대비 Secure Flash 는 +3192 B 다. 이 수치에는 비교·측정용 코드와 D8/D11 확장이 들어 있고, baseline 에 이미 있던 PoC 중재자는 빠져 있다. 그래서 "필요 비용" 으로 쓰면 안 된다.
- Secure `.text` 12.6 KB 중 DMA 보호 몫은 3.2 KB 다. 나머지 7.8 KB 는 원래 있던 Secure 펌웨어다.

## 재현

```bash
SP=<scratch>; git worktree add --detach $SP/wt_baseline baseline
(cd $SP/wt_baseline && ./build.sh clean && ./build.sh)
./build.sh clean && ./build.sh                       # 현재 GCC (수동) + ⓪ import library
(cd llvm_dma_cluster && bash scripts/build_all.sh)   # 현재 자동 배치
M=scripts/eval/map_sections.py
python3 $M $SP/wt_baseline/<P>/Secure/Debug/FreeRTOS_SecureIOToggle_TrustZone_Secure.map > base_s.tsv
python3 $M llvm_dma_cluster/build/secure/secure.elf.map > llvm_s.tsv
python3 $M llvm_dma_cluster/build/ns/ns.elf.map lld > llvm_ns.tsv
python3 scripts/eval/map_diff.py base_s.tsv llvm_s.tsv
bash scripts/eval/secure_opt_sizes.sh Os $SP/os      # -O 영향
```
`<P>` = `Projects/STM32L562E-DK/Applications/FreeRTOS/FreeRTOS_SecureIOToggle_TrustZone/STM32CubeIDE`.
