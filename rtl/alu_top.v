// ============================================================================
// File Name   : alu_top.v
// Description : Top-level wrapper for the ALU, adding synchronous 
//               input and output registers for clean timing boundaries.
// ============================================================================

`timescale 1ns / 1ps

module alu_top #(
    parameter WIDTH = 8
) (
    input  logic             clk_i,
    input  logic             resetn_i,      // Active low reset
    
    // Registered Inputs
    input  logic [WIDTH-1:0] a_i,
    input  logic [WIDTH-1:0] b_i,
    input  logic [4:0]       opcode_i,
    input  logic             valid_i,       // Valid input data
    
    // Registered Outputs
    output logic [WIDTH-1:0] result_o,
    output logic             carry_o,
    output logic             borrow_o,
    output logic             overflow_o,
    output logic             zero_o,
    output logic             negative_o,
    output logic             parity_o,
    output logic             valid_o        // Valid output data
);

    // ------------------------------------------------------------------------
    // Internal Registers
    // ------------------------------------------------------------------------
    logic [WIDTH-1:0] a_reg;
    logic [WIDTH-1:0] b_reg;
    logic [4:0]       opcode_reg;
    logic             valid_in_reg;
    
    logic [WIDTH-1:0] comb_result;
    logic             comb_carry;
    logic             comb_borrow;
    logic             comb_overflow;
    logic             comb_zero;
    logic             comb_negative;
    logic             comb_parity;

    // ------------------------------------------------------------------------
    // Input Stage (Pipeline Register)
    // ------------------------------------------------------------------------
    always_ff @(posedge clk_i or negedge resetn_i) begin
        if (!resetn_i) begin
            a_reg        <= {WIDTH{1'b0}};
            b_reg        <= {WIDTH{1'b0}};
            opcode_reg   <= 5'b00000;
            valid_in_reg <= 1'b0;
        end else begin
            // Only capture new data when valid_i is high
            if (valid_i) begin
                a_reg      <= a_i;
                b_reg      <= b_i;
                opcode_reg <= opcode_i;
            end
            valid_in_reg <= valid_i;
        end
    end

    // ------------------------------------------------------------------------
    // Combinational Core
    // ------------------------------------------------------------------------
    alu #(
        .WIDTH(WIDTH)
    ) alu_core (
        .a_i(a_reg),
        .b_i(b_reg),
        .opcode_i(opcode_reg),
        .result_o(comb_result),
        .carry_o(comb_carry),
        .borrow_o(comb_borrow),
        .overflow_o(comb_overflow),
        .zero_o(comb_zero),
        .negative_o(comb_negative),
        .parity_o(comb_parity)
    );

    // ------------------------------------------------------------------------
    // Output Stage (Pipeline Register)
    // ------------------------------------------------------------------------
    always_ff @(posedge clk_i or negedge resetn_i) begin
        if (!resetn_i) begin
            result_o   <= {WIDTH{1'b0}};
            carry_o    <= 1'b0;
            borrow_o   <= 1'b0;
            overflow_o <= 1'b0;
            zero_o     <= 1'b0;
            negative_o <= 1'b0;
            parity_o   <= 1'b0;
            valid_o    <= 1'b0;
        end else begin
            // Only update outputs when we had a valid input in the previous cycle
            if (valid_in_reg) begin
                result_o   <= comb_result;
                carry_o    <= comb_carry;
                borrow_o   <= comb_borrow;
                overflow_o <= comb_overflow;
                zero_o     <= comb_zero;
                negative_o <= comb_negative;
                parity_o   <= comb_parity;
            end
            valid_o <= valid_in_reg;
        end
    end

endmodule
