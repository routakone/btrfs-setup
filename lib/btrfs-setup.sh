### Functions

. /usr/lib/shlib.sh

nl='
'

# Whether what is mounted on $1 is read-only.
is_readonly() {
  findmnt -n -O ro --mountpoint "$1" > /dev/null
}

# Sets _RET to the disks the btrfs filesystem mounted on $1 is on, one per
# line.
getdevs() {
  local path="$1" mountdev dev uuid=
  # grep -v automount
  mountdev=$(findmnt -nvo SOURCE --target "$path" | grep -v '^systemd-') \
    || fail "$path: cannot find the device mounted there"
  mountdev=$(readlink -f "$mountdev")
  mountdev=${mountdev##*/}

  # The mount names only one of the devices of the filesystem.
  for dev in /sys/fs/btrfs/*/devices/"$mountdev"; do
    [ -e "$dev" ] || continue
    uuid=${dev#/sys/fs/btrfs/}
    uuid=${uuid%%/*}
    break
  done
  [ -n "$uuid" ] || fail "$path: $mountdev is not a device of a btrfs filesystem"

  _RET=$(
    for dev in /sys/fs/btrfs/"$uuid"/devices/*; do
      getdisks "${dev##*/}"
    done | sort -u
  )
}

# Prints the disks the block device $1 is on, one per line.
getdisks() {
  local dev="$1" slave pkname found=
  for slave in /sys/class/block/"$dev"/slaves/*; do
    [ -e "$slave" ] || continue
    found=1
    getdisks "${slave##*/}"
  done
  [ -z "$found" ] || return 0

  # Not stacked on anything: a partition, or a whole disk, which has no parent.
  pkname=$(lsblk -ndo pkname /dev/"$dev")
  printf '%s\n' "${pkname:-$dev}"
}

issleeping() {
  local dev devs
  devs=$1
  local ret=0
  _RET=0
  local IFS="$nl"
  for dev in $devs; do
    smartctl -n standby -q errorsonly /dev/"$dev" || ret=$?
    if [ "$ret" = 2 ]; then
      _RET=2
      return 0
    else
      [ "$_RET" != 0 ] || _RET=$ret
    fi
  done
}

# vim:set ft=sh
