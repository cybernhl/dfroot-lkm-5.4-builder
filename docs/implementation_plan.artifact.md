# Implementation Plan - dfroot-lkm-5.4-builder

Establish a dedicated local structure and build pipeline for compiling `dfroot` Loadable Kernel Modules (LKM) targeting non-GKI Android devices running Linux Kernel 5.4.

## User Review Required

> [!IMPORTANT]
> Non-GKI kernel 5.4 builds require exact kernel version alignment (stable tags like `v5.4.233`, `v5.4.254`, `v5.4.210`, `v5.4.295`) and proper symbol configurations (`CONFIG_MODVERSIONS=y`, `CONFIG_KALLSYMS=y`) to ensure `dfroot.ko` successfully loads and hooks functions on target devices.

## Proposed Changes

### [LKM Source & Directory Structure]

#### [NEW] [LKM_DF structure](file:///Users/neo.chang/Documents/AndroidStudioProjects/DirtyFrag/ref/LKM_DF)
- Copy base `lkm` code (`dfroot.c`, `Makefile`) into `ref/LKM_DF/lkm/`.
- Create a `devices/` directory containing configurations/build targets for:
  1. **Xiaomi Redmi 12C** (`sunstone` / `5.4.233-qgki-gfd9e0cbf9fc3`)
  2. **Motorola Moto G34 5G** (`fogos` / `XT2363-3` / `5.4.254-moto-00501-g81277149b75b`)
  3. **Sony Xperia 5 III (SOG05)** (`5.4.210-qgki-g55a0c74ba38a`)
  4. **Sony Xperia 10 V (SO-52D)** (`5.4.295-qgki-g1da550e1d37c`)

#### [NEW] [GitHub Actions Workflow](file:///Users/neo.chang/Documents/AndroidStudioProjects/DirtyFrag/ref/LKM_DF/.github/workflows/build-dfroot-5.4.yml)
- Automated matrix build workflow using `ubuntu-22.04` and `gcc-aarch64-linux-gnu`.
- Fetches corresponding Linux 5.4 stable kernel source tags, prepares module build trees, and compiles `dfroot.ko` for each target device.
- Outputs artifact `.ko` files ready for integration into the DirtyFrag app.

## Verification Plan

### Automated Tests
- Validate GitHub Actions workflow YAML syntax.
- Perform test build locally or via simulated workflow steps.
