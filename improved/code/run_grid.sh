#!/bin/bash
# Action 8 grid (12 runs), Blocks 1 and 2. Run from WORK: bash code/run_grid.sh
set -e
cd "$(dirname "$0")/.."
r2() { Rscript code/02_exposure.R config.R "$@" 2>&1 | grep -v 'built under\|^Warning message' ; }
r3() { Rscript code/03_qcew.R config.R "$@" 2>&1 | grep -v 'built under\|^Warning message' ; }
i=0
for c in "" "waves=notes" "pool=wavemean" "waves=notes pool=wavemean" "ind=spread2" "ind=spread2 waves=notes" \
         "ind=spread2 pool=wavemean" "ind=spread2 waves=notes pool=wavemean" "occ=occsoc" "wins=renorm"; do
  i=$((i+1)); t=g$(printf %02d $i)
  r2 $c tag=$t > out/log_02_$t.txt; r3 exp=$t tag=$t > out/log_03_$t.txt
done
r3 exp=g01 own=all tag=g11 > out/log_03_g11.txt
r3 exp=g01 codes=stable tag=g12 > out/log_03_g12.txt
