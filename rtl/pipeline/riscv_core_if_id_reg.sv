//-----------------------------------------------------------------------------
// Module: riscv_core_if_id_reg
// Description: IF/ID Pipeline Register
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_if_id_reg (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         stall,
    input  wire         flush,
    
    // IF stage inputs
    input  wire [63:0]  pc_if,
    input  wire [63:0]  pc_plus4_if,
    input  wire [31:0]  instr_if,
    
    // ID stage outputs
    output logic [63:0] pc_id,
    output logic [63:0] pc_plus4_id,
    output logic [31:0] instr_id
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_id       <= 64'h0;
            pc_plus4_id <= 64'h0;
            instr_id    <= 32'h00000013;  // NOP (addi x0, x0, 0)
        end
        else if (flush) begin
            pc_id       <= 64'h0;
            pc_plus4_id <= 64'h0;
            instr_id    <= 32'h00000013;  // NOP
        end
        else if (!stall) begin
            pc_id       <= pc_if;
            pc_plus4_id <= pc_plus4_if;
            instr_id    <= instr_if;
        end
    end

endmodule

`default_nettype wire
