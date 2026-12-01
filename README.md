## Building

Optional: Add `export BR2_DL_DIR="$HOME/br-dl"` to bashrc to cache downloaded tarballs.

```
git clone https://github.com/buildroot/buildroot -b 2026.02.3 buildroot
git clone <this repo> br-external
cd buildroot
./utils/update-rust "$(cat ../br-external/rust-version)"
make BR2_EXTERNAL=../br-external kvm_rv1126b_defconfig
make
```

## Flashing

See [Flashing a Custom Image with the Flasher Tool
](https://kvm.rs/guide/advanced/leaflash/#flashing-a-custom-image-with-the-flasher-tool)
