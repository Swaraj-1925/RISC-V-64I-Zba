//-----------------------------------------------------------------------------
// Testbench: tb_processor
// Description: Comprehensive testbench for RV64I-Zba processor
//-----------------------------------------------------------------------------
`timescale 1ns/1ps

module tb_processor;

    //=========================================================================
    // Parameters
    //=========================================================================
    parameter CLK_PERIOD = 10;  // 100 MHz clock
    parameter IMEM_SIZE = 1024; // 4KB instruction memory
    parameter DMEM_SIZE = 4096; // Byte-addressable data memory
    parameter MAX_CYCLES = 5000; // Maximum simulation cycles

    //=========================================================================
    // Signals
    //=========================================================================
    logic clk;
    logic rst_n;

    // Instruction memory interface
    logic [63:0] imem_addr;
    logic [31:0] imem_rdata;

    // Data memory interface
    logic [63:0] dmem_addr;
    logic [63:0] dmem_wdata;
    logic [7:0]  dmem_we;
    logic        dmem_req;
    logic [63:0] dmem_rdata;

    // Memory arrays
    logic [31:0] imem [0:IMEM_SIZE-1];
    logic [7:0]  dmem [0:DMEM_SIZE-1];

    // Test control
    int cycle_count;
    logic [63:0] prev_pc;
    int loop_count;
    logic test_done;

    //=========================================================================
    // DUT Instantiation
    //=========================================================================
    riscv_core_top dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .imem_addr  (imem_addr),
        .imem_rdata (imem_rdata),
        .dmem_addr  (dmem_addr),
        .dmem_wdata (dmem_wdata),
        .dmem_we    (dmem_we),
        .dmem_req   (dmem_req),
        .dmem_rdata (dmem_rdata)
    );

    //=========================================================================
    // Clock Generation
    //=========================================================================
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    //=========================================================================
    // Instruction Memory Read
    //=========================================================================
    always_comb begin
        if (imem_addr[63:12] == 52'h0) begin
            imem_rdata = imem[imem_addr[11:2]];
        end else begin
            imem_rdata = 32'h00000013;  // NOP for out-of-range
        end
    end

    //=========================================================================
    // Data Memory Read/Write
    //=========================================================================
    // Read (combinational)
    always_comb begin
        if (dmem_addr[63:12] == 52'h1) begin  // DMEM region
            logic [11:0] offset;
            offset = dmem_addr[11:0];
            dmem_rdata = {dmem[offset+7], dmem[offset+6],
                         dmem[offset+5], dmem[offset+4],
                         dmem[offset+3], dmem[offset+2],
                         dmem[offset+1], dmem[offset+0]};
        end else begin
            dmem_rdata = 64'h0;
        end
    end

    // Write (synchronous)
    always_ff @(posedge clk) begin
        if (dmem_req && (dmem_addr[63:12] == 52'h1)) begin
            logic [11:0] offset;
            offset = dmem_addr[11:0];

            for (int i = 0; i < 8; i++) begin
                if (dmem_we[i]) begin
                    dmem[offset + i] <= dmem_wdata[i*8 +: 8];
                end
            end

            // Debug: Print store operations
            if (|dmem_we) begin
                $display("[%0t] STORE: addr=0x%h data=0x%h we=0x%h",
                        $time, dmem_addr, dmem_wdata, dmem_we);
            end
        end
    end

    //=========================================================================
    // Test Sequence
    //=========================================================================
    initial begin
        // Initialize
        test_done = 0;
        cycle_count = 0;
        loop_count = 0;
        prev_pc = 64'hFFFFFFFF;

        // Clear memories
        for (int i = 0; i < IMEM_SIZE; i++) imem[i] = 32'h00000013;  // NOP
        for (int i = 0; i < DMEM_SIZE; i++) dmem[i] = 8'h00;

        // Load test program
        $display("===========================================");
        $display("RV64I-Zba Processor Testbench");
        $display("===========================================");

        // Load test program from compiled C code (test.c)
        // Use build_test.sh to regenerate hex files
        $readmemh("test/imem.hex", imem);
        $readmemh("test/dmem.hex", dmem);
        $display("Loaded test program from test.c (imem.hex + dmem.hex)");

        // Reset sequence
        rst_n = 0;
        repeat(5) @(posedge clk);
        rst_n = 1;
        $display("[%0t] Reset released", $time);

        // Run simulation
        while (!test_done && cycle_count < MAX_CYCLES) begin
            @(posedge clk);
            cycle_count++;
        end

        // Final report
        generate_report();

        $display("===========================================");
        $display("Simulation Complete - %0d cycles", cycle_count);
        $display("===========================================");

        #100;
        $finish;
    end

    //=========================================================================
    // PC Monitor and Loop Detection
    //=========================================================================
    always_ff @(posedge clk) begin
        if (rst_n) begin
            // Monitor PC for infinite loop detection
            if (dut.pc_if == prev_pc) begin
                loop_count <= loop_count + 1;
                if (loop_count >= 5) begin
                    $display("[%0t] Detected program termination (infinite loop at PC=0x%h)",
                            $time, dut.pc_if);
                    test_done <= 1;
                end
            end else begin
                loop_count <= 0;
            end
            prev_pc <= dut.pc_if;
        end
    end



    //=========================================================================
    // Generate Test Report
    //=========================================================================
    task generate_report();
        logic test_passed;
        logic [63:0] completion_marker;
        
        $display("");
        $display("===========================================");
        $display("Test Results");
        $display("===========================================");

        $display("\n--- Register File Contents ---");
        for (int i = 0; i < 32; i++) begin
            if (dut.u_reg_file.regs[i] != 0 || i == 0) begin
                $display("  x%02d = 0x%016h (%0d)",
                        i, dut.u_reg_file.regs[i],
                        $signed(dut.u_reg_file.regs[i]));
            end
        end

        // Check for test.c completion marker (0xDEADBEEF stored to result)
        // The marker is stored at DMEM address 0x1040 (the 'result' variable)
        $display("\n--- test.c Program Verification ---");
        
        // Check memory for 0xDEADBEEF completion marker
        // result variable is at offset 0x40 in DMEM (address 0x1040)
        completion_marker = {dmem[8'h47], dmem[8'h46], dmem[8'h45], dmem[8'h44],
                            dmem[8'h43], dmem[8'h42], dmem[8'h41], dmem[8'h40]};
        
        if (completion_marker == 64'hDEADBEEF || completion_marker == 64'h00000000DEADBEEF) begin
            $display("  [PASS] Completion marker found: 0xDEADBEEF");
            $display("  [INFO] test.c executed successfully to completion!");
            test_passed = 1;
        end else begin
            $display("  [FAIL] Completion marker not found (got 0x%h)", completion_marker);
            $display("  [INFO] test.c may not have completed correctly");
            test_passed = 0;
        end

        $display("\n--- Memory Contents (first 80 bytes) ---");
        for (int i = 0; i < 80; i += 8) begin
            $display("  DMEM[0x%04h] = 0x%02h%02h%02h%02h%02h%02h%02h%02h",
                    i, dmem[i+7], dmem[i+6], dmem[i+5], dmem[i+4],
                    dmem[i+3], dmem[i+2], dmem[i+1], dmem[i+0]);
        end
        
        if (test_passed)
            $display("\n*** TEST PASSED ***");
        else
            $display("\n*** TEST FAILED ***");
    endtask

    //=========================================================================
    // Waveform Dump
    //=========================================================================
    initial begin
        $dumpfile("tb_processor.vcd");
        $dumpvars(0, tb_processor);
    end

endmodule
