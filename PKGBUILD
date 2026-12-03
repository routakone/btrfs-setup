# Maintainer: me

pkgname=btrfs-setup
# Taken from the checkout. With no pkgver() makepkg leaves this file alone
pkgver=$(git describe | sed 's/^v//;s/\([^-]*-g\)/r\1/;s/-/./g')
pkgrel=1
pkgdesc='Btrfs backups and scrubs'
license=('Apache-2.0')
url="https://github.com/routakone/$pkgname.git"
arch=('any')
depends=(btrfs-progs shlib btrbk compsize)
optdepends=(
  smtp-forwarder
  'smartmontools: to leave sleeping disks alone in the bigdata snapshots'
  'plocate: for the content lists of the bigdata filesystems'
)
backup=('etc/big_backup.conf' 'etc/btrbk/btrbk.conf')
source=("$pkgname::git+file://$PWD#commit=$(git rev-parse HEAD)?signed")
validpgpkeys=(D47AF080A89B17BA083053B68DFE60B7327D52D6) # routakone
sha256sums=(SKIP)

install=$pkgname.install

package() {
  cd "$pkgname"

  mkdir -p "$pkgdir"/usr/bin
  install -m755 bin/* "$pkgdir"/usr/bin/

  mkdir -p "$pkgdir"/usr/lib/$pkgname
  install -m755 lib/*.sh "$pkgdir"/usr/lib/$pkgname
  # sourced, not run
  chmod 644 "$pkgdir"/usr/lib/$pkgname/$pkgname.sh

  install -D -m644 etc/big_backup.conf "$pkgdir"/etc/big_backup.conf
  install -D -m644 etc/btrbk.conf "$pkgdir"/etc/btrbk/btrbk.conf

  mkdir -p "$pkgdir"/usr/lib/systemd
  cp -r systemd "$pkgdir"/usr/lib/systemd/system
  chmod -R u=rwX,og=rX "$pkgdir"/usr/lib/systemd/system
}

# vim: filetype=PKGBUILD
