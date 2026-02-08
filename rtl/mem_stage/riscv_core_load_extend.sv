//-----------------------------------------------------------------------------
// Module: riscv_core_load_extend
// Description: Load Data Extension Unit (sign/zero extend based on load type)
//-----------------------------------------------------------------------------
`default_nettype none

module riscv_core_load_extend (
    input  wire [63:0]  rdata,        // Raw data from memory
    input  wire [2:0]   funct3,       // Load type
    input  wire [2:0]   byte_offset,  // Byte offset within doubleword
    output logic [63:0] rdata_ext     // Extended data
);

    // Load funct3 codes
    localparam logic [2:0] FUNCT3_BYTE  = 3'b000;  // LB
    localparam logic [2:0] FUNCT3_HALF  = 3'b001;  // LH
    localparam logic [2:0] FUNCT3_WORD  = 3'b010;  // LW
    localparam logic [2:0] FUNCT3_DWORD = 3'b011;  // LD
    localparam logic [2:0] FUNCT3_BYTEU = 3'b100;  // LBU
    localparam logic [2:0] FUNCT3_HALFU = 3'b101;  // LHU
    localparam logic [2:0] FUNCT3_WORDU = 3'b110;  // LWU

    // Align data based on byte offset
    logic [63:0] rdata_aligned;
    assign rdata_aligned = rdata >> (byte_offset * 8);

    always_comb begin
        case (funct3)
            // Signed loads
            FUNCT3_BYTE:  rdata_ext = {{56{rdata_aligned[7]}},  rdata_aligned[7:0]};   // LB
            FUNCT3_HALF:  rdata_ext = {{48{rdata_aligned[15]}}, rdata_aligned[15:0]};  // LH
            FUNCT3_WORD:  rdata_ext = {{32{rdata_aligned[31]}}, rdata_aligned[31:0]};  // LW
            FUNCT3_DWORD: rdata_ext = rdata_aligned;                                    // LD
            
            // Unsigned loads
            FUNCT3_BYTEU: rdata_ext = {56'b0, rdata_aligned[7:0]};   // LBU
            FUNCT3_HALFU: rdata_ext = {48'b0, rdata_aligned[15:0]};  // LHU
            FUNCT3_WORDU: rdata_ext = {32'b0, rdata_aligned[31:0]};  // LWU
            
            default: rdata_ext = rdata_aligned;
        endcase
    end

endmodule

`default_nettype wire
