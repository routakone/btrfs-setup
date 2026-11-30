Backup setup for btrfs filesystem.

# Requires

* btrfs filesystem for /
* /home to be in a separate subvolume

# Setup


- Configure the backup disk on `/media/remote_backup` and the top level
  (`subvolid=5`) of the root filesystem on `/media/btrfs_root` in fstab and
  check they are mounted. Give both the options `nosuid,nodev`: the snapshots
  keep the setuid programs of the system as they were, also after an update has
  replaced them.
- Install package
```
makepkg --install --syncdeps
```
  It creates the directories for the snapshots and the backups on the two
  filesystems, or tells what to run if they are not mounted.
- Check that `/etc/btrbk/btrbk.conf` matches your subvolumes. As shipped it
  backs up `root`, `home` and `var_log` from the top level.
- systemctl enable --now backup-btrbk@daily.timer
- systemctl enable --now backup-btrbk@hourly.timer
- For each btrfs filesystem enable `btrfs-scrub@<path>.timer`,
  `btrfs-balance@<path>.timer` and `btrfs-scrub-resume@<path>.service`, where
  `<path>` is its mount point as `systemd-escape --path` prints it: `-` for `/`.

The following paths inside home should be in separate subvolumes to prevent their
backup:
- repobig
- .local/share/Steam
- Videos
- builds

# Setup snapshots and indexing without backups
- Configure `/etc/big_backup.conf`.
- Make .snapshots directory be pruned by mlocate.
- systemctl enable --now backup-daily-bigdata.timer
- systemctl enable --now backup-hourly-bigdata.timer
