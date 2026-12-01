#!/usr/bin/env bash
# Run from the Buildroot source directory with a fresh output tree.
set -euo pipefail

output=${1:?Usage: build-variants.sh /absolute/output /absolute/snapshots}
snapshots=${2:?Usage: build-variants.sh /absolute/output /absolute/snapshots}
external_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

make BR2_EXTERNAL="$external_dir" O="$output" kvm_rv1126b_defconfig
if [[ -n ${BR2_CCACHE_DIR:-} ]]; then
    utils/config --file "$output/.config" --enable BR2_CCACHE \
        --set-str BR2_CCACHE_INITIAL_SETUP "--zero-stats"
fi
for variant in se ne; do
    support/kconfig/merge_config.sh -m -O "$output" "$output/.config" "$external_dir/board/leafkvm/$variant.fragment"
    # Append exactly two letters; both ext4 and EROFS use this 15-byte label.
    sed -i -E "s/^(BR2_TARGET_ROOTFS_EXT2_LABEL=\"lks-[0-9a-fA-F]{4}-[0-9]{4})[a-z]{2}\"$/\\1$variant\"/" "$output/.config"
    grep -Eq "^BR2_TARGET_ROOTFS_EXT2_LABEL=\"lks-[0-9a-fA-F]{4}-[0-9]{4}$variant\"$" "$output/.config"
    make O="$output" olddefconfig
    if [ "$variant" = se ]; then
        grep -qx 'BR2_LEAFKVM_ONBOARD_STORAGE_EMULATION=y' "$output/.config"
    else
        grep -qx '# BR2_LEAFKVM_ONBOARD_STORAGE_EMULATION is not set' "$output/.config"
        # Cargo tracks the changed features and can reuse unaffected crates.
        # Extract a clean frontend so old hashed assets cannot enter the image.
        make O="$output" leafkvm-frontend-dirclean leafkvm-rs-clean-for-rebuild
    fi

    destination="$snapshots/$variant"
    mkdir -p "$destination"
    status=0
    : > br.log
    ./utils/brmake O="$output" || status=$?
    cp br.log "$destination/build.log"
    if [ "$status" -ne 0 ]; then
        exit "$status"
    fi

    # The next build overwrites images/. Copy each completed variant now,
    # following the ext4 -> ext2 symlink and preserving its resolved config.
    cp -L "$output/images/rootfs.erofs" "$destination/rootfs.erofs"
    cp -L "$output/images/rootfs.ext4" "$destination/rootfs.ext4"
    cp "$output/.config" "$destination/.config"
done
