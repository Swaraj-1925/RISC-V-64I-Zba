//-----------------------------------------------------------------------------
// Module: riscv_core_hazard_unit
// Description: Hazard Detection, Forwarding, and Pipeline Control
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_hazard_unit (
    // Register addresses from ID stage
    input  wire [4:0]   rs1_addr_id,
    input  wire [4:0]   rs2_addr_id,
    
    // Register addresses from EX stage
    input  wire [4:0]   rs1_addr_ex,
    input  wire [4:0]   rs2_addr_ex,
    input  wire [4:0]   rd_addr_ex,
    
    // Register addresses from MEM and WB stages
    input  wire [4:0]   rd_addr_mem,
    input  wire [4:0]   rd_addr_wb,
    
    // Write enables
    input  wire         reg_write_ex,
    input  wire         reg_write_mem,
    input  wire         reg_write_wb,
    
    // Load detection
    input  wire [1:0]   result_src_ex,  // 01 = load instruction
    
    // Control hazard
    input  wire         pc_src_ex,      // Branch/jump taken
    
    // Stall signals
    output logic        stall_if,
    output logic        stall_id,
    
    // Flush signals
    output logic        flush_id,
    output logic        flush_ex,
    
    // Forwarding signals
    output logic [1:0]  forward_a_ex,
    output logic [1:0]  forward_b_ex
);

    // Forwarding codes
    localparam logic [1:0] FWD_NONE = 2'b00;
    localparam logic [1:0] FWD_WB   = 2'b01;
    localparam logic [1:0] FWD_MEM  = 2'b10;

    // Load-use hazard detection
    logic load_stall;
    
    always_comb begin
        // Detect load-use hazard: load in EX, and next instruction uses result
        load_stall = (result_src_ex == 2'b01) && 
                     ((rs1_addr_id == rd_addr_ex) || (rs2_addr_id == rd_addr_ex)) &&
                     (rd_addr_ex != 5'h0);
    end

    //=========================================================================
    // Stall Control
    //=========================================================================
    assign stall_if = load_stall;
    assign stall_id = load_stall;

    //=========================================================================
    // Flush Control (for control hazards)
    //=========================================================================
    assign flush_id = pc_src_ex;  // Flush IF/ID on branch/jump taken
    assign flush_ex = load_stall | pc_src_ex;  // Flush ID/EX on stall or branch

    //=========================================================================
    // Forwarding Logic
    //=========================================================================
    
    // Forward A (for rs1 in EX stage)
    always_comb begin
        if ((rs1_addr_ex != 5'h0) && (rs1_addr_ex == rd_addr_mem) && reg_write_mem)
            forward_a_ex = FWD_MEM;  // Forward from MEM stage
        else if ((rs1_addr_ex != 5'h0) && (rs1_addr_ex == rd_addr_wb) && reg_write_wb)
            forward_a_ex = FWD_WB;   // Forward from WB stage
        else
            forward_a_ex = FWD_NONE; // No forwarding
    end
    
    // Forward B (for rs2 in EX stage)
    always_comb begin
        if ((rs2_addr_ex != 5'h0) && (rs2_addr_ex == rd_addr_mem) && reg_write_mem)
            forward_b_ex = FWD_MEM;  // Forward from MEM stage
        else if ((rs2_addr_ex != 5'h0) && (rs2_addr_ex == rd_addr_wb) && reg_write_wb)
            forward_b_ex = FWD_WB;   // Forward from WB stage
        else
            forward_b_ex = FWD_NONE; // No forwarding
    end

endmodule

`default_nettype wire
