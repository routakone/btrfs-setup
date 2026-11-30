#!/bin/sh
set -eu

. /etc/big_backup.conf
. /usr/lib/btrfs-setup/btrfs-setup.sh

umask 077
rc=0
for dataroot in $BTRFS_BIGDATA; do
  mountpoint -q "$dataroot" || { echo "$dataroot: not mounted" >&2; continue; }

  if is_readonly "$dataroot"; then
    echo "$dataroot: ro" >&2
    continue
  fi

  dstcontents=$CONTENTSDIR/$(printf %s\\n "$dataroot" | tr / _)
  tmpcontents=$dstcontents.tmp
  trap 'rm -f "$tmpcontents"' 0
  # locate takes a regex: match the path as it is written, and only itself and
  # what is under it.
  pattern=$(printf %s\\n "${dataroot%/}" | sed 's/[].[\*^$+?(){}|]/\\&/g')
  # Fails also when it finds nothing. Keep the previous list then.
  if ! locate --regex "^$pattern(/|\$)" > "$tmpcontents"; then
    echo "$dataroot: locate found nothing" >&2
    rm -f "$tmpcontents"
    rc=1
    continue
  fi
  # Too noisy, and not really any more secure
  #find "$dataroot" \( -type d -name '.snapshots' -prune \) -o \( -type f -ls \) > "$tmpcontents"
  mv "$tmpcontents" "$dstcontents"
done
exit "$rc"
