#!/usr/bin/env bash
# Usage: secure_opt_overhead.sh <outdir> [O0 O1 O2 O3 Os Oz Og]
# llvm_dma_cluster Secure 이미지를 -O 단계마다 전체 링크하고, DMA 보호 필요 비용 (memOverhead_total.md §2.1 분류) 을 센다.
#  - 링크: llvm_dma_cluster/scripts/build_secure.sh 의 -O0 만 바꾼 사본. NS 는 build/ns/ns.elf, ③ 생성물은 build/secure/gen 사본.
#  - 인라인되는 부분은 오브젝트 단위 ablation (소스 사본에서 호출 줄을 지우고 .text 합계 차이):
#      main.c  : Secure_DMA_LockAllChannels(); Secure_TZIC_Init(); dma_boot_config() 호출       -> 부팅(main.c 몫)
#      nsc.c   : NVIC_SetTargetState/SetPendingIRQ(SECURE_DMA_DOORBELL_IRQn) 3 곳               -> 완료 통지(인라인 몫)
#  - GTZC_IRQHandler 원래 부분: baseline 태그의 secure_nsc.c 를 같은 단계로 컴파일한 크기.
# 결과: <outdir>/opt_overhead.tsv. 레포 파일은 바꾸지 않는다.
set -euo pipefail
OUT=$1; shift; LEVELS=${*:-O0 O1 O2 O3 Os Oz Og}
REPO=/home/sysop/dma-tz; TOOLS=$REPO/llvm_dma_cluster
export NS_ELF=$TOOLS/build/ns/ns.elf
[ -f "$NS_ELF" ] && [ -d "$TOOLS/build/secure/gen" ] && [ -f "$TOOLS/build/secure0/secure_nsclib.o" ] \
  || { echo "llvm_dma_cluster/scripts/build_all.sh 먼저"; exit 1; }
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
export S_OUT=$OUT/dummy; source "$TOOLS/scripts/secure_common.sh"
SIZE=$GCC_BIN/arm-none-eabi-size
MAIN=$(ov "$PRJ_REL/Secure/Src/main.c"); NSC=$(ov "$PRJ_REL/Secure/Src/secure_nsc.c")
INC_S="-I$(dirname "$NSC")"

# ablation 소스 (패턴이 정확히 맞는지 개수로 확인)
mkdir -p "$OUT/src"
cnt() { grep -cE "$1" "$2"; }
[ "$(cnt '^\s*(Secure_DMA_LockAllChannels|Secure_TZIC_Init)\(\);|= dma_boot_config\(\);' "$MAIN")" = 3 ] || { echo "main.c 패턴 불일치"; exit 1; }
[ "$(cnt 'NVIC_(SetTargetState|SetPendingIRQ)\(SECURE_DMA_DOORBELL_IRQn\)' "$NSC")" = 3 ] || { echo "secure_nsc.c 패턴 불일치"; exit 1; }
sed -E -e 's/^(\s*)(Secure_DMA_LockAllChannels|Secure_TZIC_Init)\(\);/\1;/' -e 's/= dma_boot_config\(\);/= 0;/' "$MAIN" > "$OUT/src/main_abl.c"
sed -E 's/NVIC_(SetTargetState|SetPendingIRQ)\(SECURE_DMA_DOORBELL_IRQn\);/;/' "$NSC" > "$OUT/src/nsc_abl.c"
git -C "$REPO" show "baseline:$PRJ_REL/Secure/Src/secure_nsc.c" > "$OUT/src/nsc_base.c"

secs() { "$SIZE" -A "$1" | awk '$1 ~ /^\.text/ && $2>0 {print $1, $2}'; }   # 오브젝트의 .text* 섹션

for O in $LEVELS; do
  D=$OUT/$O; rm -rf "$D"; mkdir -p "$D/obj"; cp -r "$TOOLS/build/secure/gen" "$D/"
  sed -e "s/-g3 -O0 /-g3 -$O /" -e "s#^TOOLS=.*#TOOLS=$TOOLS#" "$TOOLS/scripts/build_secure.sh" > "$D/build_secure.sh"
  grep -q -- "-g3 -$O " "$D/build_secure.sh" || { echo "-O 치환 실패"; exit 1; }
  S_OUT=$D bash "$D/build_secure.sh" > "$D/build.log" 2>&1 || { tail -20 "$D/build.log"; exit 1; }
  CF="$S_ARCH -std=gnu11 -$O -ffunction-sections -fdata-sections -mcmse --specs=nano.specs $S_DEFS $S_INCS $INC_S"
  for s in main:"$MAIN" main_abl:"$OUT/src/main_abl.c" nsc:"$NSC" nsc_abl:"$OUT/src/nsc_abl.c" nsc_base:"$OUT/src/nsc_base.c"; do
    "$GCC" $CF -c "${s#*:}" -o "$D/obj/${s%%:*}.o"; secs "$D/obj/${s%%:*}.o" > "$D/${s%%:*}.secs"
  done
  python3 "$REPO/scripts/eval/map_sections.py" "$D/secure.elf.map" > "$D/map.tsv"
  "$SIZE" -A "$D/secure.elf" > "$D/size.txt"
  echo "== $O 빌드 완료"
done

python3 - "$OUT" $LEVELS <<'EOF'
import sys, re, collections
out, levels = sys.argv[1], sys.argv[2:]
def secs(p): return {l.split()[0]: int(l.split()[1]) for l in open(p)}
def tot(d): return sum(d.values())
def fn(d, name):            # .text.<name> 와 .constprop/.isra 변형 합
    return sum(v for k, v in d.items() if re.fullmatch(r"\.text(\.startup)?\.%s(\..*)?" % re.escape(name), k))
rows = collections.OrderedDict()
for O in levels:
    D = f"{out}/{O}"
    mp = collections.Counter(); objt = collections.Counter(); rod = collections.Counter()
    for l in open(f"{D}/map.tsv"):
        osec, isec, sz, obj = l.rstrip("\n").split("\t"); sz = int(sz)
        if osec == ".text":
            mp[isec] += sz; objt[obj.rsplit("/", 1)[-1]] += sz
        if osec == ".rodata": rod[isec] += sz
    size = {l.split()[0]: int(l.split()[1]) for l in open(f"{D}/size.txt") if l.startswith(".")}
    m, ma = secs(f"{D}/main.secs"), secs(f"{D}/main_abl.secs")
    n, na, nb = secs(f"{D}/nsc.secs"), secs(f"{D}/nsc_abl.secs"), secs(f"{D}/nsc_base.secs")
    r = collections.OrderedDict()
    # -O0 은 호출이 없어진 static 함수도 내보내므로 ablation 쪽에 남은 부팅 함수 (+그 NVIC 보조) 를 더한다. -O1 이상은 0.
    r["boot_main"]   = tot(m) - tot(ma) + fn(ma, "Secure_DMA_LockAllChannels") + fn(ma, "Secure_TZIC_Init") + \
                       (sum(v for k, v in ma.items() if "NVIC" in k) if fn(ma, "Secure_TZIC_Init") else 0)
    r["boot_mpcbb"]  = mp[".text.HAL_GTZC_MPCBB_ConfigMemAttributes"]
    r["boot_cfg"]    = objt["secure_dma_boot.o"]
    r["req_svc"]     = fn(na, "SECURE_dma_m2m_start_svc")
    r["req_init"]    = fn(na, "SECURE_dma_m2m_init") + fn(na, "Secure_TZIC_ArmGuardIrqOnce") + \
                       sum(v for k, v in na.items() if "NVIC" in k)
    r["req_veneer"]  = 16
    r["xfer_dma"]    = fn(na, "DMA1_Channel1_IRQHandler")
    r["xfer_gtzc"]   = fn(nb, "GTZC_IRQHandler")
    r["note_cmse"]   = objt["libgcc.a(cmse.o)"]
    r["note_inl"]    = tot(n) - tot(na)
    r["sec_req"]     = sum(r.values())
    r["cmp"] = sum(fn(na, f) for f in ("SECURE_dma_m2m_start", "verify_inst", "SECURE_dma_m2m_start_asm",
               "SECURE_dma_m2m_start_table", "verify_table", "verify_table_search", "SECURE_nop3")) \
               + rod.get(".rodata.g_dma_tbl", 0) + 32
    r["d8d11"] = fn(na, "GTZC_IRQHandler") - r["xfer_gtzc"] + fn(na, "prvTzicLog") + fn(na, "prvGuardDist") \
               + objt["secure_guard_bind.o"] + 16 + size.get(".gbind_zero_table", 0)
    r["s_text"] = size[".text"]
    r["s_flash"] = sum(size.get(k, 0) for k in (".isr_vector", ".text", ".rodata", ".init_array", ".fini_array",
                       ".data", ".gnu.sgstubs", ".gbind_zero_table"))
    r["s_bss"] = size[".bss"]; r["s_data"] = size[".data"]
    r["flash_total"] = r["sec_req"] + 394
    rows[O] = r
keys = list(next(iter(rows.values())).keys())
with open(f"{out}/opt_overhead.tsv", "w") as f:
    f.write("item\t" + "\t".join(levels) + "\n")
    for k in keys: f.write(k + "\t" + "\t".join(str(rows[O][k]) for O in levels) + "\n")
print(open(f"{out}/opt_overhead.tsv").read())
EOF
