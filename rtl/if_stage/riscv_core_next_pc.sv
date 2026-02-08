//-----------------------------------------------------------------------------
// Module: riscv_core_next_pc
// Description: Program Counter and Next PC Logic
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_next_pc (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         stall,
    input  wire         pc_src,      // 1 = branch/jump taken
    input  wire [63:0]  pc_target,   // Branch/jump target
    output logic [63:0] pc,          // Current PC
    output logic [63:0] pc_plus4     // PC + 4
);

    logic [63:0] pc_next;

    // Next PC logic
    always_comb begin
        if (pc_src)
            pc_next = pc_target;
        else
            pc_next = pc_plus4;
    end

    // PC register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc <= 64'h0;
        else if (!stall)
            pc <= pc_next;
    end

    // PC + 4
    assign pc_plus4 = pc + 64'd4;

endmodule

`default_nettype wire
