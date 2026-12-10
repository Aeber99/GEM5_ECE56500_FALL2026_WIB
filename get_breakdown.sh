#!/bin/bash
# Pull the stats that explain the VC slowdown into breakdown.csv
# Run from ~/GEM5_ECE56500_FALL2026_WIB

BENCHMARKS=(lbm_s mcf_s bwaves_s exchange2_s nab_s)
CONFIGS=(base vc16 vc64 mx16 mx64)
OUT=breakdown.csv

# last value of a stat whose name ends with $2
stat() {
    awk -v s="$2" 'index($1, s) && substr($1, length($1)-length(s)+1)==s {v=$2} END{print (v=="" ? "NA" : v)}' "$1"
}

echo -e "benchmark\tconfig\tIPC\tL1D_misses\tL1D_avg_miss_lat_cycles\tVC_hits\tVC_misses\tlast_level_misses\tmem_reads\tWritebackClean_pkts" > $OUT

for b in "${BENCHMARKS[@]}"; do
  for c in "${CONFIGS[@]}"; do
    f=${b}_${c}/stats.txt
    [ -s "$f" ] || { echo -e "$b\t$c\tNA" >> $OUT; continue; }

    ipc=$(stat $f "switch_cpus.ipc")
    l1d_miss=$(stat $f "dcache.overallMisses::total")
    lat=$(stat $f "dcache.overallAvgMissLatency::total")
    # ticks -> cycles (2 GHz = 500 ticks/cycle)
    [ "$lat" != "NA" ] && lat=$(awk -v t="$lat" 'BEGIN{printf "%.1f", t/500}')

    if [ "$c" = "base" ]; then
        vc_hit="-"; vc_miss="-"
        ll_miss=$(stat $f "system.l2.overallMisses::total")
    else
        vc_hit=$(stat $f "system.l2.overallHits::total")
        vc_miss=$(stat $f "system.l2.overallMisses::total")
        ll_miss=$(stat $f "system.l3.overallMisses::total")
    fi

    mem=$(stat $f "mem_ctrls.readReqs")
    wbc=$(stat $f "tol2bus.transDist::WritebackClean")

    echo -e "$b\t$c\t$ipc\t$l1d_miss\t$lat\t$vc_hit\t$vc_miss\t$ll_miss\t$mem\t$wbc" >> $OUT
  done
done

column -t -s $'\t' $OUT
echo
echo "saved to $OUT (tab-separated, paste straight into Excel)"