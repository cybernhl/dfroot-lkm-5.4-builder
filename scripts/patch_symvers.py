#!/usr/bin/env python3
import sys
import struct

def parse_symvers(symvers_path):
    syms = {}
    with open(symvers_path, 'r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            parts = line.strip().split()
            if len(parts) >= 2:
                crc_str, name = parts[0], parts[1]
                try:
                    syms[name] = int(crc_str, 16)
                except ValueError:
                    pass
    return syms

def patch_ko_elf_versions(ko_path, symvers):
    with open(ko_path, 'rb') as f:
        data = bytearray(f.read())

    if len(data) < 0x40 or data[:4] != b'\x7fELF':
        print(f"Error: {ko_path} is not a valid ELF file")
        sys.exit(1)

    e_shoff = struct.unpack('<Q', data[0x28:0x30])[0]
    e_shentsize = struct.unpack('<H', data[0x3a:0x3c])[0]
    e_shnum = struct.unpack('<H', data[0x3c:0x3e])[0]
    e_shstrndx = struct.unpack('<H', data[0x3e:0x40])[0]

    shstr_hdr = e_shoff + e_shstrndx * e_shentsize
    shstr_offset = struct.unpack('<Q', data[shstr_hdr+0x18:shstr_hdr+0x20])[0]

    ver_off, ver_size = None, None
    for i in range(e_shnum):
        hdr = e_shoff + i * e_shentsize
        sh_name = struct.unpack('<I', data[hdr:hdr+4])[0]
        name_end = data.find(b'\x00', shstr_offset + sh_name)
        name = data[shstr_offset + sh_name:name_end].decode('ascii', errors='ignore')
        if name == '__versions':
            ver_off = struct.unpack('<Q', data[hdr+0x18:hdr+0x20])[0]
            ver_size = struct.unpack('<Q', data[hdr+0x20:hdr+0x28])[0]
            break

    if not ver_off or ver_size == 0:
        print(f"__versions section not found in {ko_path}")
        return

    patched = 0
    for entry_off in range(ver_off, ver_off + ver_size, 64):
        crc = struct.unpack('<I', data[entry_off:entry_off+4])[0]
        name_end = data.find(b'\x00', entry_off+8)
        sym_name = data[entry_off+8:name_end].decode('ascii', errors='ignore')
        if sym_name in symvers:
            expected_crc = symvers[sym_name]
            if crc != expected_crc:
                print(f"Patching symbol {sym_name}: 0x{crc:08x} -> 0x{expected_crc:08x}")
                data[entry_off:entry_off+4] = struct.pack('<I', expected_crc)
                patched += 1
            else:
                print(f"Symbol {sym_name} already matches CRC 0x{crc:08x}")

    with open(ko_path, 'wb') as f:
        f.write(data)
    print(f"Successfully updated {patched} symbols in {ko_path}")

def main():
    if len(sys.argv) < 3:
        print("Usage: patch_symvers.py <path_to_ko> <path_to_Module.symvers>")
        sys.exit(1)

    ko_path = sys.argv[1]
    symvers_path = sys.argv[2]

    syms = parse_symvers(symvers_path)
    print(f"Parsed {len(syms)} symbols from {symvers_path}")
    patch_ko_elf_versions(ko_path, syms)

if __name__ == '__main__':
    main()
