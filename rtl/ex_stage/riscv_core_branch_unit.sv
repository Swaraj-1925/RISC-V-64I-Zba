//-----------------------------------------------------------------------------
// Module: riscv_core_branch_unit
// Description: Branch Condition Evaluation Unit
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_branch_unit (
    input  wire [63:0]  src_a,
    input  wire [63:0]  src_b,
    input  wire [2:0]   funct3,
    output logic        branch_taken
);

    // Branch funct3 codes
    localparam logic [2:0] FUNCT3_BEQ  = 3'b000;
    localparam logic [2:0] FUNCT3_BNE  = 3'b001;
    localparam logic [2:0] FUNCT3_BLT  = 3'b100;
    localparam logic [2:0] FUNCT3_BGE  = 3'b101;
    localparam logic [2:0] FUNCT3_BLTU = 3'b110;
    localparam logic [2:0] FUNCT3_BGEU = 3'b111;

    always_comb begin
        case (funct3)
            FUNCT3_BEQ:  branch_taken = (src_a == src_b);
            FUNCT3_BNE:  branch_taken = (src_a != src_b);
            FUNCT3_BLT:  branch_taken = ($signed(src_a) < $signed(src_b));
            FUNCT3_BGE:  branch_taken = ($signed(src_a) >= $signed(src_b));
            FUNCT3_BLTU: branch_taken = (src_a < src_b);
            FUNCT3_BGEU: branch_taken = (src_a >= src_b);
            default:     branch_taken = 1'b0;
        endcase
    end

endmodule

`default_nettype wire
