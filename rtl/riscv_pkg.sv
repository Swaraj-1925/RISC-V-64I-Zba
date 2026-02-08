//-----------------------------------------------------------------------------
// Package: riscv_pkg
// Description: Constants, types, and parameters for RV64I-Zba processor
//-----------------------------------------------------------------------------
package riscv_pkg;

    //=========================================================================
    // Data Width Parameters
    //=========================================================================
    parameter int XLEN = 64;          // Register width
    parameter int ILEN = 32;          // Instruction width

    //=========================================================================
    // Opcodes (7-bit)
    //=========================================================================
    typedef enum logic [6:0] {
        OP_LOAD     = 7'b0000011,  // Load instructions
        OP_STORE    = 7'b0100011,  // Store instructions
        OP_BRANCH   = 7'b1100011,  // Branch instructions
        OP_JALR     = 7'b1100111,  // JALR
        OP_JAL      = 7'b1101111,  // JAL
        OP_OP_IMM   = 7'b0010011,  // I-type ALU
        OP_OP       = 7'b0110011,  // R-type ALU
        OP_OP_IMM_W = 7'b0011011,  // I-type ALU (word)
        OP_OP_W     = 7'b0111011,  // R-type ALU (word)
        OP_LUI      = 7'b0110111,  // LUI
        OP_AUIPC    = 7'b0010111   // AUIPC
    } opcode_e;

    //=========================================================================
    // Funct3 Values
    //=========================================================================
    // ALU Operations
    parameter logic [2:0] FUNCT3_ADD_SUB = 3'b000;
    parameter logic [2:0] FUNCT3_SLL     = 3'b001;
    parameter logic [2:0] FUNCT3_SLT     = 3'b010;
    parameter logic [2:0] FUNCT3_SLTU    = 3'b011;
    parameter logic [2:0] FUNCT3_XOR     = 3'b100;
    parameter logic [2:0] FUNCT3_SRL_SRA = 3'b101;
    parameter logic [2:0] FUNCT3_OR      = 3'b110;
    parameter logic [2:0] FUNCT3_AND     = 3'b111;

    // Zba shift-and-add (R-type, shares funct3 with SLT, XOR, OR)
    parameter logic [2:0] FUNCT3_SH1ADD  = 3'b010;  // sh1add
    parameter logic [2:0] FUNCT3_SH2ADD  = 3'b100;  // sh2add
    parameter logic [2:0] FUNCT3_SH3ADD  = 3'b110;  // sh3add

    // Branch Operations
    parameter logic [2:0] FUNCT3_BEQ  = 3'b000;
    parameter logic [2:0] FUNCT3_BNE  = 3'b001;
    parameter logic [2:0] FUNCT3_BLT  = 3'b100;
    parameter logic [2:0] FUNCT3_BGE  = 3'b101;
    parameter logic [2:0] FUNCT3_BLTU = 3'b110;
    parameter logic [2:0] FUNCT3_BGEU = 3'b111;

    // Load/Store Size
    parameter logic [2:0] FUNCT3_BYTE  = 3'b000;  // LB, SB
    parameter logic [2:0] FUNCT3_HALF  = 3'b001;  // LH, SH
    parameter logic [2:0] FUNCT3_WORD  = 3'b010;  // LW, SW
    parameter logic [2:0] FUNCT3_DWORD = 3'b011;  // LD, SD
    parameter logic [2:0] FUNCT3_BYTEU = 3'b100;  // LBU
    parameter logic [2:0] FUNCT3_HALFU = 3'b101;  // LHU
    parameter logic [2:0] FUNCT3_WORDU = 3'b110;  // LWU

    //=========================================================================
    // Funct7 Values
    //=========================================================================
    parameter logic [6:0] FUNCT7_NORMAL = 7'b0000000;  // Normal operation
    parameter logic [6:0] FUNCT7_ALT    = 7'b0100000;  // SUB, SRA
    parameter logic [6:0] FUNCT7_ZBA    = 7'b0010000;  // Zba sh*add
    parameter logic [6:0] FUNCT7_ADDUW  = 7'b0000100;  // add.uw
    parameter logic [6:0] FUNCT7_SLLIUW = 7'b0000100;  // slli.uw (bit 5 = 1)

    //=========================================================================
    // ALU Control Signals
    //=========================================================================
    typedef enum logic [4:0] {
        ALU_ADD      = 5'b00000,
        ALU_SUB      = 5'b00001,
        ALU_AND      = 5'b00010,
        ALU_OR       = 5'b00011,
        ALU_SLL      = 5'b00100,
        ALU_SLT      = 5'b00101,
        ALU_XOR      = 5'b00110,
        ALU_SRL      = 5'b00111,
        ALU_SLTU     = 5'b01000,
        ALU_SRA      = 5'b01111,
        // Zba operations
        ALU_SH1ADD   = 5'b10001,
        ALU_SH2ADD   = 5'b10010,
        ALU_SH3ADD   = 5'b10011,
        ALU_ADDUW    = 5'b10100,
        ALU_SH1ADDUW = 5'b10101,
        ALU_SH2ADDUW = 5'b10110,
        ALU_SH3ADDUW = 5'b10111,
        ALU_SLLIUW   = 5'b11000
    } alu_op_e;

    //=========================================================================
    // Immediate Source Types
    //=========================================================================
    typedef enum logic [2:0] {
        IMM_I = 3'b000,  // I-type
        IMM_S = 3'b001,  // S-type
        IMM_B = 3'b010,  // B-type
        IMM_J = 3'b011,  // J-type
        IMM_U = 3'b100   // U-type
    } imm_src_e;

    //=========================================================================
    // Result Source (Writeback MUX)
    //=========================================================================
    typedef enum logic [1:0] {
        RESULT_ALU  = 2'b00,  // ALU result
        RESULT_MEM  = 2'b01,  // Memory load
        RESULT_PC4  = 2'b10   // PC + 4 (for JAL/JALR)
    } result_src_e;

    //=========================================================================
    // Forwarding MUX Select
    //=========================================================================
    typedef enum logic [1:0] {
        FWD_NONE   = 2'b00,  // No forwarding
        FWD_WB     = 2'b01,  // Forward from WB stage
        FWD_MEM    = 2'b10   // Forward from MEM stage
    } forward_e;

endpackage
