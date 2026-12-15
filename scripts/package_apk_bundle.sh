#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Keep the build's signed indexes intact. No private keys or foreign kmods.
set -eu
tree=$(realpath "$1")
out=$(realpath "$2")
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
repo=$stage/tyfza1-apk
mkdir "$repo"
(cd "$out" && sha256sum sysupgrade.bin) > "$repo/firmware.sha256"
for feed in target base luci packages routing telephony video istore nas nas_luci; do
	case "$feed" in
		target) src=$tree/bin/targets/rtl9617c/generic/packages ;;
		*) src=$tree/bin/packages/aarch64_cortex-a55/$feed ;;
	esac
	set -- "$src"/*.apk
	if [ ! -f "$1" ]; then
		case "$feed" in target|base|luci|packages) echo "Missing build feed: $feed" >&2; exit 1;; esac
		continue
	fi
	mkdir "$repo/$feed"
	cp "$src/packages.adb" "$@" "$repo/$feed/"
	printf '/tmp/tyfza1-apk/%s/packages.adb\n' "$feed" >> "$repo/repositories.list"
done
tar -czf "$out/tyfza1-apk.tar.gz" -C "$stage" tyfza1-apk

mkdir -p "$out/istore-quickstart-apks"
find "$tree/bin/packages/aarch64_cortex-a55" -type f \( \
	-name 'luci-app-store-*.apk' -o \
	-name 'luci-lib-taskd-*.apk' -o \
	-name 'luci-lib-xterm-*.apk' -o \
	-name 'taskd-*.apk' -o \
	-name 'luci-app-quickstart-*.apk' -o \
	-name 'luci-i18n-quickstart-zh-cn-*.apk' -o \
	-name 'quickstart-*.apk' -o \
	-name 'quickstart-netpolicy-*.apk' \
\) -exec cp -f {} "$out/istore-quickstart-apks/" \;

mkdir -p "$out/docker-apks"
find "$tree/bin/packages/aarch64_cortex-a55" "$tree/bin/targets/rtl9617c/generic/packages" -type f \( \
	-name 'dockerd-*.apk' -o \
	-name 'docker-*.apk' -o \
	-name 'containerd-*.apk' -o \
	-name 'runc-*.apk' -o \
	-name 'tini-*.apk' -o \
	-name 'btrfs-progs-*.apk' -o \
	-name 'iptables-mod-extra-*.apk' -o \
	-name 'luci-app-dockerman-*.apk' -o \
	-name 'luci-i18n-dockerman-zh-cn-*.apk' -o \
	-name 'kmod-fs-btrfs-*.apk' -o \
	-name 'kmod-ipt-physdev-*.apk' -o \
	-name 'kmod-nf-ipvs-*.apk' -o \
	-name 'kmod-ipt-extra-*.apk' \
\) -exec cp -f {} "$out/docker-apks/" \;
