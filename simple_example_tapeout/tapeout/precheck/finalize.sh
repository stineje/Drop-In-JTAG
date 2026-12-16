#!/bin/bash
set -euo pipefail

D=$(cd "$(dirname "$0")" && pwd)
RAW="$HOME/jtag_ws/asic_half/chip_top_half_buf60_raw.gds"
IMG=localhost/wafer-space-precheck:1.8.2-verified

cd "$D"

gzip -n -c "$RAW" > chip_top.gds.gz
sha256sum "$RAW" chip_top.gds.gz | tee raw.sha256

podman run --rm --network=none --pull=never \
    -v "$D:/w:rw" "$IMG" sh -c '
set -eu

T="$PDK_ROOT/$PDK/libs.tech/klayout/tech"

echo "===== SEAL RING ====="

python3 "$T/scripts/sealring.py" \
    --input /w/chip_top.gds.gz \
    --output /w/sealed.gds \
    --die-width 1936 \
    --die-height 5122

echo "===== METAL FILL ====="

klayout -b -zz -r "$T/scripts/fill_all.rb" \
    -rd input=/w/sealed.gds \
    -rd output=/w/filled.gds \
    -rd Metal2_ignore_active=true \
    -rd threads=8 > /w/fill.log 2>&1

echo "===== DENSITY CHECK ====="

klayout -b -zz -r "$T/drc/gf180mcu.drc" \
    -rd input=/w/filled.gds \
    -rd topcell=chip_top \
    -rd report=/w/density.lyrdb \
    -rd decks=density \
    -rd variant=gf180mcuD \
    -rd thr=8 > /w/density.log 2>&1
'

test -s sealed.gds
test -s filled.gds
test -s density.lyrdb

grep -E "ratio:|DRC RESULT" density.log || true

sha256sum filled.gds | tee filled.sha256

echo "FINALIZE: COMPLETE"
