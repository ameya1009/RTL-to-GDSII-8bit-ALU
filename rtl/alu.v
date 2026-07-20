// ============================================================================
// File Name   : alu.v
// Description : The core combinational ALU datapath. 
//               Instantiates opcode decoder and flag generator.
// ============================================================================

`timescale 1ns / 1ps

module alu #(
    parameter WIDTH = 8
) (
    input  logic [WIDTH-1:0] a_i,
    input  logic [WIDTH-1:0] b_i,
    input  logic [4:0]       opcode_i,
    
    output logic [WIDTH-1:0] result_o,
    output logic             carry_o,
    output logic             borrow_o,
    output logic             overflow_o,
    output logic             zero_o,
    output logic             negative_o,
    output logic             parity_o
);

    // ------------------------------------------------------------------------
    // Internal Signals
    // ------------------------------------------------------------------------
    logic is_add, is_sub, is_inc, is_dec, is_and, is_or, is_xor, is_xnor, is_not;
    logic is_shl, is_shr, is_sar, is_rol, is_ror, is_cmp, is_pass_a, is_pass_b;
    logic is_arithmetic, is_logical, is_shift_rot;
    
    logic [WIDTH-1:0] arith_res;
    logic [WIDTH-1:0] logic_res;
    logic [WIDTH-1:0] shift_res;
    logic [WIDTH-1:0] muxed_res;
    logic [WIDTH:0]   ext_res;
    logic             shift_carry;
    
    // ------------------------------------------------------------------------
    // Opcode Decoder Instance
    // ------------------------------------------------------------------------
    opcode_decoder decoder_inst (
        .opcode_i(opcode_i),
        .is_add_o(is_add),
        .is_sub_o(is_sub),
        .is_inc_o(is_inc),
        .is_dec_o(is_dec),
        .is_and_o(is_and),
        .is_or_o(is_or),
        .is_xor_o(is_xor),
        .is_xnor_o(is_xnor),
        .is_not_o(is_not),
        .is_shl_o(is_shl),
        .is_shr_o(is_shr),
        .is_sar_o(is_sar),
        .is_rol_o(is_rol),
        .is_ror_o(is_ror),
        .is_cmp_o(is_cmp),
        .is_pass_a_o(is_pass_a),
        .is_pass_b_o(is_pass_b),
        .is_arithmetic_o(is_arithmetic),
        .is_logical_o(is_logical),
        .is_shift_rot_o(is_shift_rot)
    );

    // ------------------------------------------------------------------------
    // Arithmetic Datapath
    // ------------------------------------------------------------------------
    always_comb begin
        arith_res = {WIDTH{1'b0}};
        ext_res   = {(WIDTH+1){1'b0}};
        
        if (is_add) begin
            ext_res   = a_i + b_i;
            arith_res = ext_res[WIDTH-1:0];
        end else if (is_sub || is_cmp) begin
            ext_res   = a_i - b_i;
            arith_res = ext_res[WIDTH-1:0];
        end else if (is_inc) begin
            ext_res   = a_i + 1'b1;
            arith_res = ext_res[WIDTH-1:0];
        end else if (is_dec) begin
            ext_res   = a_i - 1'b1;
            arith_res = ext_res[WIDTH-1:0];
        end
    end

    // ------------------------------------------------------------------------
    // Logical Datapath
    // ------------------------------------------------------------------------
    always_comb begin
        logic_res = {WIDTH{1'b0}};
        if (is_and)         logic_res = a_i & b_i;
        else if (is_or)     logic_res = a_i | b_i;
        else if (is_xor)    logic_res = a_i ^ b_i;
        else if (is_xnor)   logic_res = ~(a_i ^ b_i);
        else if (is_not)    logic_res = ~a_i;
        else if (is_pass_a) logic_res = a_i;
        else if (is_pass_b) logic_res = b_i;
    end

    // ------------------------------------------------------------------------
    // Shift and Rotate Datapath
    // ------------------------------------------------------------------------
    always_comb begin
        shift_res   = {WIDTH{1'b0}};
        shift_carry = 1'b0;
        
        if (is_shl) begin
            shift_res   = a_i << 1;
            shift_carry = a_i[WIDTH-1];
        end else if (is_shr) begin
            shift_res   = a_i >> 1;
            shift_carry = a_i[0];
        end else if (is_sar) begin
            shift_res   = $signed(a_i) >>> 1;
            shift_carry = a_i[0];
        end else if (is_rol) begin
            shift_res   = {a_i[WIDTH-2:0], a_i[WIDTH-1]};
            shift_carry = a_i[WIDTH-1];
        end else if (is_ror) begin
            shift_res   = {a_i[0], a_i[WIDTH-1:1]};
            shift_carry = a_i[0];
        end
    end

    // ------------------------------------------------------------------------
    // Output Multiplexer
    // ------------------------------------------------------------------------
    always_comb begin
        if (is_arithmetic && !is_cmp) begin
            muxed_res = arith_res;
        end else if (is_logical) begin
            muxed_res = logic_res;
        end else if (is_shift_rot) begin
            muxed_res = shift_res;
        end else begin
            // For Compare, output is usually 0, only flags matter
            muxed_res = {WIDTH{1'b0}};
        end
    end

    assign result_o = muxed_res;

    // ------------------------------------------------------------------------
    // Flag Generator Instance
    // ------------------------------------------------------------------------
    flag_generator #(
        .WIDTH(WIDTH)
    ) flag_gen_inst (
        .a_i(a_i),
        .b_i(b_i),
        .result_i(muxed_res),
        .ext_result_i(ext_res),
        
        .is_add_i(is_add),
        .is_sub_i(is_sub),
        .is_inc_i(is_inc),
        .is_dec_i(is_dec),
        .is_cmp_i(is_cmp),
        .is_arithmetic_i(is_arithmetic),
        .is_logical_i(is_logical),
        
        .shift_carry_i(shift_carry),
        .is_shift_rot_i(is_shift_rot),

        .carry_o(carry_o),
        .borrow_o(borrow_o),
        .overflow_o(overflow_o),
        .zero_o(zero_o),
        .negative_o(negative_o),
        .parity_o(parity_o)
    );

endmodule
