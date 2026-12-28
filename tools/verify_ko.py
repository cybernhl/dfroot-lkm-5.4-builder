#!/usr/bin/env python3
"""Comprehensive DFRoot LKM Verification Tool.

Supports inspecting one or multiple compiled .ko files (ELF headers, vermagic strings,
__versions symbol CRCs) and optionally matching them against a stock Module.symvers file.

Usage:
  python3 verify_ko.py <ko_path1> [ko_path2 ...] [path_to_Module.symvers]
"""
import os
import struct
import sys


def analyze_ko(ko_path, symvers_path=None):
    print("================================================================")
    print(f" FILE: {ko_path}")
    print("================================================================")
    if not os.path.exists(ko_path):
        print("  [!] File does not exist.")
        return

    file_size = os.path.getsize(ko_path)
    print(f"  [+] File Size        : {file_size} bytes")

    with open(ko_path, "rb") as f:
        data = f.read()

    if data[:4] != b"\x7fELF":
        print("  [-] Error: Not a valid ELF file.")
        return

    is64 = data[4] == 2
    endian = "<" if data[5] == 1 else ">"
    machine = struct.unpack_from(endian + "H", data, 0x12)[0]
    machine_str = "AArch64 (ARM64)" if machine == 183 else f"Unknown ({machine})"
    print(f"  [+] Architecture     : {machine_str}")

    # Parse sections
    e_shoff = struct.unpack_from(
        endian + ("Q" if is64 else "I"), data, 0x28 if is64 else 0x20
    )[0]
    e_shentsize, e_shnum, e_shstrndx = struct.unpack_from(
        endian + "HHH", data, 0x3A if is64 else 0x2E
    )

    shstr_hdr = e_shoff + e_shstrndx * e_shentsize
    shstr_offset = struct.unpack_from(
        endian + ("Q" if is64 else "I"), data, shstr_hdr + (0x18 if is64 else 0x10)
    )[0]

    sections = {}
    for i in range(e_shnum):
        hdr = e_shoff + i * e_shentsize
        sh_name = struct.unpack_from(endian + "I", data, hdr)[0]
        sh_offset = struct.unpack_from(
            endian + ("Q" if is64 else "I"), data, hdr + (0x18 if is64 else 0x10)
        )[0]
        sh_size = struct.unpack_from(
            endian + ("Q" if is64 else "I"), data, hdr + (0x20 if is64 else 0x14)
        )[0]

        name_end = data.find(b"\x00", shstr_offset + sh_name)
        sname = data[shstr_offset + sh_name : name_end].decode(
            "ascii", errors="ignore"
        )
        sections[sname] = (sh_offset, sh_size)

    # 1. Vermagic check (.modinfo)
    if ".modinfo" in sections:
        off, sz = sections[".modinfo"]
        modinfo = data[off : off + sz]
        for item in modinfo.split(b"\x00"):
            if item.startswith(b"vermagic="):
                print(
                    f"  [+] .modinfo vermagic: {item.decode('utf-8', errors='ignore')}"
                )

    # 2. Symbol CRC check (__versions)
    ko_crcs = {}
    if "__versions" in sections:
        off, sz = sections["__versions"]
        vdata = data[off : off + sz]
        entry_sz = 64 if is64 else 60
        crc_sz = 8 if is64 else 4

        for j in range(0, len(vdata) - entry_sz + 1, entry_sz):
            crc_val = int.from_bytes(
                vdata[j : j + crc_sz], "little" if endian == "<" else "big"
            )
            sym_name = (
                vdata[j + crc_sz : j + entry_sz]
                .split(b"\x00")[0]
                .decode("ascii", errors="ignore")
            )
            if sym_name:
                ko_crcs[sym_name] = "0x{:08x}".format(crc_val)

        print("  [+] Key Symbol CRCs (__versions):")
        for sym in [
            "module_layout",
            "printk",
            "memset",
            "register_kprobe",
            "unregister_kprobe",
            "snprintf",
        ]:
            if sym in ko_crcs:
                print("      - %-20s: %s" % (sym, ko_crcs[sym]))
            else:
                print(f"      - {sym:<20}: NOT FOUND")

    # 3. Match against Module.symvers if provided
    if symvers_path and os.path.exists(symvers_path):
        stock_crcs = {}
        with open(symvers_path, "r") as f:
            for line in f:
                parts = line.strip().split()
                if len(parts) >= 2:
                    stock_crcs[parts[1]] = parts[0].lower()

        print(f"  [+] Stock Module.symvers Matching ({symvers_path}):")
        matched, mismatches = 0, 0
        for sym in [
            "module_layout",
            "printk",
            "memset",
            "register_kprobe",
            "unregister_kprobe",
            "snprintf",
        ]:
            if sym in ko_crcs:
                val = ko_crcs[sym].lower()
                expected = stock_crcs.get(sym, "UNKNOWN")
                match = val == expected
                status = "OK" if match else "MISMATCH"
                print("      - %-20s: LKM=%s | Stock=%s -> %s" % (sym, val, expected, status))
                if match:
                    matched += 1
                else:
                    mismatches += 1
            else:
                print(f"      - {sym:<20}: NOT FOUND IN LKM")
        print(f"  [+] Total Matched Key CRCs: {matched} (Mismatches: {mismatches})")
    print("")


def main():
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <path_to_ko1> [path_to_ko2 ...] [path_to_Module.symvers]")
        sys.exit(1)

    args = sys.argv[1:]
    symvers_path = None

    # If the last argument is a Module.symvers file, treat it as such
    if args and ("symvers" in args[-1].lower() or args[-1].endswith(".symvers") or (os.path.exists(args[-1]) and "Module" in args[-1])):
        symvers_path = args[-1]
        args = args[:-1]

    if not args:
        print("[-] Error: No .ko files specified.")
        sys.exit(1)

    for ko_path in args:
        analyze_ko(ko_path, symvers_path)


if __name__ == "__main__":
    main()
