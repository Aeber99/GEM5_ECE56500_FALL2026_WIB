#!/bin/bash
# Rerun baseline (no victim cache) for all 5 benchmarks.
# Deletes old <bench>_base folders first (they had the VC on by mistake).
# Run from ~/GEM5_ECE56500_FALL2026_WIB

GEM5=./build/ECE565-X86/gem5.opt
CFG=configs/spec/spec_victim_cache_config.py
COMMON="--cpu-type=X86MinorCPU --caches --l2cache --enable-fast-forward --disable-victim-cache"

BENCHMARKS=(lbm_s mcf_s bwaves_s exchange2_s nab_s)

MAX_JOBS=4

# don't run while the old sweep is still going (it would start the wrong base runs)
if pgrep -f run_vc_sweep.sh > /dev/null; then
    echo "run_vc_sweep.sh is still running - wait for it to finish (or kill it) first"
    exit 1
fi

mkdir -p logs

for b in "${BENCHMARKS[@]}"; do
    out=${b}_base
    rm -rf "$out" "logs/$out.log"
    while [ "$(jobs -rp | wc -l)" -ge "$MAX_JOBS" ]; do sleep 5; done
    echo "start $out"
    $GEM5 -d "$out" $CFG $COMMON -b $b > "logs/$out.log" 2>&1 &
done

wait
echo "all base runs done"