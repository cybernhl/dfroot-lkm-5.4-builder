# HONOR X9a 5G (RMO-NX1) device evidence

- `vermagic.txt` — full module vermagic for kernel
  `5.4.274-qgki-g6bced53b6b8b` (MagicOS 7.1.0.337(C185E7R2P4),
  Android 13, SM6375/holi).
- `honor-x9a-5.4.274-qgki-config` — **real device dump** of
  `/proc/config.gz` from the 7.1.0.337 device, supplied 2026-12-21
  (7,239 lines; `LOCALVERSION="-qgki"`, `MODULE_SIG_FORCE=y`,
  `JUMP_LABEL`/`DEBUG_FS`/`UNMAP_KERNEL_AT_EL0` off — all differing
  from the earlier inferred QGKI merge config, which it replaces as
  the build input). HONOR still publishes no kernel source, so the
  substitute Motorola holi tree `e76be71a` is used; 456 HONOR-only
  config symbols have no Kconfig there and drop out in olddefconfig.
- `honor-x9a-5.4.274-qgki-Module.symvers` — **stock `__kcrctab` table
  extracted from the MagicOS 7.1.0.337 `vmlinux.elf`** (60,671,946
  bytes, SHA256
  `dd7f9e6faa5d8653dc3fde194ca3cd455b565a0a60d517f90c717b014dc91082`)
  by `../../tools/extract_stock_symvers.py`: 13,978 symbols
  (7,808 `EXPORT_SYMBOL` + 6,170 `EXPORT_SYMBOL_GPL`, 40 namespaced
  entries carried over from the 5.4.233 stock table),
  `module_layout 0xb65e8913`. This replaces the earlier genksyms
  reconstruction from the substitute tree (13,283 symbols,
  `module_layout 0x38282f57`, only ~29.1% match against stock).
  Static blind check against the stock CRCs now matches 6/6
  `__versions` entries, but the kernel still enforces
  `CONFIG_MODULE_SIG_FORCE=y` (`sig_enforce=1`) so an unsigned
  module is rejected with `-1 EKEYREJECTED` at load time.

See [`kernel-5.4/honor/x9a/`](../../kernel-5.4/honor/x9a/5.4.274-qgki-g6bced53b6b8b/README.md)
for the full target record.
