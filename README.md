# gar-board-lyra-plus

Reusable **Luckfox Lyra Plus (RK3506G2)** board component for GAR Products.
This is separate from `gar-board-lyra-zero-w`: header routing and boot images
must not be interchanged.

`board.json` selects `profiles/buildroot-spinand.json`. The profile describes
the existing ARM32 hard-float Buildroot image, SDK paths, header GPIO/SPI subset,
RM_IO routing and kernel module builder. SDK/compiler binaries and ROM images
are not distributed here. Local SDK location belongs to Product-local config.

- `toolchains/`: CMake cross-compilation definition.
- `scripts/build-kernel-modules.sh`: build SPI drivers against the selected SDK.
  The caller supplies `RK3506_SDK_ROOT`, `RK3506_KERNEL_DEFCONFIG`,
  `RK3506_TARGET_KERNEL_RELEASE`, and an output directory.
- `scripts/prepare-spi.sh`: deployed runtime helper, with a generated
  `profile.env` beside it. Checks board identity, configures the selected SPI
  route and caller-selected GPIO offsets, then loads matching SPI modules.
- `board_io.h` and `linux.cpp` provide GPIO, monotonic time and log output
  for C++17 Products. Link `linux.cpp` with a toolchain that provides the
  Linux GPIO character-device API v2 headers. Callers supply the GPIO chip and
  line offsets. GPIO reads and writes use physical levels.
- `tests/`: offline board contract checks, independent of any Product.

Products retain application behavior, peripherals, GPIO roles, runtime dependency
closure and artifact packaging. The profile's 24 MHz SPI ceiling preserves the
existing overlay limit; it is not a claim of every possible bus configuration.

Run `python -m unittest discover -s tests -v`. This extraction has not been newly
tested on physical hardware. Board facts were cross-checked against the
[manufacturer's overview](https://wiki.luckfox.com/Luckfox-Lyra/Luckfox-Lyra-Plus/)
and [SPI documentation](https://wiki.luckfox.com/Luckfox-Lyra/Luckfox-Lyra-Plus/SPI/).
