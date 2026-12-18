#!/bin/bash
# For each VC hardware config: rebuild gem5, then run the 5 benchmarks
# one at a time (nothing in parallel). No bases.
# Run from ~/GEM5_ECE56500_FALL2026_WIB
# Usage: ./rebuild_per_config.sh v3

TAG=${1:-$(date +%m%d_%H%M)}

GEM5=./build/ECE565-X86/gem5.opt
CFG=configs/spec/spec_victim_cache_config.py
COMMON="--cpu-type=X86MinorCPU --caches --l2cache --enable-fast-forward --enable-victim-cache"

BENCHMARKS=(lbm_s mcf_s bwaves_s exchange2_s nab_s)

# name | extra flags
CONFIGS=(
  "vc16|--victim-policy=custom --victim-entries=16"
  "vc64|--victim-policy=custom --victim-entries=64"
  "mx16|--victim-policy=mostly_excl --victim-entries=16"
  "mx64|--victim-policy=mostly_excl --victim-entries=64"
)

mkdir -p logs

for entry in "${CONFIGS[@]}"; do
    name=${entry%%|*}
    flags=${entry#*|}

    echo "===== $name: building gem5 ====="
    if ! scons-3 USE_HDF5=0 -j4 $GEM5 > "logs/build_${name}_${TAG}.log" 2>&1; then
        echo "BUILD FAILED for $name - see logs/build_${name}_${TAG}.log"
        exit 1
    fi
    echo "build done for $name"

    for b in "${BENCHMARKS[@]}"; do
        out=${b}_${name}_${TAG}
        rm -rf "$out"
        echo "start $out"
        $GEM5 -d "$out" $CFG $COMMON -b $b $flags > "logs/$out.log" 2>&1   # one at a time
        echo "done  $out"
    done

    echo "===== $name done ====="
done

echo "all done (tag: $TAG)"