// 32x64-bit Register File (x0 is hardwired to 0)
`default_nettype none

module riscv_core_reg_file (
    input  wire         clk,
    input  wire         rst_n,

    // Read ports
    input  wire [4:0]   rs1_addr,
    input  wire [4:0]   rs2_addr,
    output logic [63:0] rs1_data,
    output logic [63:0] rs2_data,

    // Write port
    input  wire [4:0]   rd_addr,
    input  wire [63:0]  rd_data,
    input  wire         we
);

    // Register array (x0 is always 0)
    logic [63:0] regs [0:31];

    // Write logic (synchronous, write-through for x0)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < 32; i++) begin
                regs[i] <= 64'h0;
            end
        end
        else if (we && (rd_addr != 5'h0)) begin
            regs[rd_addr] <= rd_data;
        end
    end

    // Read logic (combinational with bypass for simultaneous read/write)
    always_comb begin
        // RS1 read with write bypass
        if (rs1_addr == 5'h0)
            rs1_data = 64'h0;
        else if (we && (rs1_addr == rd_addr))
            rs1_data = rd_data;  // Write-through bypass
        else
            rs1_data = regs[rs1_addr];

        // RS2 read with write bypass
        if (rs2_addr == 5'h0)
            rs2_data = 64'h0;
        else if (we && (rs2_addr == rd_addr))
            rs2_data = rd_data;  // Write-through bypass
        else
            rs2_data = regs[rs2_addr];
    end

endmodule

`default_nettype wire
