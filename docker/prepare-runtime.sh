#!/bin/sh
set -eu

# Apply Debian package operations to the shell-less DHI filesystem.
root=/runtime
# python-3.11 is a convenience package for IDLE/pydoc which requires pip wheels.
dpkg --root="$root" --purge python3-pip python3-pip-whl python3-setuptools \
    python3-setuptools-whl python3-wheel python3-wheel-whl python-3.11
# Debian ships the three xz encoder fixes together from 5.8.5-1.
arch=$(dpkg --print-architecture)
case "$arch" in
    amd64) checksum=aa6d0c5f00f82941f6496c990a9f5be0db52368f35c8e0472cd9610087cf0541 ;;
    arm64) checksum=39b67198969e84b5b217675f00471c18444ddde8e967d1fdf405ba7d72b52ed9 ;;
    *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac
archive="liblzma5_5.8.5-2_${arch}.deb"
python -c 'from urllib.request import urlretrieve; import sys; urlretrieve("https://deb.debian.org/debian/pool/main/x/xz-utils/" + sys.argv[1], "/fixes/" + sys.argv[1])' "$archive"
echo "$checksum  /fixes/$archive" | sha256sum -c -
dpkg --root="$root" --install "/fixes/$archive" /fixes/libssl3t64_*+dhi1+ssm1_*.deb /fixes/libsqlite3-0_3.55.0-1+ssm2_*.deb
# The upstream DHI interpreter embeds a private Expat in pyexpat.
install -m 0644 /fixes/pyexpat*.so "$root/usr/lib/python3.11/lib-dynload/"
# status.d mirrors dpkg status in DHI; regenerate it after the real transactions.
for control in "$root"/var/lib/dpkg/status.d/*; do
    pkg=${control##*/}
    if dpkg-query --root="$root" -s "$pkg" > /tmp/control; then
        cp /tmp/control "$control"
    else
        rm "$control"
    fi
done

# Keep existing media volumes accessible with the original django UID/GID.
printf 'django:x:999:999:Django:/var/lib/opac-ssm:/nonexistent\n' >> "$root/etc/passwd"
printf 'django:x:999:\n' >> "$root/etc/group"
install -d -o 999 -g 999 "$root/app/staticfiles" "$root/app/opac_ssm/media" "$root/var/lib/opac-ssm"

# Private working directory for tempfile consumers in the runtime.
install -d -m 0700 -o 999 -g 999 "$root/var/tmp/opac-ssm"
