// Test Program for RV64I-Zba Processor
// Tests RV64I base instructions and Zba extension via inline asm

volatile long result;
volatile long test_data[8] = {10, 20, 30, 40, 50, 60, 70, 80};

int main() {
    long a = 5;
    long b = 3;
    long temp;

    long sum = a + b;
    long diff = a - b;
    result = sum;

    long and_result = a & b;
    long or_result = a | b;
    long xor_result = a ^ b;

    long sll_result = a << 2;
    long srl_result = 40 >> 2;
    long neg = -16;
    long sra_result = neg >> 2;

    long slt_result = (a < b) ? 1 : 0;
    long slt_result2 = (b < a) ? 1 : 0;

    test_data[0] = sum;
    long loaded = test_data[0];
    long array_val = test_data[3];

    int *int_ptr = (int*)test_data;
    int word_val = int_ptr[3];

    long branch_result = 0;
    if (sum > 0) branch_result = 100;
    if (a == 5) branch_result += 10;
    if (b != 10) branch_result += 5;
    if (a >= b) branch_result += 1;

    // sh1add: rd = (rs1 << 1) + rs2
    long sh1add_rs1 = 5, sh1add_rs2 = 100, sh1add_result;
    asm volatile ("sh1add %0, %1, %2" : "=r" (sh1add_result) : "r" (sh1add_rs1), "r" (sh1add_rs2));

    // sh2add: rd = (rs1 << 2) + rs2
    long sh2add_rs1 = 5, sh2add_rs2 = 100, sh2add_result;
    asm volatile ("sh2add %0, %1, %2" : "=r" (sh2add_result) : "r" (sh2add_rs1), "r" (sh2add_rs2));

    // sh3add: rd = (rs1 << 3) + rs2
    long sh3add_rs1 = 5, sh3add_rs2 = 100, sh3add_result;
    asm volatile ("sh3add %0, %1, %2" : "=r" (sh3add_result) : "r" (sh3add_rs1), "r" (sh3add_rs2));

    // add.uw: rd = zero_extend(rs1[31:0]) + rs2
    long adduw_rs1 = 0xFFFFFFFF, adduw_rs2 = 100, adduw_result;
    asm volatile ("add.uw %0, %1, %2" : "=r" (adduw_result) : "r" (adduw_rs1), "r" (adduw_rs2));

    // slli.uw: rd = zero_extend(rs1[31:0]) << shamt
    long slliuw_rs1 = 0xFFFFFFFF, slliuw_result;
    asm volatile ("slli.uw %0, %1, 4" : "=r" (slliuw_result) : "r" (slliuw_rs1));

    // sh*add.uw: unsigned word variants
    long sh1adduw_rs1 = 0xFFFFFFFF, sh1adduw_rs2 = 100;
    long sh1adduw_result, sh2adduw_result, sh3adduw_result;
    asm volatile ("sh1add.uw %0, %1, %2" : "=r" (sh1adduw_result) : "r" (sh1adduw_rs1), "r" (sh1adduw_rs2));
    asm volatile ("sh2add.uw %0, %1, %2" : "=r" (sh2adduw_result) : "r" (sh1adduw_rs1), "r" (sh1adduw_rs2));
    asm volatile ("sh3add.uw %0, %1, %2" : "=r" (sh3adduw_result) : "r" (sh1adduw_rs1), "r" (sh1adduw_rs2));

    temp = sum + diff + and_result + or_result + xor_result;
    temp += sll_result + srl_result;
    temp += branch_result;
    temp += array_val;
    temp += sh1add_result + sh2add_result + sh3add_result;
    temp += adduw_result + slliuw_result;
    temp += sh1adduw_result + sh2adduw_result + sh3adduw_result;
    result = temp;

    result = 0xDEADBEEF;  // completion marker
    return 0;
}
