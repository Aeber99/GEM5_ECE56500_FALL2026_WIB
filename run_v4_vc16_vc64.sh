#!/bin/bash
# Version 4: custom victim cache only, 16 and 64 entries, all 5 benchmarks.
# Run from your gem5 root (e.g. ~/GEM5_ECE56500_FALL2026_WIB):
#   chmod +x run_v4_vc16_vc64.sh
#   nohup ./run_v4_vc16_vc64.sh > v4_runs.log 2>&1 &

GEM5=./build/ECE565-X86/gem5.opt
CONFIG=configs/spec/spec_victim_cache_config.py
BENCHMARKS="lbm_s mcf_s bwaves_s exchange2_s nab_s"
ENTRIES="16 64"
MAX_JOBS=4   # shared server: keep parallel runs low

mkdir -p logs_v4

for entries in $ENTRIES; do
  for b in $BENCHMARKS; do
    # wait if MAX_JOBS runs are already going
    while [ "$(jobs -rp | wc -l)" -ge "$MAX_JOBS" ]; do
      sleep 30
    done

    outdir="${b}_v4_vc${entries}"
    echo "Starting $outdir"
    $GEM5 -d "$outdir" $CONFIG \
      --cpu-type=X86MinorCPU -b "$b" --caches --l2cache --enable-fast-forward \
      --enable-victim-cache --victim-policy=custom --victim-entries="$entries" \
      > "logs_v4/${outdir}.log" 2>&1 &
  done
done

wait
echo "All v4 runs done."