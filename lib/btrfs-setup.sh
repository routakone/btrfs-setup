### Functions

. /usr/lib/shlib.sh

nl='
'

# Whether what is mounted on $1 is read-only.
is_readonly() {
  findmnt -n -O ro --mountpoint "$1" > /dev/null
}

# dets only one of the devices in case of there being multiple
getdevs() {
  local dev hdds=
  # grep -v automount
  local path="$1" mountdev
  mountdev=$(findmnt -nvo SOURCE --target "$path" | grep -v '^systemd-')
  if [ -h "$mountdev" ]; then
    mountdev=$(readlink "$mountdev")
  fi
  mountdev=${mountdev##*/}

  # shhh!
  for dev in /sys/fs/btrfs/*/devices/*; do
    bn=${dev##*/}
    if [ "$bn" = "$mountdev" ]; then
      uuid=${dev#/sys/fs/btrfs/}
      uuid=${uuid%/devices/*}
      break
    fi
  done

  for dev in /sys/fs/btrfs/"$uuid"/devices/*; do
    dev=${dev##*/}
    #hdparm -q -S 240 -y "$_RET"
    getslaves /sys/block/"$dev"/slaves
    if [ -n "$hdds" ]; then
      hdds="$hdds$nl$_RET"
    else
      hdds=$_RET
    fi
  done
  _RET=$hdds
}

getslaves() {
  local slavespath="$1"
  local devs=
  for dev in "$slavespath"/*; do
    dev=${dev##"$slavespath"/}
    case "$dev" in
      dm-*)
        slavespath=${slavespath}/$dev/slaves
        getslaves "$slavespath"
        if [ -n "$devs" ]; then
          devs="$devs$nl$_RET"
        else
          devs=$_RET
        fi
        ;;
      *)
        # empty line in case of not a partition
        dev=$(lsblk -no pkname /dev/"$dev" | grep -v '^$' | head -1)
        if [ -n "$devs" ]; then
          devs="$devs$nl$dev"
        else
          devs=$dev
        fi
        ;;
    esac
    _RET=$devs
  done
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
