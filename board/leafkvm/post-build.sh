#!/usr/bin/env bash
set -eu

BOARD_DIR=$BR2_EXTERNAL_LEAFKVM_PATH/board/leafkvm

# ATF blobs, kept in br-external as-is (no in-tree build for them).
install -m 0644 "$BOARD_DIR/bl31.elf" "$TARGET_DIR/boot/bl31.elf"
install -m 0644 "$BOARD_DIR/bl32.bin" "$TARGET_DIR/boot/bl32.bin"

# Leftover from the removed U-Boot boot.scr flow.
rm -f "$TARGET_DIR/boot/boot.scr"

"$BOARD_DIR/gen-boot-ini.sh" "$BOARD_DIR/boot.ini" "$TARGET_DIR" \
	"$TARGET_DIR/boot/boot.ini"

# Merge Rust third-party licenses into the single unified LICENSES.txt(.gz)
# served by the Web UI, regardless of leafkvm-rs / leafkvm-frontend install order.
RUST_LIC="$TARGET_DIR/usr/share/licenses/leafkvm/THIRD_PARTY_LICENSES-rust.txt"
FE_LIC_GZ="$TARGET_DIR/usr/share/leafkvm-frontend/LICENSES.txt.gz"
if [ -f "$RUST_LIC" ] && [ -f "$FE_LIC_GZ" ]; then
	{
		gzip -dc "$FE_LIC_GZ"
		printf "\n================================================================================\n"
		printf "Backend & GUI Third-Party Dependencies (Rust)\n"
		printf "================================================================================\n\n"
		cat "$RUST_LIC"
	} | gzip -9 > "${FE_LIC_GZ}.tmp"
	mv "${FE_LIC_GZ}.tmp" "$FE_LIC_GZ"
fi
