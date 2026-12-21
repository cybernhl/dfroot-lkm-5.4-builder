#!/usr/bin/env python3
"""
Patches Linux kernel host build files (in /tmp/linux-5.4) to build on macOS (Darwin).
"""
import sys, os, re

def patch_file2alias(kernel_dir):
    fpath = os.path.join(kernel_dir, "scripts/mod/file2alias.c")
    if not os.path.exists(fpath):
        return
    with open(fpath, "r", encoding="latin1") as f:
        content = f.read()

    # Avoid uuid_t conflict with macOS <unistd.h> / <uuid/uuid.h>
    if "typedef struct { u8 b[16]; } uuid_t;" in content:
        content = content.replace(
            "typedef struct { u8 b[16]; } uuid_t;",
            "typedef struct { u8 b[16]; } kernel_uuid_t;\n#define uuid_t kernel_uuid_t"
        )
    elif "typedef struct { u8 b[16]; } uuid_t" in content:
        content = content.replace(
            "typedef struct { u8 b[16]; } uuid_t",
            "typedef struct { u8 b[16]; } kernel_uuid_t;\n#define uuid_t kernel_uuid_t"
        )

    # Stub do_tee_entry if needed
    if "do_tee_entry" in content and "/* stubbed do_tee_entry for macos */" not in content:
        content = re.sub(
            r"static int do_tee_entry\(.*?\)\s*\{.*?\n\}",
            "/* stubbed do_tee_entry for macos */\nstatic int do_tee_entry(const char *filename, void *symval, char *alias) { return 1; }",
            content,
            flags=re.DOTALL
        )

    with open(fpath, "w", encoding="latin1") as f:
        f.write(content)
    print(f"Patched {fpath} for macOS host compatibility.")

def patch_scripts_makefile(kernel_dir):
    fpath = os.path.join(kernel_dir, "scripts/Makefile")
    if not os.path.exists(fpath):
        return
    with open(fpath, "r", encoding="latin1") as f:
        content = f.read()

    # Remove non-essential host targets if they break on macOS
    content = content.replace("hostprogs-y += sortextable", "# hostprogs-y += sortextable")
    content = content.replace("hostprogs-y += extract-cert", "# hostprogs-y += extract-cert")

    with open(fpath, "w", encoding="latin1") as f:
        f.write(content)
    print(f"Patched {fpath} for macOS host compatibility.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: patch_kbuild_macos.py <kernel_source_dir>")
        sys.exit(1)
    kdir = sys.argv[1]
    patch_file2alias(kdir)
    patch_scripts_makefile(kdir)
