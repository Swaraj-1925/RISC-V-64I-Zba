// ALU with RV64I operations and Zba extension support
`default_nettype none

module riscv_core_alu (
    input  wire [63:0]  src_a,
    input  wire [63:0]  src_b,
    input  wire [4:0]   alu_control,
    input  wire         is_word,      // Word instruction (32-bit)
    output logic [63:0] result
);

    // ALU operation codes
    localparam logic [4:0] ALU_ADD      = 5'b00000;
    localparam logic [4:0] ALU_SUB      = 5'b00001;
    localparam logic [4:0] ALU_AND      = 5'b00010;
    localparam logic [4:0] ALU_OR       = 5'b00011;
    localparam logic [4:0] ALU_SLL      = 5'b00100;
    localparam logic [4:0] ALU_SLT      = 5'b00101;
    localparam logic [4:0] ALU_XOR      = 5'b00110;
    localparam logic [4:0] ALU_SRL      = 5'b00111;
    localparam logic [4:0] ALU_SLTU     = 5'b01000;
    localparam logic [4:0] ALU_SRA      = 5'b01111;
    // Zba operations
    localparam logic [4:0] ALU_SH1ADD   = 5'b10001;
    localparam logic [4:0] ALU_SH2ADD   = 5'b10010;
    localparam logic [4:0] ALU_SH3ADD   = 5'b10011;
    localparam logic [4:0] ALU_ADDUW    = 5'b10100;
    localparam logic [4:0] ALU_SH1ADDUW = 5'b10101;
    localparam logic [4:0] ALU_SH2ADDUW = 5'b10110;
    localparam logic [4:0] ALU_SH3ADDUW = 5'b10111;
    localparam logic [4:0] ALU_SLLIUW   = 5'b11000;

    // Internal results
    logic [63:0] result_full;
    logic [63:0] src_a_zext;      // Zero-extended lower 32 bits of src_a
    logic [5:0]  shamt;           // Shift amount

    // Zero-extend lower 32 bits (for Zba .uw instructions)
    assign src_a_zext = {32'b0, src_a[31:0]};

    // Shift amounts
    assign shamt  = src_b[5:0];   // 6-bit for 64-bit shifts

    always_comb begin
        case (alu_control)
            // Standard RV64I Operations
            ALU_ADD:  result_full = src_a + src_b;
            ALU_SUB:  result_full = src_a - src_b;
            ALU_AND:  result_full = src_a & src_b;
            ALU_OR:   result_full = src_a | src_b;
            ALU_XOR:  result_full = src_a ^ src_b;
            ALU_SLL:  result_full = src_a << shamt;
            ALU_SRL:  result_full = src_a >> shamt;
            ALU_SRA:  result_full = $signed(src_a) >>> shamt;
            ALU_SLT:  result_full = ($signed(src_a) < $signed(src_b)) ? 64'd1 : 64'd0;
            ALU_SLTU: result_full = (src_a < src_b) ? 64'd1 : 64'd0;

            // Zba Extension: Shift-and-Add (64-bit)
            ALU_SH1ADD: result_full = (src_a << 1) + src_b;  // rd = (rs1 << 1) + rs2
            ALU_SH2ADD: result_full = (src_a << 2) + src_b;  // rd = (rs1 << 2) + rs2
            ALU_SH3ADD: result_full = (src_a << 3) + src_b;  // rd = (rs1 << 3) + rs2
            // Zba Extension: Unsigned Word operations
            ALU_ADDUW:    result_full = src_a_zext + src_b;           // add.uw
            ALU_SH1ADDUW: result_full = (src_a_zext << 1) + src_b;    // sh1add.uw
            ALU_SH2ADDUW: result_full = (src_a_zext << 2) + src_b;    // sh2add.uw
            ALU_SH3ADDUW: result_full = (src_a_zext << 3) + src_b;    // sh3add.uw
            ALU_SLLIUW:   result_full = src_a_zext << shamt;          // slli.uw

            default: result_full = 64'h0;
        endcase
    end

    // sign-extend 32-bit result for word operations
    // important: only standard rv64i word ops (addw, subw, sllw, srlw, sraw) need sign-extension.
    // zba .uw operations (add.uw, sh*add.uw, slli.uw) produce full 64-bit results and must
    // not be sign-extended, even though is_word=1. do not add alu_adduw, alu_sh*adduw,
    // or ALU_SLLIUW to this list - it would incorrectly truncate the result!
    always_comb begin
        if (is_word &&
            (alu_control == ALU_ADD  || alu_control == ALU_SUB ||
             alu_control == ALU_SLL  || alu_control == ALU_SRL ||
             alu_control == ALU_SRA)) begin
            // Standard word operations: sign-extend the 32-bit result
            result = {{32{result_full[31]}}, result_full[31:0]};
        end
        else begin
            result = result_full;
        end
    end

endmodule

`default_nettype wire
