#!/bin/bash
# Victim cache sweep: custom VC (64,16), mostly_excl (64,16), baseline (no VC)
# Run from ~/GEM5_ECE56500_FALL2026_WIB

GEM5=./build/ECE565-X86/gem5.opt
CFG=configs/spec/spec_victim_cache_config.py
COMMON="--cpu-type=X86MinorCPU --caches --l2cache --enable-fast-forward"

BENCHMARKS=(lbm_s mcf_s bwaves_s exchange2_s nab_s)

MAX_JOBS=4   # how many gem5 runs at once (set to 1 to run one at a time)

mkdir -p logs

run() {
    local outdir=$1; shift
    if [ -s "$outdir/stats.txt" ]; then
        echo "skip $outdir (stats.txt already exists)"
        return
    fi
    # wait for a free slot
    while [ "$(jobs -rp | wc -l)" -ge "$MAX_JOBS" ]; do sleep 5; done
    echo "start $outdir"
    $GEM5 -d "$outdir" $CFG $COMMON "$@" > "logs/$outdir.log" 2>&1 &
}

for b in "${BENCHMARKS[@]}"; do
    # custom victim cache
    run ${b}_vc64 -b $b --enable-victim-cache --victim-policy=custom --victim-entries=64
    run ${b}_vc16 -b $b --enable-victim-cache --victim-policy=custom --victim-entries=16
    # mostly_excl victim cache
    run ${b}_mx64 -b $b --enable-victim-cache --victim-policy=mostly_excl --victim-entries=64
    run ${b}_mx16 -b $b --enable-victim-cache --victim-policy=mostly_excl --victim-entries=16
    # baseline, no victim cache
    run ${b}_base -b $b
done

wait
echo "all done"