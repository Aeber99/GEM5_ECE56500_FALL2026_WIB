#!/bin/bash
# Pull switch_cpus IPC from every run and write ipc_results.csv (opens in Excel)
# Run from ~/GEM5_ECE56500_FALL2026_WIB

BENCHMARKS=(lbm_s mcf_s bwaves_s exchange2_s nab_s)
CONFIGS=(base vc16 vc64 mx16 mx64)
OUT=ipc_results.csv

get_ipc() {
    local f=$1/stats.txt
    if [ -s "$f" ]; then
        # last dump's switch_cpus IPC
        awk '$1=="system.switch_cpus.ipc"{v=$2} END{print (v=="" ? "NA" : v)}' "$f"
    else
        echo "NA"
    fi
}

# header
{
    printf "benchmark"
    for c in "${CONFIGS[@]}"; do printf ",IPC_%s" "$c"; done
    for c in "${CONFIGS[@]:1}"; do printf ",norm_%s" "$c"; done
    printf "\n"
} > $OUT

for b in "${BENCHMARKS[@]}"; do
    vals=()
    for c in "${CONFIGS[@]}"; do
        vals+=("$(get_ipc ${b}_${c})")
    done
    base=${vals[0]}

    line="$b"
    for v in "${vals[@]}"; do line+=",$v"; done
    # IPC normalized to baseline
    for v in "${vals[@]:1}"; do
        if [[ "$base" == "NA" || "$v" == "NA" ]]; then
            line+=",NA"
        else
            line+=",$(awk -v a="$v" -v b="$base" 'BEGIN{printf "%.4f", a/b}')"
        fi
    done
    echo "$line" >> $OUT
done

column -s, -t $OUT 2>/dev/null || cat $OUT
echo
echo "saved to $OUT"