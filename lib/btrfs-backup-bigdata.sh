#!/bin/sh
set -eu

. /etc/big_backup.conf
. /usr/lib/btrfs-setup/btrfs-setup.sh

rc=0
for dataroot in $BTRFS_BIGDATA; do
  mountpoint -q "$dataroot" || { echo "$dataroot: not mounted" >&2; continue; }

  getdevs "$dataroot"
  issleeping "$_RET"
  if [ "$_RET" = 2 ]; then
    echo "$dataroot: standby" >&2
    continue
  elif [ "$_RET" != 0 ]; then
    echo "$dataroot: cannot tell whether its disks are in standby" >&2
    rc=1
    continue
  fi

  if is_readonly "$dataroot"; then
    echo "$dataroot: ro" >&2
    continue
  fi

  bckdir="$dataroot"/.snapshots

  [ -d "$bckdir" ] || mkdir -v "$bckdir"

  # should be run hourly
  [ -d "$bckdir"/old ] && btrfs subvol delete "$bckdir"/old >/dev/null
  [ -d "$bckdir"/latest ] && mv "$bckdir"/latest "$bckdir"/old
  btrfs subvol snapshot -r "$dataroot" "$bckdir"/latest >/dev/null
done
exit "$rc"
