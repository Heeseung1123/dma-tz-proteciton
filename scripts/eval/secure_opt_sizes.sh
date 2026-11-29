#!/usr/bin/env bash
# Usage: secure_opt_sizes.sh O0|O1|Os <outdir>  -- recompile the Secure objects holding DMA-protection code at that -O level, print per-function .text sizes.
set -euo pipefail
TOOLS=/home/sysop/dma-tz/llvm_dma_cluster
source "$TOOLS/scripts/secure_common.sh"
OPT=$1; OUT=$2; mkdir -p "$OUT"
CFLAGS="$S_ARCH -std=gnu11 -$OPT -ffunction-sections -fdata-sections -mcmse --specs=nano.specs $S_DEFS $S_INCS"
for r in "${S_SRCS_REL[@]}"; do
  case "$r" in *Secure/Src/secure_nsc.c|*Secure/Src/main.c|*stm32l5xx_hal_gtzc.c) ;; *) continue;; esac
  "$GCC" $CFLAGS -c "$(ov "$r")" -o "$OUT/$(basename "$r" .c).o"
done
for r in "${S_ADD_C[@]}"; do "$GCC" $CFLAGS -c "$TOOLS/$r" -o "$OUT/$(basename "$r" .c).o"; done
for o in "$OUT"/*.o; do "$GCC_BIN/arm-none-eabi-size" -A "$o" | awk -v f="$(basename "$o" .o)" '$1 ~ /^\.text\./ && $2>0 {sub(/^\.text\./,"",$1); print f, $1, $2}'; done
