//-----------------------------------------------------------------------------
// Module: riscv_core_ex_mem_reg
// Description: EX/MEM Pipeline Register
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_ex_mem_reg (
    input  wire         clk,
    input  wire         rst_n,
    
    // EX stage inputs
    input  wire [63:0]  pc_plus4_ex,
    input  wire [63:0]  alu_result_ex,
    input  wire [63:0]  write_data_ex,
    input  wire [4:0]   rd_addr_ex,
    input  wire [2:0]   funct3_ex,
    input  wire         reg_write_ex,
    input  wire [1:0]   result_src_ex,
    input  wire         mem_write_ex,
    
    // MEM stage outputs
    output logic [63:0] pc_plus4_mem,
    output logic [63:0] alu_result_mem,
    output logic [63:0] write_data_mem,
    output logic [4:0]  rd_addr_mem,
    output logic [2:0]  funct3_mem,
    output logic        reg_write_mem,
    output logic [1:0]  result_src_mem,
    output logic        mem_write_mem
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_plus4_mem   <= 64'h0;
            alu_result_mem <= 64'h0;
            write_data_mem <= 64'h0;
            rd_addr_mem    <= 5'h0;
            funct3_mem     <= 3'h0;
            reg_write_mem  <= 1'b0;
            result_src_mem <= 2'b00;
            mem_write_mem  <= 1'b0;
        end
        else begin
            pc_plus4_mem   <= pc_plus4_ex;
            alu_result_mem <= alu_result_ex;
            write_data_mem <= write_data_ex;
            rd_addr_mem    <= rd_addr_ex;
            funct3_mem     <= funct3_ex;
            reg_write_mem  <= reg_write_ex;
            result_src_mem <= result_src_ex;
            mem_write_mem  <= mem_write_ex;
        end
    end

endmodule

`default_nettype wire
