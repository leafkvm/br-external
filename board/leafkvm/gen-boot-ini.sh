#!/usr/bin/env bash
# Generate /boot/boot.ini from the template: every image entry
# (BL31/BL32/KERNEL/FDT) gets a !blake3=<hash> suffix, hashed over the
# file as installed in the target rootfs — the SPL verifies each image
# against it after loading. If the template sets NO_HASH=1/true it is
# copied verbatim instead.
#
# usage: gen-boot-ini.sh <template> <target-dir> <output>
set -eu

die() { echo "gen-boot-ini: $*" >&2; exit 1; }

[ $# -eq 3 ] || die "usage: gen-boot-ini.sh <template> <target-dir> <output>"
template=$1 target_dir=$2 output=$3

command -v b3sum >/dev/null ||
	die "b3sum not found (apt install b3sum / cargo install b3sum)"

if grep -Eq '^[[:space:]]*NO_HASH[[:space:]]*=[[:space:]]*(1|true)[[:space:]]*$' "$template"; then
	echo "gen-boot-ini: NO_HASH set, not hashing"
	cp "$template" "$output"
	exit 0
fi

while IFS= read -r line; do
	case $line in
	BL31=* | BL32=* | KERNEL=* | FDT=*)
		key=${line%%=*} path=${line#*=}
		case $path in *!*) die "$key already carries a hash in the template" ;; esac
		file=$target_dir$path
		[ -f "$file" ] || die "$key: $file does not exist"
		hash=$(b3sum "$file" | cut -d' ' -f1)
		printf '%s=%s!blake3=%s\n' "$key" "$path" "$hash"
		;;
	*)
		printf '%s\n' "$line"
		;;
	esac
done <"$template" >"$output.tmp"
mv "$output.tmp" "$output"
