//-----------------------------------------------------------------------------
// Module: riscv_core_top
// Description: Top-level RV64I-Zba pipelined processor core
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_top (
    input  wire         clk,
    input  wire         rst_n,
    
    // Instruction memory interface (read-only)
    output wire [63:0]  imem_addr,
    input  wire [31:0]  imem_rdata,
    
    // Data memory interface (read/write)
    output wire [63:0]  dmem_addr,
    output wire [63:0]  dmem_wdata,
    output reg  [7:0]   dmem_we,      // Byte write enables
    output wire         dmem_req,
    input  wire [63:0]  dmem_rdata
);

    // Local parameters for result source
    localparam logic [1:0] RESULT_ALU = 2'b00;
    localparam logic [1:0] RESULT_MEM = 2'b01;
    localparam logic [1:0] RESULT_PC4 = 2'b10;
    
    // Local parameters for forwarding
    localparam logic [1:0] FWD_NONE = 2'b00;
    localparam logic [1:0] FWD_WB   = 2'b01;
    localparam logic [1:0] FWD_MEM  = 2'b10;

    //=========================================================================
    // Pipeline Signals
    //=========================================================================
    
    // IF Stage signals
    logic [63:0] pc_if;
    logic [63:0] pc_plus4_if;
    logic [31:0] instr_if;
    
    // ID Stage signals
    logic [63:0] pc_id;
    logic [63:0] pc_plus4_id;
    logic [31:0] instr_id;
    logic [63:0] rs1_data_id;
    logic [63:0] rs2_data_id;
    logic [63:0] imm_ext_id;
    logic [4:0]  rs1_addr_id;
    logic [4:0]  rs2_addr_id;
    logic [4:0]  rd_addr_id;
    // Control signals
    logic        reg_write_id;
    logic [1:0]  result_src_id;
    logic        mem_write_id;
    logic        branch_id;
    logic        jump_id;
    logic        jal_id;
    logic [4:0]  alu_control_id;
    logic        alu_src_id;
    logic [2:0]  funct3_id;
    logic        is_word_id;
    
    // EX Stage signals
    logic [63:0] pc_ex;
    logic [63:0] pc_plus4_ex;
    logic [63:0] rs1_data_ex;
    logic [63:0] rs2_data_ex;
    logic [63:0] imm_ext_ex;
    logic [4:0]  rs1_addr_ex;
    logic [4:0]  rs2_addr_ex;
    logic [4:0]  rd_addr_ex;
    logic        reg_write_ex;
    logic [1:0]  result_src_ex;
    logic        mem_write_ex;
    logic        branch_ex;
    logic        jump_ex;
    logic        jal_ex;
    logic [4:0]  alu_control_ex;
    logic        alu_src_ex;
    logic [2:0]  funct3_ex;
    logic        is_word_ex;
    logic [63:0] alu_result_ex;
    logic [63:0] write_data_ex;
    logic [63:0] pc_target_ex;
    logic        pc_src_ex;
    
    // MEM Stage signals
    logic [63:0] pc_plus4_mem;
    logic [63:0] alu_result_mem;
    logic [63:0] write_data_mem;
    logic [4:0]  rd_addr_mem;
    logic        reg_write_mem;
    logic [1:0]  result_src_mem;
    logic        mem_write_mem;
    logic [2:0]  funct3_mem;
    logic [63:0] read_data_mem;
    
    // WB Stage signals
    logic [63:0] pc_plus4_wb;
    logic [63:0] alu_result_wb;
    logic [63:0] read_data_wb;
    logic [4:0]  rd_addr_wb;
    logic        reg_write_wb;
    logic [1:0]  result_src_wb;
    logic [63:0] result_wb;
    
    // Hazard signals
    logic        stall_if;
    logic        stall_id;
    logic        flush_id;
    logic        flush_ex;
    logic [1:0]  forward_a_ex;
    logic [1:0]  forward_b_ex;

    //=========================================================================
    // Instruction Fetch Stage
    //=========================================================================
    
    // Next PC Logic
    riscv_core_next_pc u_next_pc (
        .clk         (clk),
        .rst_n       (rst_n),
        .stall       (stall_if),
        .pc_src      (pc_src_ex),
        .pc_target   (pc_target_ex),
        .pc          (pc_if),
        .pc_plus4    (pc_plus4_if)
    );
    
    // Instruction memory interface
    assign imem_addr = pc_if;
    assign instr_if = imem_rdata;

    //=========================================================================
    // IF/ID Pipeline Register
    //=========================================================================
    
    riscv_core_if_id_reg u_if_id_reg (
        .clk         (clk),
        .rst_n       (rst_n),
        .stall       (stall_id),
        .flush       (flush_id),
        .pc_if       (pc_if),
        .pc_plus4_if (pc_plus4_if),
        .instr_if    (instr_if),
        .pc_id       (pc_id),
        .pc_plus4_id (pc_plus4_id),
        .instr_id    (instr_id)
    );

    //=========================================================================
    // Instruction Decode Stage
    //=========================================================================
    
    // Extract register addresses
    assign rs1_addr_id = instr_id[19:15];
    assign rs2_addr_id = instr_id[24:20];
    assign rd_addr_id  = instr_id[11:7];
    assign funct3_id   = instr_id[14:12];
    
    // Register File
    riscv_core_reg_file u_reg_file (
        .clk      (clk),
        .rst_n    (rst_n),
        .rs1_addr (rs1_addr_id),
        .rs2_addr (rs2_addr_id),
        .rd_addr  (rd_addr_wb),
        .rd_data  (result_wb),
        .we       (reg_write_wb),
        .rs1_data (rs1_data_id),
        .rs2_data (rs2_data_id)
    );
    
    // Main Decoder
    riscv_core_main_decoder u_main_decoder (
        .opcode     (instr_id[6:0]),
        .funct3     (instr_id[14:12]),
        .funct7     (instr_id[31:25]),
        .reg_write  (reg_write_id),
        .result_src (result_src_id),
        .mem_write  (mem_write_id),
        .branch     (branch_id),
        .jump       (jump_id),
        .jal        (jal_id),
        .alu_src    (alu_src_id),
        .is_word    (is_word_id),
        .alu_control(alu_control_id)
    );
    
    // Immediate Extend
    riscv_core_imm_extend u_imm_extend (
        .instr   (instr_id[31:7]),
        .opcode  (instr_id[6:0]),
        .imm_ext (imm_ext_id)
    );

    //=========================================================================
    // ID/EX Pipeline Register
    //=========================================================================
    
    riscv_core_id_ex_reg u_id_ex_reg (
        .clk           (clk),
        .rst_n         (rst_n),
        .flush         (flush_ex),
        // Data signals
        .pc_id         (pc_id),
        .pc_plus4_id   (pc_plus4_id),
        .rs1_data_id   (rs1_data_id),
        .rs2_data_id   (rs2_data_id),
        .imm_ext_id    (imm_ext_id),
        .rs1_addr_id   (rs1_addr_id),
        .rs2_addr_id   (rs2_addr_id),
        .rd_addr_id    (rd_addr_id),
        .funct3_id     (funct3_id),
        // Control signals
        .reg_write_id  (reg_write_id),
        .result_src_id (result_src_id),
        .mem_write_id  (mem_write_id),
        .branch_id     (branch_id),
        .jump_id       (jump_id),
        .jal_id        (jal_id),
        .alu_control_id(alu_control_id),
        .alu_src_id    (alu_src_id),
        .is_word_id    (is_word_id),
        // Outputs
        .pc_ex         (pc_ex),
        .pc_plus4_ex   (pc_plus4_ex),
        .rs1_data_ex   (rs1_data_ex),
        .rs2_data_ex   (rs2_data_ex),
        .imm_ext_ex    (imm_ext_ex),
        .rs1_addr_ex   (rs1_addr_ex),
        .rs2_addr_ex   (rs2_addr_ex),
        .rd_addr_ex    (rd_addr_ex),
        .funct3_ex     (funct3_ex),
        .reg_write_ex  (reg_write_ex),
        .result_src_ex (result_src_ex),
        .mem_write_ex  (mem_write_ex),
        .branch_ex     (branch_ex),
        .jump_ex       (jump_ex),
        .jal_ex        (jal_ex),
        .alu_control_ex(alu_control_ex),
        .alu_src_ex    (alu_src_ex),
        .is_word_ex    (is_word_ex)
    );

    //=========================================================================
    // Execute Stage
    //=========================================================================
    
    // Forwarding MUXes
    logic [63:0] src_a_fwd, src_b_fwd;
    
    always_comb begin
        case (forward_a_ex)
            FWD_MEM:  src_a_fwd = alu_result_mem;
            FWD_WB:   src_a_fwd = result_wb;
            default:  src_a_fwd = rs1_data_ex;
        endcase
    end
    
    always_comb begin
        case (forward_b_ex)
            FWD_MEM:  src_b_fwd = alu_result_mem;
            FWD_WB:   src_b_fwd = result_wb;
            default:  src_b_fwd = rs2_data_ex;
        endcase
    end
    
    // ALU source B mux (immediate or register)
    logic [63:0] alu_src_b;
    assign alu_src_b = alu_src_ex ? imm_ext_ex : src_b_fwd;
    assign write_data_ex = src_b_fwd;  // For stores
    
    // ALU
    riscv_core_alu u_alu (
        .src_a      (src_a_fwd),
        .src_b      (alu_src_b),
        .alu_control(alu_control_ex),
        .is_word    (is_word_ex),
        .result     (alu_result_ex)
    );
    
    // Branch Unit
    logic branch_taken;
    riscv_core_branch_unit u_branch_unit (
        .src_a       (src_a_fwd),
        .src_b       (src_b_fwd),
        .funct3      (funct3_ex),
        .branch_taken(branch_taken)
    );
    
    // PC target calculation
    // JAL and Branch: PC + immediate
    // JALR: rs1 + immediate (with bit 0 cleared)
    assign pc_target_ex = (jump_ex && !jal_ex) ? ((src_a_fwd + imm_ext_ex) & ~64'd1) :  // JALR
                                                  (pc_ex + imm_ext_ex);                  // JAL or Branch
    
    // PC source (branch taken or jump)
    assign pc_src_ex = (branch_ex & branch_taken) | jump_ex;

    //=========================================================================
    // EX/MEM Pipeline Register
    //=========================================================================
    
    riscv_core_ex_mem_reg u_ex_mem_reg (
        .clk            (clk),
        .rst_n          (rst_n),
        .pc_plus4_ex    (pc_plus4_ex),
        .alu_result_ex  (alu_result_ex),
        .write_data_ex  (write_data_ex),
        .rd_addr_ex     (rd_addr_ex),
        .funct3_ex      (funct3_ex),
        .reg_write_ex   (reg_write_ex),
        .result_src_ex  (result_src_ex),
        .mem_write_ex   (mem_write_ex),
        .pc_plus4_mem   (pc_plus4_mem),
        .alu_result_mem (alu_result_mem),
        .write_data_mem (write_data_mem),
        .rd_addr_mem    (rd_addr_mem),
        .funct3_mem     (funct3_mem),
        .reg_write_mem  (reg_write_mem),
        .result_src_mem (result_src_mem),
        .mem_write_mem  (mem_write_mem)
    );

    //=========================================================================
    // Memory Stage
    //=========================================================================
    
    // Data memory interface
    assign dmem_addr = alu_result_mem;
    assign dmem_req = mem_write_mem | (result_src_mem == RESULT_MEM);
    
    // Generate byte write enables based on funct3 and address
    logic [2:0] byte_offset;
    assign byte_offset = alu_result_mem[2:0];
    
    always_comb begin
        dmem_we = 8'b0;
        if (mem_write_mem) begin
            case (funct3_mem[1:0])
                2'b00: dmem_we = 8'b00000001 << byte_offset;  // SB
                2'b01: dmem_we = 8'b00000011 << byte_offset;  // SH
                2'b10: dmem_we = 8'b00001111 << byte_offset;  // SW
                2'b11: dmem_we = 8'b11111111;                 // SD
            endcase
        end
    end
    
    // Align write data based on byte offset
    assign dmem_wdata = write_data_mem << (byte_offset * 8);
    
    // Load extension
    riscv_core_load_extend u_load_extend (
        .rdata     (dmem_rdata),
        .funct3    (funct3_mem),
        .byte_offset(byte_offset),
        .rdata_ext (read_data_mem)
    );

    //=========================================================================
    // MEM/WB Pipeline Register
    //=========================================================================
    
    riscv_core_mem_wb_reg u_mem_wb_reg (
        .clk            (clk),
        .rst_n          (rst_n),
        .pc_plus4_mem   (pc_plus4_mem),
        .alu_result_mem (alu_result_mem),
        .read_data_mem  (read_data_mem),
        .rd_addr_mem    (rd_addr_mem),
        .reg_write_mem  (reg_write_mem),
        .result_src_mem (result_src_mem),
        .pc_plus4_wb    (pc_plus4_wb),
        .alu_result_wb  (alu_result_wb),
        .read_data_wb   (read_data_wb),
        .rd_addr_wb     (rd_addr_wb),
        .reg_write_wb   (reg_write_wb),
        .result_src_wb  (result_src_wb)
    );

    //=========================================================================
    // Writeback Stage
    //=========================================================================
    
    always_comb begin
        case (result_src_wb)
            RESULT_MEM: result_wb = read_data_wb;
            RESULT_PC4: result_wb = pc_plus4_wb;
            default:    result_wb = alu_result_wb;
        endcase
    end

    //=========================================================================
    // Hazard Unit
    //=========================================================================
    
    riscv_core_hazard_unit u_hazard_unit (
        .rs1_addr_id   (rs1_addr_id),
        .rs2_addr_id   (rs2_addr_id),
        .rs1_addr_ex   (rs1_addr_ex),
        .rs2_addr_ex   (rs2_addr_ex),
        .rd_addr_ex    (rd_addr_ex),
        .rd_addr_mem   (rd_addr_mem),
        .rd_addr_wb    (rd_addr_wb),
        .reg_write_ex  (reg_write_ex),
        .reg_write_mem (reg_write_mem),
        .reg_write_wb  (reg_write_wb),
        .result_src_ex (result_src_ex),
        .pc_src_ex     (pc_src_ex),
        .stall_if      (stall_if),
        .stall_id      (stall_id),
        .flush_id      (flush_id),
        .flush_ex      (flush_ex),
        .forward_a_ex  (forward_a_ex),
        .forward_b_ex  (forward_b_ex)
    );

endmodule

`default_nettype wire
