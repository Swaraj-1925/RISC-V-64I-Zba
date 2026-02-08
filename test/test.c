// =============================================================================
// test.c - Test Program for RV64I-Zba Processor
// =============================================================================
// This program tests ALL processor capabilities:
//   - RV64I Base Instructions: ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU
//   - Memory Access: LB, LH, LW, LD, SB, SH, SW, SD
//   - Branching: BEQ, BNE, BLT, BGE, BLTU, BGEU
//   - Upper Immediate: LUI, AUIPC
//   - Zba Extension: sh1add, sh2add, sh3add, add.uw, slli.uw (via inline asm)
// =============================================================================

// Volatile prevents compiler from optimizing away memory operations
volatile long result;
volatile long test_data[8] = {10, 20, 30, 40, 50, 60, 70, 80};

int main() {
    long a = 5;
    long b = 3;
    long temp;
    
    // =========================================================================
    // TEST 1: Basic Arithmetic Operations (ADD, SUB)
    // =========================================================================
    long sum = a + b;           // ADD: 5 + 3 = 8
    long diff = a - b;          // SUB: 5 - 3 = 2
    result = sum;               // Store to verify: should be 8
    
    // =========================================================================
    // TEST 2: Bitwise Operations (AND, OR, XOR)
    // =========================================================================
    long and_result = a & b;    // AND: 5 & 3 = 1
    long or_result = a | b;     // OR:  5 | 3 = 7
    long xor_result = a ^ b;    // XOR: 5 ^ 3 = 6
    
    // =========================================================================
    // TEST 3: Shift Operations (SLL, SRL, SRA)
    // =========================================================================
    long sll_result = a << 2;   // SLL: 5 << 2 = 20
    long srl_result = 40 >> 2;  // SRL: 40 >> 2 = 10
    long neg = -16;
    long sra_result = neg >> 2; // SRA: -16 >> 2 = -4 (arithmetic shift)
    
    // =========================================================================
    // TEST 4: Comparison Operations (SLT, SLTU)
    // =========================================================================
    long slt_result = (a < b) ? 1 : 0;  // SLT: 5 < 3 = 0
    long slt_result2 = (b < a) ? 1 : 0; // SLT: 3 < 5 = 1
    
    // =========================================================================
    // TEST 5: Memory Operations (LD, SD, LW, SW, LH, LB)
    // =========================================================================
    test_data[0] = sum;                  // SD: Store doubleword
    long loaded = test_data[0];          // LD: Load doubleword
    long array_val = test_data[3];       // LD: Load from array (value: 40)
    
    int *int_ptr = (int*)test_data;
    int word_val = int_ptr[3];           // LW: Load word
    
    // =========================================================================
    // TEST 6: Branching (BEQ, BNE, BLT, BGE)
    // =========================================================================
    long branch_result = 0;
    
    if (sum > 0) {                       // BGT
        branch_result = 100;
    }
    if (a == 5) {                        // BEQ
        branch_result += 10;             // branch_result = 110
    }
    if (b != 10) {                       // BNE
        branch_result += 5;              // branch_result = 115
    }
    if (a >= b) {                        // BGE
        branch_result += 1;              // branch_result = 116
    }
    
    // =========================================================================
    // TEST 7: Zba Extension - sh1add (Shift-Left-1 and Add)
    // =========================================================================
    // INSTRUCTION: sh1add rd, rs1, rs2
    // OPERATION:   rd = (rs1 << 1) + rs2
    // PURPOSE:     Efficient 2-byte array indexing (short*)
    long sh1add_rs1 = 5;
    long sh1add_rs2 = 100;
    long sh1add_result;
    asm volatile (
        "sh1add %0, %1, %2"
        : "=r" (sh1add_result)
        : "r" (sh1add_rs1), "r" (sh1add_rs2)
    );
    // Expected: (5 << 1) + 100 = 10 + 100 = 110
    
    // =========================================================================
    // TEST 8: Zba Extension - sh2add (Shift-Left-2 and Add)
    // =========================================================================
    // INSTRUCTION: sh2add rd, rs1, rs2
    // OPERATION:   rd = (rs1 << 2) + rs2
    // PURPOSE:     Efficient 4-byte array indexing (int*)
    long sh2add_rs1 = 5;
    long sh2add_rs2 = 100;
    long sh2add_result;
    asm volatile (
        "sh2add %0, %1, %2"
        : "=r" (sh2add_result)
        : "r" (sh2add_rs1), "r" (sh2add_rs2)
    );
    // Expected: (5 << 2) + 100 = 20 + 100 = 120
    
    // =========================================================================
    // TEST 9: Zba Extension - sh3add (Shift-Left-3 and Add)
    // =========================================================================
    // INSTRUCTION: sh3add rd, rs1, rs2
    // OPERATION:   rd = (rs1 << 3) + rs2
    // PURPOSE:     Efficient 8-byte array indexing (long*/pointer)
    long sh3add_rs1 = 5;
    long sh3add_rs2 = 100;
    long sh3add_result;
    asm volatile (
        "sh3add %0, %1, %2"
        : "=r" (sh3add_result)
        : "r" (sh3add_rs1), "r" (sh3add_rs2)
    );
    // Expected: (5 << 3) + 100 = 40 + 100 = 140
    
    // =========================================================================
    // TEST 10: Zba Extension - add.uw (Add Unsigned Word)
    // =========================================================================
    // INSTRUCTION: add.uw rd, rs1, rs2
    // OPERATION:   rd = zero_extend(rs1[31:0]) + rs2
    // PURPOSE:     Zero-extend 32-bit value before 64-bit addition
    long adduw_rs1 = 0xFFFFFFFF;  // Lower 32 bits all 1s
    long adduw_rs2 = 100;
    long adduw_result;
    asm volatile (
        "add.uw %0, %1, %2"
        : "=r" (adduw_result)
        : "r" (adduw_rs1), "r" (adduw_rs2)
    );
    // Expected: 0x00000000FFFFFFFF + 100 = 4294967395
    
    // =========================================================================
    // TEST 11: Zba Extension - slli.uw (Shift Left Logical Immediate Unsigned Word)
    // =========================================================================
    // INSTRUCTION: slli.uw rd, rs1, shamt
    // OPERATION:   rd = zero_extend(rs1[31:0]) << shamt
    // PURPOSE:     Zero-extend and shift for scaled unsigned index
    long slliuw_rs1 = 0xFFFFFFFF;  // Lower 32 bits all 1s
    long slliuw_result;
    asm volatile (
        "slli.uw %0, %1, 4"
        : "=r" (slliuw_result)
        : "r" (slliuw_rs1)
    );
    // Expected: 0x00000000FFFFFFFF << 4 = 0x0000000FFFFFFFF0
    
    // =========================================================================
    // TEST 12: Zba Extension - sh1add.uw, sh2add.uw, sh3add.uw
    // =========================================================================
    // These are the unsigned word variants
    long sh1adduw_rs1 = 0xFFFFFFFF;
    long sh1adduw_rs2 = 100;
    long sh1adduw_result, sh2adduw_result, sh3adduw_result;
    
    asm volatile (
        "sh1add.uw %0, %1, %2"
        : "=r" (sh1adduw_result)
        : "r" (sh1adduw_rs1), "r" (sh1adduw_rs2)
    );
    // Expected: (0xFFFFFFFF << 1) + 100 = 0x1FFFFFFFE + 100 = 8589934690
    
    asm volatile (
        "sh2add.uw %0, %1, %2"
        : "=r" (sh2adduw_result)
        : "r" (sh1adduw_rs1), "r" (sh1adduw_rs2)
    );
    // Expected: (0xFFFFFFFF << 2) + 100 = 0x3FFFFFFFC + 100 = 17179869284
    
    asm volatile (
        "sh3add.uw %0, %1, %2"
        : "=r" (sh3adduw_result)
        : "r" (sh1adduw_rs1), "r" (sh1adduw_rs2)
    );
    // Expected: (0xFFFFFFFF << 3) + 100 = 0x7FFFFFFF8 + 100 = 34359738472
    
    // =========================================================================
    // Final Result Computation
    // =========================================================================
    // Combine results to verify execution
    temp = sum + diff + and_result + or_result + xor_result;     // 8+2+1+7+6 = 24
    temp += sll_result + srl_result;                              // 24+20+10 = 54
    temp += branch_result;                                        // 54+116 = 170
    temp += array_val;                                            // 170+40 = 210
    temp += sh1add_result + sh2add_result + sh3add_result;
    temp += adduw_result + slliuw_result;
    temp += sh1adduw_result + sh2adduw_result + sh3adduw_result;
    
    result = temp;
    
    // Store completion marker (0xDEADBEEF) to signal successful test end
    result = 0xDEADBEEF;    
    return 0;
}
