//-----------------------------------------------------------------------------
// Module: riscv_core_mem_wb_reg
// Description: MEM/WB Pipeline Register
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_mem_wb_reg (
    input  wire         clk,
    input  wire         rst_n,
    
    // MEM stage inputs
    input  wire [63:0]  pc_plus4_mem,
    input  wire [63:0]  alu_result_mem,
    input  wire [63:0]  read_data_mem,
    input  wire [4:0]   rd_addr_mem,
    input  wire         reg_write_mem,
    input  wire [1:0]   result_src_mem,
    
    // WB stage outputs
    output logic [63:0] pc_plus4_wb,
    output logic [63:0] alu_result_wb,
    output logic [63:0] read_data_wb,
    output logic [4:0]  rd_addr_wb,
    output logic        reg_write_wb,
    output logic [1:0]  result_src_wb
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_plus4_wb   <= 64'h0;
            alu_result_wb <= 64'h0;
            read_data_wb  <= 64'h0;
            rd_addr_wb    <= 5'h0;
            reg_write_wb  <= 1'b0;
            result_src_wb <= 2'b00;
        end
        else begin
            pc_plus4_wb   <= pc_plus4_mem;
            alu_result_wb <= alu_result_mem;
            read_data_wb  <= read_data_mem;
            rd_addr_wb    <= rd_addr_mem;
            reg_write_wb  <= reg_write_mem;
            result_src_wb <= result_src_mem;
        end
    end

endmodule

`default_nettype wire
