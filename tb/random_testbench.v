// ============================================================================
// File Name   : random_testbench.v
// Description : Randomized stimulus testbench for the 8-bit Synchronous ALU.
//               Drives pseudo-random inputs for broad coverage.
// ============================================================================

`timescale 1ns / 1ps

module random_testbench;

    parameter WIDTH = 8;
    parameter NUM_TESTS = 1000;
    
    logic clk;
    logic resetn;
    
    logic [WIDTH-1:0] a_i;
    logic [WIDTH-1:0] b_i;
    logic [4:0]       opcode_i;
    logic             valid_i;
    
    logic [WIDTH-1:0] result_o;
    logic             carry_o;
    logic             borrow_o;
    logic             overflow_o;
    logic             zero_o;
    logic             negative_o;
    logic             parity_o;
    logic             valid_o;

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

    // Clock generation
    always #5 clk = ~clk;

    int test_count;

    initial begin
        clk = 0;
        resetn = 0;
        valid_i = 0;
        a_i = 0;
        b_i = 0;
        opcode_i = 0;
        test_count = 0;

        #20 resetn = 1;

        // Run randomized tests
        while (test_count < NUM_TESTS) begin
            @(posedge clk);
            
            // 80% chance of valid injection
            if ($urandom_range(0, 99) < 80) begin
                valid_i = 1;
                a_i = $urandom();
                b_i = $urandom();
                // Random opcode between 0 and 16
                opcode_i = $urandom_range(0, 16);
                test_count++;
            end else begin
                valid_i = 0;
            end
        end

        // Wait for pipeline to flush
        repeat (5) @(posedge clk);
        
        $display("Finished %0d randomized cycles.", NUM_TESTS);
        $finish;
    end

    // Monitor output
    always_ff @(posedge clk) begin
        if (resetn && valid_o) begin
            // In a real env, we'd log this or send to a scoreboard.
            // For now, just a quiet monitor.
            //$display("Time: %0t | A: %h | B: %h | OP: %d | RES: %h", $time, a_i, b_i, opcode_i, result_o);
        end
    end

endmodule
