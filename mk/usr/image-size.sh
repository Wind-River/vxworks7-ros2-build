#!/usr/bin/env bash
# image-size.sh <deploy dir> - the size in MB of the FAT32 image for <deploy dir>:
# its content + 10% (FAT32 tables, cluster slack, room for files written on the
# target), at least 64 MB (FAT32 needs 65525 clusters), rounded up to a power of
# 2: QEMU's raspi4b SD card must be one ("Invalid SD card size: 455 MiB"). Used by
# `make image` (defs.image.mk::build_fs) and the CI image step
# (vxworks-ros2-build.yaml), so both make the same image.
set -euo pipefail
DEPLOY="${1:?usage: image-size.sh <deploy dir>}"
[ -d "$DEPLOY" ] || { echo "image-size: no $DEPLOY" >&2; exit 1; }
kb="$(du -sk "$DEPLOY" | cut -f1)"
need=$(( kb * 11 / 10 / 1024 ))
mb=64
while [ "$mb" -lt "$need" ]; do mb=$(( mb * 2 )); done
echo "$mb"
