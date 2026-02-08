//-----------------------------------------------------------------------------
// Module: riscv_core_id_ex_reg
// Description: ID/EX Pipeline Register
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_id_ex_reg (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         flush,
    
    // ID stage data inputs
    input  wire [63:0]  pc_id,
    input  wire [63:0]  pc_plus4_id,
    input  wire [63:0]  rs1_data_id,
    input  wire [63:0]  rs2_data_id,
    input  wire [63:0]  imm_ext_id,
    input  wire [4:0]   rs1_addr_id,
    input  wire [4:0]   rs2_addr_id,
    input  wire [4:0]   rd_addr_id,
    input  wire [2:0]   funct3_id,
    
    // ID stage control inputs
    input  wire         reg_write_id,
    input  wire [1:0]   result_src_id,
    input  wire         mem_write_id,
    input  wire         branch_id,
    input  wire         jump_id,
    input  wire         jal_id,
    input  wire [4:0]   alu_control_id,
    input  wire         alu_src_id,
    input  wire         is_word_id,
    
    // EX stage data outputs
    output logic [63:0] pc_ex,
    output logic [63:0] pc_plus4_ex,
    output logic [63:0] rs1_data_ex,
    output logic [63:0] rs2_data_ex,
    output logic [63:0] imm_ext_ex,
    output logic [4:0]  rs1_addr_ex,
    output logic [4:0]  rs2_addr_ex,
    output logic [4:0]  rd_addr_ex,
    output logic [2:0]  funct3_ex,
    
    // EX stage control outputs
    output logic        reg_write_ex,
    output logic [1:0]  result_src_ex,
    output logic        mem_write_ex,
    output logic        branch_ex,
    output logic        jump_ex,
    output logic        jal_ex,
    output logic [4:0]  alu_control_ex,
    output logic        alu_src_ex,
    output logic        is_word_ex
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n || flush) begin
            // Data signals
            pc_ex          <= 64'h0;
            pc_plus4_ex    <= 64'h0;
            rs1_data_ex    <= 64'h0;
            rs2_data_ex    <= 64'h0;
            imm_ext_ex     <= 64'h0;
            rs1_addr_ex    <= 5'h0;
            rs2_addr_ex    <= 5'h0;
            rd_addr_ex     <= 5'h0;
            funct3_ex      <= 3'h0;
            // Control signals (flush to NOP)
            reg_write_ex   <= 1'b0;
            result_src_ex  <= 2'b00;
            mem_write_ex   <= 1'b0;
            branch_ex      <= 1'b0;
            jump_ex        <= 1'b0;
            jal_ex         <= 1'b0;
            alu_control_ex <= 5'b00000;
            alu_src_ex     <= 1'b0;
            is_word_ex     <= 1'b0;
        end
        else begin
            // Data signals
            pc_ex          <= pc_id;
            pc_plus4_ex    <= pc_plus4_id;
            rs1_data_ex    <= rs1_data_id;
            rs2_data_ex    <= rs2_data_id;
            imm_ext_ex     <= imm_ext_id;
            rs1_addr_ex    <= rs1_addr_id;
            rs2_addr_ex    <= rs2_addr_id;
            rd_addr_ex     <= rd_addr_id;
            funct3_ex      <= funct3_id;
            // Control signals
            reg_write_ex   <= reg_write_id;
            result_src_ex  <= result_src_id;
            mem_write_ex   <= mem_write_id;
            branch_ex      <= branch_id;
            jump_ex        <= jump_id;
            jal_ex         <= jal_id;
            alu_control_ex <= alu_control_id;
            alu_src_ex     <= alu_src_id;
            is_word_ex     <= is_word_id;
        end
    end

endmodule

`default_nettype wire
