// ============================================================================
// File Name   : flag_generator.v
// Description : Generates status flags (Carry, Borrow, Overflow, Zero, 
//               Negative, Parity) based on the ALU operation and result.
// ============================================================================

`timescale 1ns / 1ps

module flag_generator #(
    parameter WIDTH = 8
) (
    input  logic [WIDTH-1:0] a_i,
    input  logic [WIDTH-1:0] b_i,
    input  logic [WIDTH-1:0] result_i,
    
    // Extended result for carry/borrow detection
    input  logic [WIDTH:0]   ext_result_i,
    
    // Control signals from opcode decoder
    input  logic             is_add_i,
    input  logic             is_sub_i,
    input  logic             is_inc_i,
    input  logic             is_dec_i,
    input  logic             is_cmp_i,
    input  logic             is_arithmetic_i,
    input  logic             is_logical_i,
    
    // Shift/Rotate specific carries
    input  logic             shift_carry_i,
    input  logic             is_shift_rot_i,

    // Generated Flags
    output logic             carry_o,
    output logic             borrow_o,
    output logic             overflow_o,
    output logic             zero_o,
    output logic             negative_o,
    output logic             parity_o
);

    // ------------------------------------------------------------------------
    // Flag Generation Logic
    // ------------------------------------------------------------------------
    
    // Zero Flag: Set if all bits of the result are 0.
    // Also set during compare if a == b.
    assign zero_o = (result_i == {WIDTH{1'b0}});

    // Negative Flag: MSB of the result indicates negative in 2's complement.
    assign negative_o = result_i[WIDTH-1];

    // Parity Flag: Even parity of the result (1 if even number of 1s)
    assign parity_o = ~^result_i;

    // Carry Flag:
    // - For addition/increment: look at the MSB of the extended result.
    // - For shift/rotate: use the specific bit shifted out.
    // - Logical operations: carry is cleared (0).
    always_comb begin
        if (is_add_i || is_inc_i) begin
            carry_o = ext_result_i[WIDTH];
        end else if (is_shift_rot_i) begin
            carry_o = shift_carry_i;
        end else begin
            carry_o = 1'b0;
        end
    end

    // Borrow Flag:
    // Applicable for subtraction, decrement, compare.
    always_comb begin
        if (is_sub_i || is_dec_i || is_cmp_i) begin
            borrow_o = (a_i < b_i) ? 1'b1 : 1'b0;
        end else begin
            borrow_o = 1'b0;
        end
    end

    // Overflow Flag (V):
    // Overflow occurs in 2's complement arithmetic if the sum of two positive 
    // numbers is negative, or the sum of two negative numbers is positive.
    // For subtraction (a - b), it's like a + (-b).
    always_comb begin
        if (is_add_i || is_inc_i) begin
            // Pos + Pos = Neg OR Neg + Neg = Pos
            overflow_o = (~a_i[WIDTH-1] & ~b_i[WIDTH-1] & result_i[WIDTH-1]) |
                         (a_i[WIDTH-1]  & b_i[WIDTH-1]  & ~result_i[WIDTH-1]);
        end else if (is_sub_i || is_dec_i || is_cmp_i) begin
            // Pos - Neg = Neg OR Neg - Pos = Pos
            overflow_o = (~a_i[WIDTH-1] & b_i[WIDTH-1]  & result_i[WIDTH-1]) |
                         (a_i[WIDTH-1]  & ~b_i[WIDTH-1] & ~result_i[WIDTH-1]);
        end else begin
            overflow_o = 1'b0;
        end
    end

endmodule
