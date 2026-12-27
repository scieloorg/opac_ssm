#!/bin/sh
set -eu

# Keep downloads and all compilation tools in the build stage.
fetch() {
    python -c 'from urllib.request import urlretrieve; import sys; urlretrieve(sys.argv[1], sys.argv[2])' "$1" "$2"
    echo "$3  $2" | sha256sum -c -
}

mkdir -p /out /build/sqlite
cd /build/sqlite
pool=https://deb.debian.org/debian/pool/main/s/sqlite3
fetch "$pool/sqlite3_3.55.0.orig.tar.xz" ../sqlite.tar.xz 6d39ea6d031ff37fbc48a1bd3e589f046b745700db0b806b4cf04f2231179f00
fetch "$pool/sqlite3_3.55.0-1.debian.tar.xz" ../debian.tar.xz 3e2dcb4472f49f0407e93cbfe2854972e5f8d261ac1923dfec18024388542e93
tar -xJf ../sqlite.tar.xz --strip-components=1
tar -xJf ../debian.tar.xz
dpkg-source --before-build .
for fix in /fixes/sqlite/*.patch; do
    patch --fuzz=0 -p1 < "$fix"
done
sed -i '1s/(3.55.0-1)/(3.55.0-1+ssm2)/' debian/changelog
# Reuse the distribution's full library configuration, omitting the CLI and Tcl packages.
make -f debian/rules configure TCLV_SECONDARY=
make -C debian/8.6 -j4 libsqlite3.so
make -C debian/8.6 install-dll-unix-generic DESTDIR=/build/sqlite/debian/tmp
dh_install -plibsqlite3-0
dh_installdocs -plibsqlite3-0
dh_installchangelogs -plibsqlite3-0
dh_strip -plibsqlite3-0 --no-automatic-dbgsym
dh_makeshlibs -plibsqlite3-0
dh_shlibdeps -plibsqlite3-0
dh_gencontrol -plibsqlite3-0
dh_md5sums -plibsqlite3-0
dh_builddeb -plibsqlite3-0 --destdir=/out

# Build only the CPython binding. Resolve XML symbols from the maintained DHI shared library.
cd /build
fetch https://www.python.org/ftp/python/3.11.18/Python-3.11.18.tar.xz python.tar.xz 9120e0a653868f6e3698d36cdd99e5a58903ec9469e448f21d98f7b16d8fa290
tar -xJf python.tar.xz
cd Python-3.11.18
./configure --with-system-expat --enable-shared --without-ensurepip
suffix=$(python -c 'import sysconfig; print(sysconfig.get_config_var("EXT_SUFFIX"))')
export DEB_BUILD_MAINT_OPTIONS=hardening=+all
cc $(dpkg-buildflags --get CPPFLAGS) $(dpkg-buildflags --get CFLAGS) -fPIC -shared \
    -DPy_BUILD_CORE_MODULE -I. -IInclude -IInclude/internal Modules/pyexpat.c \
    $(dpkg-buildflags --get LDFLAGS) -lexpat -o "/out/pyexpat$suffix"
strip --strip-unneeded "/out/pyexpat$suffix"
