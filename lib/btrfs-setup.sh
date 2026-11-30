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

# The exit status to ask of smartctl for a disk in standby. Its default, 2, is
# also what it returns when it cannot open the disk.
standby_status=3

# Sets _RET to 2 if one of the disks $1 is in standby, to 1 if one of them could
# not be asked, and to 0 otherwise.
issleeping() {
  local dev devs="$1" ret
  local IFS="$nl"
  _RET=0
  for dev in $devs; do
    ret=0
    smartctl -n standby,"$standby_status" -q errorsonly /dev/"$dev" || ret=$?
    if [ "$ret" = "$standby_status" ]; then
      _RET=2
      return 0
    elif [ "$ret" != 0 ]; then
      warn "smartctl returned $ret for /dev/$dev"
      _RET=1
    fi
  done
}

# vim:set ft=sh
