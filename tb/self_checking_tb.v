// ============================================================================
// File Name   : self_checking_tb.v
// Description : Advanced self-checking testbench for 8-bit ALU.
//               Uses automated assertions, reference model, and pass/fail stats.
// ============================================================================

`timescale 1ns / 1ps

module self_checking_tb;

    parameter WIDTH = 8;
    parameter NUM_ITERATIONS = 5000;
    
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

    // Testbench Variables
    int total_tests = 0;
    int passed_tests = 0;
    int failed_tests = 0;

    // Queue for reference model
    typedef struct {
        logic [WIDTH-1:0] a;
        logic [WIDTH-1:0] b;
        logic [4:0]       op;
    } cmd_t;
    
    cmd_t cmd_queue[$];

    // Reference Model Function
    function logic [WIDTH-1:0] get_expected_result(input cmd_t cmd);
        logic [WIDTH-1:0] res;
        case (cmd.op)
            5'b00000: res = cmd.a;                     // PASS_A
            5'b00001: res = cmd.b;                     // PASS_B
            5'b00010: res = cmd.a + cmd.b;             // ADD
            5'b00011: res = cmd.a - cmd.b;             // SUB
            5'b00100: res = cmd.a + 1'b1;              // INC
            5'b00101: res = cmd.a - 1'b1;              // DEC
            5'b00110: res = cmd.a & cmd.b;             // AND
            5'b00111: res = cmd.a | cmd.b;             // OR
            5'b01000: res = cmd.a ^ cmd.b;             // XOR
            5'b01001: res = ~(cmd.a ^ cmd.b);          // XNOR
            5'b01010: res = ~cmd.a;                    // NOT
            5'b01011: res = cmd.a << 1;                // SHL
            5'b01100: res = cmd.a >> 1;                // SHR
            5'b01101: res = $signed(cmd.a) >>> 1;      // SAR
            5'b01110: res = {cmd.a[WIDTH-2:0], cmd.a[WIDTH-1]}; // ROL
            5'b01111: res = {cmd.a[0], cmd.a[WIDTH-1:1]};       // ROR
            5'b10000: res = 8'h00;                     // CMP
            default:  res = 8'h00;
        endcase
        return res;
    endfunction

    // Stimulus Driver
    initial begin
        clk = 0;
        resetn = 0;
        valid_i = 0;
        a_i = 0;
        b_i = 0;
        opcode_i = 0;

        #25 resetn = 1;

        for (int i = 0; i < NUM_ITERATIONS; i++) begin
            @(posedge clk);
            valid_i = 1;
            a_i = $urandom();
            b_i = $urandom();
            opcode_i = $urandom_range(0, 16);
            
            // Push to queue for checker
            cmd_queue.push_back('{a_i, b_i, opcode_i});
            
            // Randomly stall to test valid logic
            if ($urandom_range(0,10) > 8) begin
                @(posedge clk);
                valid_i = 0;
                repeat($urandom_range(1, 3)) @(posedge clk);
            end
        end
        
        @(posedge clk);
        valid_i = 0;

        // Wait for processing to finish
        wait(cmd_queue.size() == 0);
        repeat(5) @(posedge clk);
        
        // Print Summary
        $display("\n========================================");
        $display("   ALU SELF-CHECKING TB SUMMARY");
        $display("========================================");
        $display("Total Tests Executed : %0d", total_tests);
        $display("Tests Passed         : %0d", passed_tests);
        $display("Tests Failed         : %0d", failed_tests);
        if (failed_tests == 0) begin
            $display("STATUS: PASSED \\o/");
        end else begin
            $display("STATUS: FAILED !!");
        end
        $display("========================================\n");
        $finish;
    end

    // Result Checker
    always_ff @(posedge clk) begin
        if (resetn && valid_o) begin
            cmd_t cmd;
            logic [WIDTH-1:0] exp_res;
            
            if (cmd_queue.size() > 0) begin
                cmd = cmd_queue.pop_front();
                exp_res = get_expected_result(cmd);
                
                total_tests++;
                
                if (result_o !== exp_res) begin
                    $error("Mismatch [OP:%d A:%h B:%h] -> Exp: %h, Act: %h", 
                           cmd.op, cmd.a, cmd.b, exp_res, result_o);
                    failed_tests++;
                end else begin
                    passed_tests++;
                end
            end else begin
                $error("Received unexpected valid output!");
            end
        end
    end

endmodule
