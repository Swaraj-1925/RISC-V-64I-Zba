// Main Instruction Decoder for RV64I + Zba
`default_nettype none

module riscv_core_main_decoder (
    input  wire [6:0]   opcode,
    input  wire [2:0]   funct3,
    input  wire [6:0]   funct7,

    output logic        reg_write,
    output logic [1:0]  result_src,
    output logic        mem_write,
    output logic        branch,
    output logic        jump,
    output logic        jal,         // 1 for JAL, 0 for JALR (PC vs rs1 base)
    output logic        alu_src,     // 0 = rs2, 1 = immediate
    output logic        is_word,     // Word instruction (32-bit)
    output logic [4:0]  alu_control
);

    // Opcode definitions
    localparam logic [6:0] OP_LOAD     = 7'b0000011;
    localparam logic [6:0] OP_STORE    = 7'b0100011;
    localparam logic [6:0] OP_BRANCH   = 7'b1100011;
    localparam logic [6:0] OP_JALR     = 7'b1100111;
    localparam logic [6:0] OP_JAL      = 7'b1101111;
    localparam logic [6:0] OP_OP_IMM   = 7'b0010011;
    localparam logic [6:0] OP_OP       = 7'b0110011;
    localparam logic [6:0] OP_OP_IMM_W = 7'b0011011;
    localparam logic [6:0] OP_OP_W     = 7'b0111011;
    localparam logic [6:0] OP_LUI      = 7'b0110111;
    localparam logic [6:0] OP_AUIPC    = 7'b0010111;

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

    // Funct7 values
    localparam logic [6:0] FUNCT7_ZBA   = 7'b0010000;
    localparam logic [6:0] FUNCT7_ADDUW = 7'b0000100;

    // Main decoder logic
    always_comb begin
        reg_write   = 1'b0;
        result_src  = 2'b00;  // ALU result
        mem_write   = 1'b0;
        branch      = 1'b0;
        jump        = 1'b0;
        jal         = 1'b0;
        alu_src     = 1'b0;   // rs2
        is_word     = 1'b0;
        alu_control = ALU_ADD;

        case (opcode)
            // R-type: Register-Register Operations
            OP_OP: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;  // rs2

                // Check for Zba instructions first
                if (funct7 == FUNCT7_ZBA) begin
                    case (funct3)
                        3'b010: alu_control = ALU_SH1ADD;
                        3'b100: alu_control = ALU_SH2ADD;
                        3'b110: alu_control = ALU_SH3ADD;
                        default: alu_control = ALU_ADD;
                    endcase
                end
                else begin
                    // Standard RV64I R-type
                    case (funct3)
                        3'b000: alu_control = (funct7[5]) ? ALU_SUB : ALU_ADD;
                        3'b001: alu_control = ALU_SLL;
                        3'b010: alu_control = ALU_SLT;
                        3'b011: alu_control = ALU_SLTU;
                        3'b100: alu_control = ALU_XOR;
                        3'b101: alu_control = (funct7[5]) ? ALU_SRA : ALU_SRL;
                        3'b110: alu_control = ALU_OR;
                        3'b111: alu_control = ALU_AND;
                        default: alu_control = ALU_ADD;
                    endcase
                end
            end

            // R-type Word: 32-bit Operations (addw, subw, etc.) + Zba .uw
            OP_OP_W: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;
                is_word   = 1'b1;

                // Check for Zba .uw instructions
                if (funct7 == FUNCT7_ZBA) begin
                    case (funct3)
                        3'b010: alu_control = ALU_SH1ADDUW;
                        3'b100: alu_control = ALU_SH2ADDUW;
                        3'b110: alu_control = ALU_SH3ADDUW;
                        default: alu_control = ALU_ADD;
                    endcase
                end
                else if (funct7 == FUNCT7_ADDUW) begin
                    alu_control = ALU_ADDUW;
                end
                else begin
                    // Standard RV64I word operations
                    case (funct3)
                        3'b000: alu_control = (funct7[5]) ? ALU_SUB : ALU_ADD;
                        3'b001: alu_control = ALU_SLL;
                        3'b101: alu_control = (funct7[5]) ? ALU_SRA : ALU_SRL;
                        default: alu_control = ALU_ADD;
                    endcase
                end
            end

            // I-type: Register-Immediate Operations
            OP_OP_IMM: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;  // immediate

                case (funct3)
                    3'b000: alu_control = ALU_ADD;  // ADDI (no SUBI)
                    3'b001: alu_control = ALU_SLL;
                    3'b010: alu_control = ALU_SLT;
                    3'b011: alu_control = ALU_SLTU;
                    3'b100: alu_control = ALU_XOR;
                    3'b101: alu_control = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110: alu_control = ALU_OR;
                    3'b111: alu_control = ALU_AND;
                    default: alu_control = ALU_ADD;
                endcase
            end

            // I-type Word: 32-bit Immediate Operations + slli.uw
            OP_OP_IMM_W: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                is_word   = 1'b1;

                // Check for slli.uw (funct7 = 7'b0000100, bit 2 is set)
                if ((funct3 == 3'b001) && (funct7[2])) begin
                    alu_control = ALU_SLLIUW;
                end
                else begin
                    case (funct3)
                        3'b000: alu_control = ALU_ADD;  // ADDIW
                        3'b001: alu_control = ALU_SLL;   // SLLIW
                        3'b101: alu_control = (funct7[5]) ? ALU_SRA : ALU_SRL;
                        default: alu_control = ALU_ADD;
                    endcase
                end
            end

            OP_LOAD: begin
                reg_write   = 1'b1;
                result_src  = 2'b01;  // Memory data
                alu_src     = 1'b1;   // immediate offset
                alu_control = ALU_ADD;
            end

            OP_STORE: begin
                mem_write   = 1'b1;
                alu_src     = 1'b1;   // immediate offset
                alu_control = ALU_ADD;
            end

            OP_BRANCH: begin
                branch      = 1'b1;
                alu_src     = 1'b1;   // immediate for target
                alu_control = ALU_ADD;  // PC + offset
            end
            OP_JAL: begin
                reg_write   = 1'b1;
                result_src  = 2'b10;  // PC+4
                jump        = 1'b1;
                jal         = 1'b1;   // Use PC as base
                alu_control = ALU_ADD;
            end
            OP_JALR: begin
                reg_write   = 1'b1;
                result_src  = 2'b10;  // PC+4
                jump        = 1'b1;
                jal         = 1'b0;   // Use rs1 as base
                alu_src     = 1'b1;   // immediate
                alu_control = ALU_ADD;
            end
            OP_LUI: begin
                reg_write   = 1'b1;
                alu_src     = 1'b1;
                alu_control = ALU_ADD;  // Pass through (add to 0)
            end
            OP_AUIPC: begin
                reg_write   = 1'b1;
                alu_src     = 1'b1;
                alu_control = ALU_ADD;  // PC + immediate (handled in EX)
            end

            default: begin
                // NOP / Illegal instruction
                reg_write   = 1'b0;
                result_src  = 2'b00;
                mem_write   = 1'b0;
            end
        endcase
    end

endmodule

`default_nettype wire
