#!/usr/bin/env bash
#
# DFRoot LKM Local macOS (OS X) Build Script
# Compatible with macOS default Bash 3.2+
#
# Usage:
#   ./build-macos.sh [device_key]
#   ./build-macos.sh list
#   ./build-macos.sh all
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KERNEL_SRC="${KERNEL_SRC:-/tmp/linux-5.4}"
HOST_INC="${SCRIPT_DIR}/scripts/macos"
BIN_DIR="${SCRIPT_DIR}/bin"

mkdir -p "${BIN_DIR}"

list_devices() {
    echo "================================================================="
    echo " Available Target Devices for macOS Build"
    echo "================================================================="
    echo "  - pixel3                : Google Pixel 3 (Blueline - 4.9.185)"
    echo "  - xiaomi-sunstone       : Xiaomi sunstone (POCO M4 5G / Redmi 11 Prime 5G - 5.4.233)"
    echo "  - moto-g34-274          : Motorola Moto G34 5G (Fogos - 5.4.274-00501)"
    echo "  - moto-g34-254-00513    : Motorola Moto G34 5G (Fogos - 5.4.254-00513)"
    echo "  - moto-g34-254-00509    : Motorola Moto G34 5G (Fogos - 5.4.254-00509)"
    echo "  - moto-g34-249-00499    : Motorola Moto G34 5G (Fogos - 5.4.249-00499)"
    echo "  - moto-g34-17303        : Motorola Moto G34 5G (Fogos - 5.4.295-17303 Android 15)"
    echo "  - honor-x9a             : HONOR X9a 5G (RMO-NX1 - 5.4.274)"
    echo "  - huawei-p50-pro        : HUAWEI P50 Pro (JAD-AL80 - 5.4.86)"
    echo "  - sony-xperia-10-v      : Sony Xperia 10 V (SO-52D - 5.4.295)"
    echo "  - sony-xperia-5-iii     : Sony Xperia 5 III (SOG05 - 5.4.210)"
    echo "  - xiaomi-moonstone      : POCO X5 5G (Moonstone - 5.4.191)"
    echo "  - xiaomi-veux           : Redmi Note 11 Pro 5G / POCO X4 Pro 5G (Veux - 5.4.274)"
    echo "================================================================="
}

TARGET_KEY="${1:-moto-g34-274}"

if [ "${TARGET_KEY}" = "list" ] || [ "${TARGET_KEY}" = "-h" ] || [ "${TARGET_KEY}" = "--help" ]; then
    list_devices
    exit 0
fi

check_env() {
    echo "[+] Checking macOS build environment..."
    if ! command -v clang &>/dev/null; then
        echo "[-] Error: 'clang' not found. Please install Xcode Command Line Tools."
        exit 1
    fi

    OBJCOPY_CMD=""
    if command -v llvm-objcopy &>/dev/null; then
        OBJCOPY_CMD="llvm-objcopy"
    elif command -v gobjcopy &>/dev/null; then
        OBJCOPY_CMD="gobjcopy"
    else
        OBJCOPY_CMD="objcopy"
    fi

    if [ ! -d "${KERNEL_SRC}" ]; then
        if [ "${TARGET_KEY}" = "xiaomi-sunstone" ]; then
            echo "[+] Fetching Xiaomi sunstone kernel source from MiCode/Xiaomi_Kernel_OpenSource..."
            git clone --depth 1 --branch sunstone-u-oss https://github.com/MiCode/Xiaomi_Kernel_OpenSource.git "${KERNEL_SRC}"
            cd "${KERNEL_SRC}"
            git checkout d68289b3e7d7a6b8e07a75360a5a67a88b678b07 || true
            cd "${SCRIPT_DIR}"
        else
            echo "[+] Fetching Linux Kernel 5.4 source tree to ${KERNEL_SRC}..."
            git clone --depth 1 --branch android12-5.4 https://android.googlesource.com/kernel/common "${KERNEL_SRC}"
        fi
    fi

    # Run macOS patch helper on kernel source tree
    python3 "${SCRIPT_DIR}/scripts/macos/patch_kbuild_macos.py" "${KERNEL_SRC}"
}

get_device_params() {
    local key="$1"
    case "$key" in
        "pixel3")
            MODEL_NAME="Google Pixel 3 (Blueline/Crosshatch)"
            KERNEL_VER="4.9.185"
            CFG_FILE="devices/pixel3/pixel3-4.9.185-config"
            SYM_FILE="devices/pixel3/pixel3-4.9.185-Module.symvers"
            LOC_VER="-g15c0389f9d0d"
            OUT_KO="dfroot-android10-pixel3-4.9.185.ko"
            ;;
        "xiaomi-sunstone")
            MODEL_NAME="Xiaomi sunstone (POCO M4 5G / Redmi Note 11R)"
            KERNEL_VER="5.4.233"
            CFG_FILE="devices/xiaomi-sunstone/sunstone-5.4.233-config"
            SYM_FILE="devices/xiaomi-sunstone/Module.symvers"
            LOC_VER="-qgki-gfd9e0cbf9fc3"
            OUT_KO="dfroot-android13-sunstone-5.4.233.ko"
            ;;
        "moto-g34-274")
            MODEL_NAME="Motorola Moto G34 5G (Fogos - 5.4.274-00501)"
            KERNEL_VER="5.4.274"
            CFG_FILE="devices/moto-g34/5.4.274-moto-00501-g81277149b75b/fogos-5.4.274-config"
            SYM_FILE="devices/moto-g34/5.4.274-moto-00501-g81277149b75b/Module.symvers"
            LOC_VER="-moto-00501-g81277149b75b"
            OUT_KO="dfroot-android14-motog34-5.4.274.ko"
            ;;
        "moto-g34-254-00513")
            MODEL_NAME="Motorola Moto G34 5G (Fogos - 5.4.254-00513)"
            KERNEL_VER="5.4.254"
            CFG_FILE="devices/moto-g34/5.4.274-moto-00501-g81277149b75b/fogos-5.4.274-config"
            SYM_FILE="devices/moto-g34/5.4.254-moto-00513-g0ce9abe20871/Module.symvers"
            LOC_VER="-moto-00513-g0ce9abe20871"
            OUT_KO="dfroot-android14-motog34-5.4.254-00513.ko"
            ;;
        "moto-g34-254-00509")
            MODEL_NAME="Motorola Moto G34 5G (Fogos - 5.4.254-00509)"
            KERNEL_VER="5.4.254"
            CFG_FILE="devices/moto-g34/fogos-5.4.254-moto-00509-g37ced30109f0-config"
            SYM_FILE="devices/moto-g34/moto-g34-5.4.254-moto-00509-Module.symvers"
            LOC_VER="-moto-00509-g37ced30109f0"
            OUT_KO="dfroot-android14-motog34-5.4.254-00509.ko"
            ;;
        "moto-g34-249-00499")
            MODEL_NAME="Motorola Moto G34 5G (Fogos - 5.4.249-00499)"
            KERNEL_VER="5.4.249"
            CFG_FILE="devices/moto-g34/fogos-5.4.249-moto-00499-gf626da1d0f69-config"
            SYM_FILE="devices/moto-g34/moto-g34-5.4.249-moto-00499-Module.symvers"
            LOC_VER="-moto-00499-gf626da1d0f69"
            OUT_KO="dfroot-android14-motog34-5.4.249-00499.ko"
            ;;
        "moto-g34-17303")
            MODEL_NAME="Motorola Moto G34 5G (Fogos - 5.4.295-17303 Android 15)"
            KERNEL_VER="5.4.295"
            CFG_FILE="devices/moto-g34/5.4.295-moto-17303/fogos-5.4.295-moto-17303-g0a798237fb53-config"
            SYM_FILE="devices/moto-g34/5.4.295-moto-17303/moto-g34-5.4.295-moto-17303-Module.symvers"
            LOC_VER="-moto-17303-g0a798237fb53"
            OUT_KO="dfroot-android15-motog34-5.4.295.ko"
            ;;
        "honor-x9a")
            MODEL_NAME="HONOR X9a 5G (RMO-NX1)"
            KERNEL_VER="5.4.274"
            CFG_FILE="devices/honor-x9a/honor-x9a-5.4.274-qgki-config"
            SYM_FILE="devices/honor-x9a/honor-x9a-5.4.274-qgki-Module.symvers"
            LOC_VER="-qgki-g6bced53b6b8b"
            OUT_KO="dfroot-honor-x9a-5.4.274.ko"
            ;;
        "huawei-p50-pro")
            MODEL_NAME="HUAWEI P50 Pro (JAD-AL80)"
            KERNEL_VER="5.4.86"
            CFG_FILE="devices/huawei-p50-pro/huawei-p50-pro-5.4.86-qgki-config"
            SYM_FILE="devices/huawei-p50-pro/huawei-p50-pro-5.4.86-qgki-Module.symvers"
            LOC_VER="-qgki-g25655b54fb05-dirty"
            OUT_KO="dfroot-huawei-p50-pro-5.4.86.ko"
            ;;
        "sony-xperia-10-v")
            MODEL_NAME="Sony Xperia 10 V (SO-52D)"
            KERNEL_VER="5.4.295"
            CFG_FILE="devices/sony-xperia-10-v/sony-xperia-10-v-5.4.295-qgki-config"
            SYM_FILE="devices/sony-xperia-10-v/sony-xperia-10-v-5.4.295-qgki-Module.symvers"
            LOC_VER="-qgki-g1da550e1d37c"
            OUT_KO="dfroot-sony-xperia-10-v-5.4.295.ko"
            ;;
        "sony-xperia-5-iii")
            MODEL_NAME="Sony Xperia 5 III (SOG05)"
            KERNEL_VER="5.4.210"
            CFG_FILE="devices/sony-xperia-5-iii/sony-xperia-5-iii-5.4.210-qgki-config"
            SYM_FILE="devices/sony-xperia-5-iii/sony-xperia-5-iii-5.4.210-qgki-Module.symvers"
            LOC_VER="-qgki-g55a0c74ba38a"
            OUT_KO="dfroot-sony-xperia-5-iii-5.4.210.ko"
            ;;
        "xiaomi-moonstone")
            MODEL_NAME="POCO X5 5G (Moonstone)"
            KERNEL_VER="5.4.191"
            CFG_FILE="devices/xiaomi-moonstone/xiaomi-moonstone-5.4.191-qgki-config"
            SYM_FILE="devices/xiaomi-moonstone/xiaomi-moonstone-5.4.191-qgki-Module.symvers"
            LOC_VER="-qgki-gfb167cf72fb4"
            OUT_KO="dfroot-xiaomi-moonstone-5.4.191.ko"
            ;;
        "xiaomi-veux")
            MODEL_NAME="Redmi Note 11 Pro 5G / POCO X4 Pro 5G (Veux)"
            KERNEL_VER="5.4.274"
            CFG_FILE="devices/xiaomi-veux/xiaomi-veux-5.4.274-qgki-config"
            SYM_FILE="devices/xiaomi-veux/xiaomi-veux-5.4.274-qgki-Module.symvers"
            LOC_VER="-qgki-g82179e362f33"
            OUT_KO="dfroot-xiaomi-veux-5.4.274.ko"
            ;;
        *)
            echo "[-] Error: Unknown device key '$key'."
            list_devices
            exit 1
            ;;
    esac
}

build_single_device() {
    local key="$1"
    get_device_params "$key"

    local abs_cfg_file="${SCRIPT_DIR}/${CFG_FILE}"
    local abs_sym_file="${SCRIPT_DIR}/${SYM_FILE}"

    echo "================================================================="
    echo " Building DFRoot LKM on macOS for: ${MODEL_NAME}"
    echo " Kernel Version: ${KERNEL_VER}${LOC_VER}"
    echo "================================================================="

    if [ ! -f "${abs_cfg_file}" ]; then
        echo "[-] Error: Config file not found: ${abs_cfg_file}"
        exit 1
    fi

    cd "${KERNEL_SRC}"

    # 1. Patch top-level Makefile VERSION, PATCHLEVEL, SUBLEVEL
    local V=$(echo $KERNEL_VER | cut -d. -f1)
    local P=$(echo $KERNEL_VER | cut -d. -f2)
    local S=$(echo $KERNEL_VER | cut -d. -f3)
    sed -i '' "s/^VERSION = .*/VERSION = $V/" Makefile
    sed -i '' "s/^PATCHLEVEL = .*/PATCHLEVEL = $P/" Makefile
    sed -i '' "s/^SUBLEVEL = .*/SUBLEVEL = $S/" Makefile
    touch .scmversion

    # 2. Copy config and enable MODVERSIONS / LOCALVERSION / CFI
    cp "${abs_cfg_file}" .config
    sed -i '' 's/^CONFIG_LTO_CLANG=y/# CONFIG_LTO_CLANG is not set/' .config
    sed -i '' 's/^CONFIG_THINLTO=y/# CONFIG_THINLTO is not set/' .config
    sed -i '' 's/^CONFIG_LTO=y/# CONFIG_LTO is not set/' .config
    sed -i '' 's/^CONFIG_LOCALVERSION_AUTO=y/# CONFIG_LOCALVERSION_AUTO is not set/' .config
    sed -i '' 's/^CONFIG_HEADERS_INSTALL=y/# CONFIG_HEADERS_INSTALL is not set/' .config
    sed -i '' 's/^CONFIG_UAPI_HEADER_TEST=y/# CONFIG_UAPI_HEADER_TEST is not set/' .config
    sed -i '' "s/^CONFIG_LOCALVERSION=.*/CONFIG_LOCALVERSION=\"${LOC_VER}\"/" .config
    sed -i '' 's/^# CONFIG_MODVERSIONS is not set/CONFIG_MODVERSIONS=y/' .config
    echo "# CONFIG_LOCALVERSION_AUTO is not set" >> .config
    echo "CONFIG_MODVERSIONS=y" >> .config

    export LOCALVERSION=""

    local SDK_PATH=$(xcrun --show-sdk-path 2>/dev/null || echo "")
    local HOST_FLAGS="-I${HOST_INC} -D_DARWIN_C_SOURCE"
    if [ -n "${SDK_PATH}" ]; then
        HOST_FLAGS="-isysroot ${SDK_PATH} ${HOST_FLAGS}"
    fi

    local NDK_CLANG=$(find /Users/neo.chang/Library/Android/sdk/ndk -name "aarch64-linux-android31-clang" 2>/dev/null | head -1)
    if [ -z "${NDK_CLANG}" ]; then
        NDK_CLANG="clang --target=aarch64-linux-gnu"
    fi

    # 3. Prepare Kbuild with macOS host compatibility flags
    make LOCALVERSION="" ARCH=arm64 CC="${NDK_CLANG}" CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu- \
         HOSTCC="/usr/bin/clang" HOSTCFLAGS="${HOST_FLAGS}" \
         LLVM=1 LLVM_IAS=1 olddefconfig

    make LOCALVERSION="" ARCH=arm64 CC="${NDK_CLANG}" CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu- \
         HOSTCC="/usr/bin/clang" HOSTCFLAGS="${HOST_FLAGS}" \
         LLVM=1 LLVM_IAS=1 prepare0

    make LOCALVERSION="" ARCH=arm64 CC="${NDK_CLANG}" CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu- \
         HOSTCC="/usr/bin/clang" HOSTCFLAGS="${HOST_FLAGS}" \
         LLVM=1 LLVM_IAS=1 modules_prepare

    # 4. Place Module.symvers
    if [ -f "${abs_sym_file}" ]; then
        echo "[+] Applying stock Module.symvers from ${abs_sym_file}..."
        cp "${abs_sym_file}" "${KERNEL_SRC}/Module.symvers"
    fi

    # 5. Compile DFRoot LKM
    cd "${SCRIPT_DIR}"
    make -C "${KERNEL_SRC}" M="${SCRIPT_DIR}" ARCH=arm64 CC="${NDK_CLANG}" \
         CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-gnu- \
         HOSTCC="/usr/bin/clang" HOSTCFLAGS="${HOST_FLAGS}" \
         LLVM=1 LLVM_IAS=1 modules

    # 6. Align Symbol CRCs
    if [ -f "${abs_sym_file}" ]; then
        echo "[+] Aligning symbol CRCs with ${abs_sym_file}..."
        python3 "${SCRIPT_DIR}/scripts/patch_symvers.py" "${SCRIPT_DIR}/dfroot.ko" "${abs_sym_file}"
    fi

    # 7. Strip unneeded sections and output
    ${OBJCOPY_CMD} --strip-unneeded \
        -R .comment -R .note.gnu.build-id -R .note.gnu.property \
        -R .note.Linux -R .note.GNU-stack \
        -R .BTF -R .BTF.base -R .llvm_addrsig \
        -R .hyp.text -R .hyp.bss -R .hyp.rodata -R .hyp.event_ids \
        -R .hyp.patchable_function_entries -R .hyp.data \
        "${SCRIPT_DIR}/dfroot.ko" "${BIN_DIR}/${OUT_KO}"

    echo "[+] SUCCESS: Built ${BIN_DIR}/${OUT_KO}"
}

check_env

ALL_KEYS="pixel3 xiaomi-sunstone moto-g34-274 moto-g34-254-00513 moto-g34-254-00509 moto-g34-249-00499 moto-g34-17303 honor-x9a huawei-p50-pro sony-xperia-10-v sony-xperia-5-iii xiaomi-moonstone xiaomi-veux"

if [ "${TARGET_KEY}" = "all" ]; then
    for k in $ALL_KEYS; do
        build_single_device "$k"
    done
else
    build_single_device "${TARGET_KEY}"
fi
