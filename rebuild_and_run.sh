#!/bin/bash
# Rebuild gem5, then run all VC configs (no bases) into new tagged folders.
# Run from ~/GEM5_ECE56500_FALL2026_WIB

TAG=${1:-$(date +%m%d_%H%M)}   # folder suffix; pass your own: ./rebuild_and_run.sh v2

GEM5=./build/ECE565-X86/gem5.opt
CFG=configs/spec/spec_victim_cache_config.py
COMMON="--cpu-type=X86MinorCPU --caches --l2cache --enable-fast-forward --enable-victim-cache"

BENCHMARKS=(lbm_s mcf_s bwaves_s exchange2_s nab_s)
MAX_JOBS=4

# ---- rebuild (assignment says max -j4 on shared servers) ----
echo "building gem5..."
if ! scons-3 USE_HDF5=0 -j4 $GEM5; then
    echo "BUILD FAILED - not running anything"
    exit 1
fi
echo "build done"

mkdir -p logs

run() {
    local outdir=$1; shift
    rm -rf "$outdir"
    while [ "$(jobs -rp | wc -l)" -ge "$MAX_JOBS" ]; do sleep 5; done
    echo "start $outdir"
    $GEM5 -d "$outdir" $CFG $COMMON "$@" > "logs/$outdir.log" 2>&1 &
}

for b in "${BENCHMARKS[@]}"; do
    run ${b}_vc16_${TAG} -b $b --victim-policy=custom      --victim-entries=16
    run ${b}_vc64_${TAG} -b $b --victim-policy=custom      --victim-entries=64
    run ${b}_mx16_${TAG} -b $b --victim-policy=mostly_excl --victim-entries=16
    run ${b}_mx64_${TAG} -b $b --victim-policy=mostly_excl --victim-entries=64
done

wait
echo "all done (tag: $TAG)"