# DFRoot LKM Builder for Non-GKI Android Kernel 5.4

Automated build system and source repository for compiling `dfroot` Loadable Kernel Modules (LKM) targeting non-GKI Android devices running Linux Kernel 5.4.

## Supported Target Devices & Output Modules

| Device | Codename / Model | Kernel Release (uname -r) | Output Module Name | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Xiaomi Redmi 12C** | `sunstone` / `22101317C` | `5.4.233-qgki-gfd9e0cbf9fc3` | `dfroot-android11-redmi-12c-5.4.ko` | Active (Real Config Dumped) |
| **Motorola Moto G34 5G** | `fogos` / `XT2363-3` | `5.4.274-moto-00501-g81277149b75b` | `dfroot-android14-motog34-5.4.274.ko` | Active (Real Config Dumped via ADB) |
| **Sony Xperia 5 III** | `SOG05` | `5.4.210` | `dfroot-android11-xperia5iii-5.4.ko` | Reserved |
| **Sony Xperia 10 V** | `SO-52D` | `5.4.295` | `dfroot-android13-xperia10v-5.4.ko` | Reserved |

## Compiler & CFI Alignment Requirements

> **CRITICAL**: Devices with `CONFIG_CFI_CLANG=y` generate Clang-version-dependent CFI type hashes (`cfi_type_hash`). Using mismatching Clang compilers (e.g. NDK Clang r28) will trigger kernel panics upon loading/function calls.
> 
> Build pipeline uses **Android Clang 11.0.2** (`r383902b1`) aligned with vendor prebuilt toolchains.

## Git & Repository Info

- **Branch**: `master`
- **Remote**: `git@github.com:cybernhl/dfroot-lkm-5.4-builder.git`
