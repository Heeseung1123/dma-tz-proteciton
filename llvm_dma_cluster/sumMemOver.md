# 자동 배치(LLVM DMA Cluster) 메모리 오버헤드 요약

기준: 수동 배치 baseline (`app_freertos.c` 원본 `dma_task_mem_t`, `aligned(256)` struct) 대비, 현재 빌드 (commit a9b5a82, `build/ns/ns.elf`, `build/secure/secure.elf`).
DMA 태스크 2개 (Task A, Task B) + 공유 버퍼 1개 (Task B cluster 끝에 host).
"오버헤드" = DMA 보호 때문에 추가로 드는 메모리. 버퍼와 태스크 globals 자체는 제외.
상세 원인 분석은 `resultMemoryAuto.md` §2–§3.

## 1. 한눈에 보기

| 자원 | 수동 배치 | 자동 배치 | 차이 | 출처 |
|---|---|---|---|---|
| **NS SRAM** | 1152 B | 635 B | **−517 B (−45 %)** | [실측: map] |
| NS Flash | 0 | 264 B | +264 B | [실측: nm/size] |
| Secure Flash (`.text`, GCC -O0) | 11208 B | 12016 B | +808 B (부팅 시 manifest 검증) | [실측: size] |
| Secure SRAM (`.data`) | 24 B | 32 B | +8 B | [실측: size] |
| S-MPU region | 2 | 2 | 0 | [실측] |
| NS-MPU configurable region | 태스크당 1 | 태스크당 2 | +1 / 태스크 (앱 구조 탓, §2.4) | [실측] |
| 런타임 (mediator, context 전환 명령열) | 44 / 7 / 11 명령 | 같음 | 0 | [실측: tests T5] |

Secure `.text` 실제 값은 12664 B 다. 위 표는 배치와 무관한 두 항목을 뺀 값이다: `GTZC_IRQHandler` 복구 코드 64 B (D8), TZIC 로그 기록 코드 584 B (D11, §3).

## 2. 항목별 원인

### 2.1 NS SRAM: 1152 B → 635 B
| 항목 | 수동 | 자동 | 원인 |
|---|---|---|---|
| guard 블록 (MPCBB 256 B × 2) | 512 | 512 | 설계상 고정 비용 [논문] |
| globals 를 256 B 로 채운 패딩 | 488 (2 × 244) | 0 | 수동은 cluster 를 256 B 경계에서 시작시키려고 globals 를 `raw[256]` 로 채움 |
| `aligned(256)` 배열 앞 정렬 구멍 | 152 | 0 | 수동은 일반 `.bss` 중간에서 0x2001b568 → 0x2001b600 으로 정렬 |
| cluster 앞 칸 중 못 채운 부분 | — | 123 (c0 27 + c1 96) | 자동은 앞 칸을 다른 NS `.bss` 객체로 채우지만, 맞는 크기의 작은 객체가 부족함 |
| **합계** | **1152** | **635** | |

- 자동 배치는 cluster 를 NS SRAM 맨 앞(0x20018000, 이미 256 B 경계)에 두고, 각 cluster 앞 빈 칸(c0 160 B, c1 192 B)을 1차 링크 map 의 작은 `.bss` 객체로 채운다 (`build/ns/gen/dma_clusters.ld` 의 `__dmacN_pre_*`).
- 남는 123 B 의 원인: 채울 수 있는 후보는 `.bss.<이름>` 입력 섹션 16개뿐이다. FreeRTOS-MPU 커널 변수는 `privileged_data` 덩어리로 묶여 있어서 칸에 나눠 넣을 수 없다 [실측: 1차 map].
- 이 낭비는 앱에 따라 다르다. 작은 `.bss` 객체가 많으면 0 에 가깝고, 최악은 cluster 당 256 − 32 = 224 B [추정].

### 2.2 NS Flash +264 B
| 항목 | 크기 | 비고 |
|---|---|---|
| `g_dma_manifest` (0x08040400) | 172 B | 머리 12 B + 8칸 × 20 B. 고정 8칸이라 cluster 2개여도 빈 6칸 120 B 포함 |
| `.dma_zero_table` | 16 B | cluster 2개 × (시작, 끝) |
| `dma_zero_clusters()` | 76 B | NOLOAD cluster 를 startup 에서 0 으로 채움 |

수동 배치에서는 주소가 Secure 쪽 상수였고, cluster 는 일반 `.bss` 라 startup 이 함께 지웠다. 그래서 이 세 가지가 없었다.

### 2.3 Secure Flash +808 B (부팅 1회 실행 코드)
- 수동: `SMPU_SetupTaskRegions` 가 주소를 상수로 갖고 S-MPU 2번, MPCBB 2번만 설정한다 (212 B).
- 자동: 주소를 NS 빌드가 정하므로, `dma_boot_config()` (804 B) 가 NS 의 manifest 를 Secure 로 복사해 검증한다. magic/version/count, 정렬과 범위, cluster 끼리 겹침을 검사한 뒤 S-MPU 와 MPCBB 를 설정한다. 보조 함수 `guard_bind_init` 136 B, `prvSetTag` 64 B, `prvMaxTags` 44 B 가 더해진다.
- -O0 영향이 크다: 같은 `secure_dma_boot.c` 를 -O1 로 빌드하면 456 B, -Os 로 빌드하면 408 B [실측: 오브젝트 크기].

### 2.4 NS-MPU region +1 / 태스크
- Task A: `s_taskA` (priv + dst struct) 1개, 공유 버퍼 1개. 공유 버퍼가 Task B cluster 에 있기 때문에 생긴 1개로, 공유 기능의 비용이다.
- Task B: `s_privB` 1개, dstB + 공유 1개. 둘 사이에 96 B 빈 칸이 있어 region 하나로 합칠 수 없다. Task A 처럼 struct 로 묶으면 1개가 된다.
- 둘 다 `portNUM_CONFIGURABLE_REGIONS` = 3 안에 든다 (`_Static_assert`).

## 3. 상쇄 효과: guard 블록에 Secure 데이터 배치 (D11)
- guard 512 B 중 240 B 를 Secure 객체가 쓴다: guard A @0x30018200 = `g_tzic_log0` 116 B + `g_tzic_sum` 8 B, guard B @0x30018500 = `g_tzic_log1` 116 B (`build/secure/gen/guard_pack_report.txt`).
- 이 로그를 Secure SRAM 에 두었다면 240 B 가 더 들었을 것이다. 실제 Secure `.bss` 는 10448 B 로 변함없다 [실측].
- 대가: Secure Flash +584 B (로그 기록 코드, -O0) + `.gbind_zero_table` 16 B.
- 남은 여유: `mode: "auto"` 로 바꾸면 `possible` 7개 (32 B) 를 guard 로 더 옮길 수 있다 (미적용).

## 4. 결론
- 같은 보호 수준(태스크당 guard 1개 + S-MPU 태그 1개)을 유지하면서 **NS SRAM 오버헤드가 45 % 줄었다** (1152 → 635 B). 수동 배치의 정렬 패딩 640 B 가 없어지고, 못 채운 앞 칸 123 B 가 새로 생겼다.
- 대신 **Flash 가 늘었다**: NS +264 B, Secure +808 B (-O0 기준. -Os 면 약 400 B 대 [추정]). 모두 부팅 시 한 번만 쓰는 데이터와 코드다.
- **요청마다, 태스크 전환마다 드는 비용은 늘지 않았다** (명령열이 baseline 과 같음). 사이클 수치는 보드 측정이 필요하다.
- guard 블록을 Secure 데이터 저장소로 재활용해 Secure SRAM 240 B 를 상쇄했다.
