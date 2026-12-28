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

    # Clean up any duplicate comments from prior runs
    content = re.sub(r'/\*\s*/\*\s*typedef struct \{ u8 b\[16\]; \} uuid_t;\s*\*/\s*\*/', '/* typedef struct { u8 b[16]; } uuid_t; */', content)

    # Avoid duplicate comment patching
    if "/* typedef struct { u8 b[16]; } uuid_t; */" not in content:
        content = re.sub(r'typedef\s+struct\s*\{[^}]*\}\s*uuid_t\s*;', '/* typedef struct { u8 b[16]; } uuid_t; */', content, flags=re.DOTALL)

    # Stub do_tee_entry to avoid uuid_t struct field conflicts on macOS
    if "do_tee_entry" in content and "/* stubbed do_tee_entry for macos */" not in content:
        content = re.sub(
            r"static int do_tee_entry\(.*?\n\}",
            "/* stubbed do_tee_entry for macos */\nstatic int do_tee_entry(const char *filename, void *symval, char *alias) { (void)filename; (void)symval; (void)alias; return 1; }",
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
    content = content.replace("subdir-$(CONFIG_SECURITY_SELINUX) += selinux", "# subdir-$(CONFIG_SECURITY_SELINUX) += selinux")

    with open(fpath, "w", encoding="latin1") as f:
        f.write(content)
    print(f"Patched {fpath} for macOS host compatibility.")

def patch_headers_install(kernel_dir):
    fpath = os.path.join(kernel_dir, "scripts/headers_install.sh")
    if not os.path.exists(fpath):
        return
    with open(fpath, "w", encoding="latin1") as f:
        f.write("#!/bin/sh\n# stubbed for macos compatibility\nexit 0\n")
    print(f"Patched {fpath} for macOS host compatibility.")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: patch_kbuild_macos.py <kernel_source_dir>")
        sys.exit(1)
    kdir = sys.argv[1]
    patch_file2alias(kdir)
    patch_scripts_makefile(kdir)
    patch_headers_install(kdir)
