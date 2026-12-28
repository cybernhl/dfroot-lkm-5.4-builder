/*
 * Compatibility ELF Header for macOS (Darwin) Host Kbuild
 *
 * This header provides Linux-compatible ELF data structures and definitions
 * required when compiling Linux kernel host tools (such as modpost) on macOS.
 */

#ifndef _MACOS_COMPAT_ELF_H
#define _MACOS_COMPAT_ELF_H

#include <stdint.h>

typedef uint16_t Elf32_Half;
typedef uint16_t Elf64_Half;

typedef uint32_t Elf32_Word;
typedef int32_t  Elf32_Sword;
typedef uint32_t Elf64_Word;
typedef int32_t  Elf64_Sword;

typedef uint64_t Elf32_Xword;
typedef int64_t  Elf32_Sxword;
typedef uint64_t Elf64_Xword;
typedef int64_t  Elf64_Sxword;

typedef uint32_t Elf32_Addr;
typedef uint64_t Elf64_Addr;

typedef uint32_t Elf32_Off;
typedef uint64_t Elf64_Off;

typedef uint16_t Elf32_Section;
typedef uint16_t Elf64_Section;

#define EI_NIDENT 16

/* ELF Header */
typedef struct {
    unsigned char e_ident[EI_NIDENT];
    Elf32_Half    e_type;
    Elf32_Half    e_machine;
    Elf32_Word    e_version;
    Elf32_Addr    e_entry;
    Elf32_Off     e_phoff;
    Elf32_Off     e_shoff;
    Elf32_Word    e_flags;
    Elf32_Half    e_ehsize;
    Elf32_Half    e_phentsize;
    Elf32_Half    e_phnum;
    Elf32_Half    e_shentsize;
    Elf32_Half    e_shnum;
    Elf32_Half    e_shstrndx;
} Elf32_Ehdr;

typedef struct {
    unsigned char e_ident[EI_NIDENT];
    Elf64_Half    e_type;
    Elf64_Half    e_machine;
    Elf64_Word    e_version;
    Elf64_Addr    e_entry;
    Elf64_Off     e_phoff;
    Elf64_Off     e_shoff;
    Elf64_Word    e_flags;
    Elf64_Half    e_ehsize;
    Elf64_Half    e_phentsize;
    Elf64_Half    e_phnum;
    Elf64_Half    e_shentsize;
    Elf64_Half    e_shnum;
    Elf64_Half    e_shstrndx;
} Elf64_Ehdr;

/* e_ident Constants */
#define EI_MAG0       0
#define ELFMAG0       0x7f
#define EI_MAG1       1
#define ELFMAG1       'E'
#define EI_MAG2       2
#define ELFMAG2       'L'
#define EI_MAG3       3
#define ELFMAG3       'F'
#define ELFMAG        "\177ELF"
#define SELFMAG       4

#define EI_CLASS      4
#define ELFCLASSNONE  0
#define ELFCLASS32    1
#define ELFCLASS64    2

#define EI_DATA       5
#define ELFDATANONE   0
#define ELFDATA2LSB   1
#define ELFDATA2MSB   2

#define EI_VERSION    6
#define EV_CURRENT    1

/* e_type Constants */
#define ET_NONE   0
#define ET_REL    1
#define ET_EXEC   2
#define ET_DYN    3
#define ET_CORE   4

/* e_machine Constants */
#define EM_NONE        0
#define EM_386         3
#define EM_PARISC      15
#define EM_PPC         20
#define EM_PPC64       21
#define EM_S390        22
#define EM_ARM         40
#define EM_MIPS        8
#define EM_X86_64      62
#define EM_AARCH64     183

/* Section Header */
typedef struct {
    Elf32_Word e_sh_name;
    Elf32_Word sh_name;
    Elf32_Word sh_type;
    Elf32_Word sh_flags;
    Elf32_Addr sh_addr;
    Elf32_Off  sh_offset;
    Elf32_Word sh_size;
    Elf32_Word sh_link;
    Elf32_Word sh_info;
    Elf32_Word sh_addralign;
    Elf32_Word sh_entsize;
} Elf32_Shdr;

typedef struct {
    Elf64_Word  sh_name;
    Elf64_Word  sh_type;
    Elf64_Xword sh_flags;
    Elf64_Addr  sh_addr;
    Elf64_Off   sh_offset;
    Elf64_Xword sh_size;
    Elf64_Word  sh_link;
    Elf64_Word  sh_info;
    Elf64_Xword sh_addralign;
    Elf64_Xword sh_entsize;
} Elf64_Shdr;

/* sh_type Constants */
#define SHT_NULL         0
#define SHT_PROGBITS     1
#define SHT_SYMTAB       2
#define SHT_STRTAB       3
#define SHT_RELA         4
#define SHT_HASH         5
#define SHT_DYNAMIC      6
#define SHT_NOTE         7
#define SHT_NOBITS       8
#define SHT_REL          9
#define SHT_SHLIB        10
#define SHT_DYNSYM       11
#define SHT_SYMTAB_SHNDX 18

/* sh_flags Constants */
#define SHF_WRITE        (1 << 0)
#define SHF_ALLOC        (1 << 1)
#define SHF_EXECINSTR    (1 << 2)
#define SHF_MERGE        (1 << 4)
#define SHF_STRINGS      (1 << 5)
#define SHF_INFO_LINK    (1 << 6)
#define SHF_LINK_ORDER   (1 << 7)

/* Symbol Table Entry */
typedef struct {
    Elf32_Word    st_name;
    Elf32_Addr    st_value;
    Elf32_Word    st_size;
    unsigned char st_info;
    unsigned char st_other;
    Elf32_Half    st_shndx;
} Elf32_Sym;

typedef struct {
    Elf64_Word    st_name;
    unsigned char st_info;
    unsigned char st_other;
    Elf64_Half    st_shndx;
    Elf64_Addr    st_value;
    Elf64_Xword   st_size;
} Elf64_Sym;

#define SHN_UNDEF     0
#define SHN_LORESERVE 0xff00
#define SHN_HIRESERVE 0xffff
#define SHN_XINDEX    0xffff
#define SHN_ABS       0xfff1
#define SHN_COMMON    0xfff2

#define ELF32_ST_BIND(val)        (((unsigned char) (val)) >> 4)
#define ELF32_ST_TYPE(val)        ((val) & 0xf)
#define ELF32_ST_INFO(bind, type) (((bind) << 4) + ((type) & 0xf))

#define ELF64_ST_BIND(val)        ((val) >> 4)
#define ELF64_ST_TYPE(val)        ((val) & 0xf)
#define ELF64_ST_INFO(bind, type) (((bind) << 4) + ((type) & 0xf))

#define STB_LOCAL   0
#define STB_GLOBAL  1
#define STB_WEAK    2

#define STT_NOTYPE  0
#define STT_OBJECT  1
#define STT_FUNC    2
#define STT_SECTION 3
#define STT_FILE    4
#define STT_COMMON  5
#define STT_TLS     6

/* Relocations */
typedef struct {
    Elf32_Addr r_offset;
    Elf32_Word r_info;
} Elf32_Rel;

typedef struct {
    Elf64_Addr  r_offset;
    Elf64_Xword r_info;
} Elf64_Rel;

typedef struct {
    Elf32_Addr  r_offset;
    Elf32_Word  r_info;
    Elf32_Sword r_addend;
} Elf32_Rela;

typedef struct {
    Elf64_Addr   r_offset;
    Elf64_Xword  r_info;
    Elf64_Sxword r_addend;
} Elf64_Rela;

#define ELF32_R_SYM(val)  ((val) >> 8)
#define ELF32_R_TYPE(val) ((val) & 0xff)

#define ELF64_R_SYM(i)    ((i) >> 32)
#define ELF64_R_TYPE(i)   ((i) & 0xffffffffL)
#define ELF64_R_INFO(sym, type) (((uint64_t)(sym) << 32) + (uint64_t)(type))
#define ELF32_R_INFO(sym, type) (((uint32_t)(sym) << 8) + (uint8_t)(type))

#define R_386_NONE      0
#define R_386_32        1
#define R_386_PC32      2

#define R_ARM_NONE      0
#define R_ARM_PC24      1
#define R_ARM_ABS32     2

#define R_MIPS_NONE     0
#define R_MIPS_16       1
#define R_MIPS_32       2
#define R_MIPS_26       4
#define R_MIPS_HI16     5
#define R_MIPS_LO16     6

/* AArch64 Relocations */
#define R_AARCH64_NONE      0
#define R_AARCH64_ABS64     257
#define R_AARCH64_ABS32     258
#define R_AARCH64_PREL32    261
#define R_AARCH64_PREL16    262
#define R_AARCH64_CALL26    283
#define R_AARCH64_JUMP26    282

#endif /* _MACOS_COMPAT_ELF_H */
