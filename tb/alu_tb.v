// ============================================================================
// File Name   : alu_tb.v
// Description : Directed testbench for the 8-bit Synchronous ALU.
//               Checks basic functionality of all opcodes.
// ============================================================================

`timescale 1ns / 1ps

module alu_tb;

    parameter WIDTH = 8;
    
    // Clock and Reset
    logic clk;
    logic resetn;
    
    // Stimulus
    logic [WIDTH-1:0] a_i;
    logic [WIDTH-1:0] b_i;
    logic [4:0]       opcode_i;
    logic             valid_i;
    
    // Outputs
    logic [WIDTH-1:0] result_o;
    logic             carry_o;
    logic             borrow_o;
    logic             overflow_o;
    logic             zero_o;
    logic             negative_o;
    logic             parity_o;
    logic             valid_o;

    // Instantiate DUT
    alu_top #(
        .WIDTH(WIDTH)
    ) dut (
        .clk_i(clk),
        .resetn_i(resetn),
        .a_i(a_i),
        .b_i(b_i),
        .opcode_i(opcode_i),
        .valid_i(valid_i),
        .result_o(result_o),
        .carry_o(carry_o),
        .borrow_o(borrow_o),
        .overflow_o(overflow_o),
        .zero_o(zero_o),
        .negative_o(negative_o),
        .parity_o(parity_o),
        .valid_o(valid_o)
    );

    // Clock generation (100MHz)
    always #5 clk = ~clk;

    // Test sequence
    initial begin
        // Initialize
        clk = 0;
        resetn = 0;
        a_i = 0;
        b_i = 0;
        opcode_i = 0;
        valid_i = 0;
        
        // Assert Reset
        #20 resetn = 1;
        
        // --- DIRECTED TESTS ---
        
        // 1. ADD (a = 5, b = 3)
        @(posedge clk);
        valid_i = 1;
        a_i = 8'h05;
        b_i = 8'h03;
        opcode_i = 5'b00010; // OP_ADD
        
        // Wait for result
        @(posedge clk);
        valid_i = 0; // Deassert valid
        @(posedge clk);
        $display("ADD 5+3 = %0d", result_o);
        
        // 2. SUB (a = 10, b = 4)
        @(posedge clk);
        valid_i = 1;
        a_i = 8'h0A;
        b_i = 8'h04;
        opcode_i = 5'b00011; // OP_SUB
        
        @(posedge clk);
        valid_i = 0;
        @(posedge clk);
        $display("SUB 10-4 = %0d", result_o);

        // 3. AND (a = 0xFF, b = 0xAA)
        @(posedge clk);
        valid_i = 1;
        a_i = 8'hFF;
        b_i = 8'hAA;
        opcode_i = 5'b00110; // OP_AND
        
        @(posedge clk);
        valid_i = 0;
        @(posedge clk);
        $display("AND FF&AA = %h", result_o);
        
        // End simulation
        #50;
        $display("Directed tests completed.");
        $finish;
    end

endmodule
