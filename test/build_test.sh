#!/bin/bash
# build_test.sh - Build test.c and generate proper hex files for simulation
set -e

cd "$(dirname "$0")"

MARCH=rv64i_zba
MABI=lp64

echo "=========================================="
echo "Building RV64I-Zba Test Program"
echo "=========================================="

# Step 1: Compile C to assembly
echo "[1/5] Compiling test.c to assembly..."
riscv64-unknown-elf-gcc -march=$MARCH -mabi=$MABI -O2 -S test.c -o test.s

# Step 2: Assemble
echo "[2/5] Assembling..."
riscv64-unknown-elf-as -march=$MARCH -o start.o start.s
riscv64-unknown-elf-as -march=$MARCH -o test.o test.s

# Step 3: Link
echo "[3/5] Linking..."
riscv64-unknown-elf-ld -T linker.ld -o test.elf start.o test.o

# Step 4: Generate disassembly for verification
echo "[4/5] Generating disassembly..."
riscv64-unknown-elf-objdump -d test.elf > test.dis

# Step 5: Generate properly formatted hex files
echo "[5/5] Generating hex files..."

# Extract binary
riscv64-unknown-elf-objcopy -O binary --only-section=.text test.elf text.bin
riscv64-unknown-elf-objcopy -O binary --only-section=.data test.elf data.bin 2>/dev/null || touch data.bin

# Convert text section to 32-bit word hex (little-endian to big-endian word order)
echo "@00000000" > imem.hex
od -An -tx4 -w4 text.bin | tr -d ' ' | grep -v '^$' >> imem.hex

# Convert data section to byte hex
echo "@00000000" > dmem.hex
if [ -s data.bin ]; then
    od -An -tx1 -w16 data.bin | sed 's/  */ /g' | sed 's/^ //' >> dmem.hex
fi

# Cleanup intermediate files
rm -f text.bin data.bin start.o test.o

echo ""
echo "=========================================="
echo "Build Complete!"
echo "=========================================="
echo "Generated files:"
echo "  test.elf  - ELF executable"
echo "  test.dis  - Disassembly"
echo "  imem.hex  - Instruction memory (32-bit words)"
echo "  dmem.hex  - Data memory (bytes)"
echo ""
echo "To simulate: cd .."
echo "iverilog -g2012 -o sim rtl/riscv_pkg.sv rtl/**/*.sv rtl/riscv_core_top.sv tb/tb_processor.sv && ./sim"
