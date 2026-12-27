#!/bin/sh
set -eu
mkdir -p /build/openssl /out
cd /build
pool=https://deb.debian.org/debian-security/pool/updates/main/o/openssl
python - "$pool" <<'PY'
import sys
from urllib.request import urlretrieve
for name in ("openssl_3.5.10.orig.tar.gz", "openssl_3.5.10-1~deb13u1.debian.tar.xz"):
    urlretrieve(f"{sys.argv[1]}/{name}", name)
PY
sha256sum -c <<'SUMS'
809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03  openssl_3.5.10.orig.tar.gz
f7070b93df6b523fedf2c54e1e4e9d7081e01d9bc1d34f8a305ba82390648d50  openssl_3.5.10-1~deb13u1.debian.tar.xz
SUMS
cd openssl
tar -xzf ../openssl_3.5.10.orig.tar.gz --strip-components=1
tar -xJf ../openssl_3.5.10-1~deb13u1.debian.tar.xz
dpkg-source --before-build .
patch --fuzz=0 -p1 < /fixes/openssl/CVE-2026-120664.patch
version='3.5.10-1~deb13u1+dhi1'
test "$(dpkg-query --root=/dhi -W -f='${Version}' libssl3t64)" = "$version"
sed -i "1s/(3.5.10-1~deb13u1)/($version+ssm1)/" debian/changelog
export DEB_CFLAGS_MAINT_APPEND=-g0
debian/rules override_dh_auto_configure
make -C build_shared -j6 build_generated
make -C build_shared -j6 libcrypto.so.3

# Only libcrypto needs this backport. Retain DHI's DTLS-patched libssl and engines.
libdir="usr/lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)"
dest="debian/tmp/$libdir"
mkdir -p "$dest"
install -m 0644 build_shared/libcrypto.so.3 "$dest/"
cp -a "/dhi/$libdir/libssl.so.3" "/dhi/$libdir/engines-3" "$dest/"
dh_install -plibssl3t64
dh_installdocs -plibssl3t64
dh_installchangelogs -plibssl3t64 CHANGES.md
dh_strip -plibssl3t64 --no-automatic-dbgsym
dh_makeshlibs -plibssl3t64 -V -Xengines
dh_shlibdeps -plibssl3t64 -L libssl3t64
dh_gencontrol -plibssl3t64
dh_md5sums -plibssl3t64
dh_builddeb -plibssl3t64 --destdir=/out
