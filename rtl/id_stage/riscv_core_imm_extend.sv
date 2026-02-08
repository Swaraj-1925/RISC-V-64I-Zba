// Immediate Extension Unit for RV64I
`default_nettype none

module riscv_core_imm_extend (
    input  wire [24:0]  instr,       // instr[31:7]
    input  wire [6:0]   opcode,
    output logic [63:0] imm_ext
);

    // Opcode definitions
    localparam logic [6:0] OP_LOAD     = 7'b0000011;
    localparam logic [6:0] OP_STORE    = 7'b0100011;
    localparam logic [6:0] OP_BRANCH   = 7'b1100011;
    localparam logic [6:0] OP_JALR     = 7'b1100111;
    localparam logic [6:0] OP_JAL      = 7'b1101111;
    localparam logic [6:0] OP_OP_IMM   = 7'b0010011;
    localparam logic [6:0] OP_OP_IMM_W = 7'b0011011;
    localparam logic [6:0] OP_LUI      = 7'b0110111;
    localparam logic [6:0] OP_AUIPC    = 7'b0010111;

    always_comb begin
        case (opcode)
            // I-type: Sign-extended 12-bit immediate
            OP_OP_IMM, OP_OP_IMM_W, OP_LOAD, OP_JALR: begin
                imm_ext = {{52{instr[24]}}, instr[24:13]};  // instr[31:20]
            end

            // S-type: Sign-extended 12-bit immediate (split)
            OP_STORE: begin
                imm_ext = {{52{instr[24]}}, instr[24:18], instr[4:0]};  // {instr[31:25], instr[11:7]}
            end

            // B-type: Sign-extended 13-bit immediate (bit 0 is implicit 0)
            OP_BRANCH: begin
                imm_ext = {{51{instr[24]}}, instr[24], instr[0], instr[23:18], instr[4:1], 1'b0};
                // {instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}
            end

            // J-type: Sign-extended 21-bit immediate (bit 0 is implicit 0)
            OP_JAL: begin
                imm_ext = {{43{instr[24]}}, instr[24], instr[12:5], instr[13], instr[23:14], 1'b0};
                // {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0}
            end

            // U-type: 20-bit immediate shifted left by 12
            OP_LUI, OP_AUIPC: begin
                imm_ext = {{32{instr[24]}}, instr[24:5], 12'b0};  // {instr[31:12], 12'b0}
            end

            default: begin
                imm_ext = 64'h0;
            end
        endcase
    end

endmodule

`default_nettype wire
