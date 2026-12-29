# DFRoot LKM Builder for Non-GKI Android Kernels (Kernel 4.9 & 5.4)

Automated build system and source repository for compiling `dfroot` Loadable Kernel Modules (LKM) targeting non-GKI Android devices running Linux Kernel 4.9 and 5.4.

## Supported Target Devices & Output Modules

| Device | Codename / Model | Kernel Release (uname -r) | Output Module Name | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Google Pixel 3** | `blueline` / `crosshatch` | `4.9.185-g15c0389f9d0d` | `dfroot-android10-pixel3-4.9.185.ko` | Active (Real Config & Symvers Dumped) |
| **Xiaomi sunstone** | `sunstone` / `22101317C` | `5.4.233-qgki-gfd9e0cbf9fc3` | `dfroot-android13-sunstone-5.4.233.ko` | Active (Real Config & 3349 Module.symvers Dumped) |
| **Motorola Moto G34 5G (5.4.274)** | `fogos` / `XT2363-3` | `5.4.274-moto-00501-g81277149b75b` | `dfroot-android14-motog34-5.4.274.ko` | Active (Real Config & Boot.img CRC Dumped) |
| **Motorola Moto G34 5G (5.4.254-00513)** | `fogos` / `XT2363-3` | `5.4.254-moto-00513-g0ce9abe20871` | `dfroot-android14-motog34-5.4.254-00513.ko` | Active (Boot.img CRC Dumped) |
| **Motorola Moto G34 5G (5.4.254-00509)** | `fogos` / `XT2363-3` | `5.4.254-moto-00509-g37ced30109f0` | `dfroot-android14-motog34-5.4.254-00509.ko` | Active (Real IKCONFIG & Boot.img CRC Dumped) |
| **Motorola Moto G34 5G (5.4.249-00499)** | `fogos` / `XT2363-3` | `5.4.249-moto-00499-gf626da1d0f69` | `dfroot-android14-motog34-5.4.249-00499.ko` | Active (Real IKCONFIG & Boot.img CRC Dumped) |
| **HONOR X9a 5G** | `RMO-NX1` | `5.4.274-qgki-g6bced53b6b8b` | `dfroot-honor-x9a-5.4.274.ko` | Active (Real Config & Stock vmlinux `__kcrctab` Dumped; `MODULE_SIG_FORCE=y` blocks unsigned load) |
| **HUAWEI P50 Pro** | `JAD-AL80` | `5.4.86-qgki-g25655b54fb05-dirty` | `dfroot-huawei-p50-pro-5.4.86.ko` | Active (Reconstructed Config/Symvers) |
| **Sony Xperia 10 V** | `SO-52D` / `pdx235` | `5.4.295-qgki-g1da550e1d37c` | `dfroot-sony-xperia-10-v-5.4.295.ko` | Active (Reconstructed Config/Symvers) |
| **Sony Xperia 5 III** | `SOG05` / `pdx214` | `5.4.210-qgki-g55a0c74ba38a` | `dfroot-sony-xperia-5-iii-5.4.210.ko` | Active (Reconstructed Config/Symvers) |
| **POCO X5 5G** | `moonstone` | `5.4.191-qgki-gfb167cf72fb4` | `dfroot-xiaomi-moonstone-5.4.191.ko` | Active (Reconstructed Config/Symvers) |
| **Redmi Note 11 Pro 5G / POCO X4 Pro 5G** | `veux` | `5.4.274-qgki-g82179e362f33` | `dfroot-xiaomi-veux-5.4.274.ko` | Active (Reconstructed Config/Symvers) |

## Local macOS (OS X) Build Guide

A dedicated macOS build script `./build-macos.sh` is provided in this repository to compile LKMs directly on a macOS host. It includes macOS compatibility headers (`scripts/macos/elf.h`) and automated Kbuild patching (`scripts/macos/patch_kbuild_macos.py`) to bypass macOS host-tooling header conflicts (such as missing `elf.h` and `uuid_t` redefinition).

### Build Usage on macOS

```bash
# List all supported devices
./build-macos.sh list

# Build for a specific device (e.g. Pixel 3 or Moto G34 5.4.274)
./build-macos.sh pixel3
./build-macos.sh moto-g34-274

# Build for all supported devices
./build-macos.sh all
```

Output `.ko` files will be automatically generated and stripped under `bin/`.

## Compiler & CFI Alignment Requirements

> **CRITICAL**: Devices with `CONFIG_CFI_CLANG=y` generate Clang-version-dependent CFI type hashes (`cfi_type_hash`). Using mismatching Clang compilers (e.g. NDK Clang r28) will trigger kernel panics upon loading/function calls.
> 
> Build pipeline uses **Android Clang 11.0.2** (`r383902b1`) aligned with vendor prebuilt toolchains.

## Git & Repository Info

- **Branch**: `master`
- **Remote**: `git@github.com:cybernhl/dfroot-lkm-5.4-builder.git`
