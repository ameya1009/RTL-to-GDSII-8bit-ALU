// ============================================================================
// File Name   : opcode_decoder.v
// Description : Decodes a 5-bit opcode into control signals for the ALU.
//               This module isolates instruction decoding from the datapath.
// ============================================================================

`timescale 1ns / 1ps

module opcode_decoder (
    input  logic [4:0] opcode_i,
    
    // Control signals for ALU datapath
    output logic       is_add_o,
    output logic       is_sub_o,
    output logic       is_inc_o,
    output logic       is_dec_o,
    output logic       is_and_o,
    output logic       is_or_o,
    output logic       is_xor_o,
    output logic       is_xnor_o,
    output logic       is_not_o,
    output logic       is_shl_o,
    output logic       is_shr_o,
    output logic       is_sar_o,
    output logic       is_rol_o,
    output logic       is_ror_o,
    output logic       is_cmp_o,
    output logic       is_pass_a_o,
    output logic       is_pass_b_o,
    
    // General control categories
    output logic       is_arithmetic_o,
    output logic       is_logical_o,
    output logic       is_shift_rot_o
);

    // ------------------------------------------------------------------------
    // Opcode Definitions
    // ------------------------------------------------------------------------
    localparam OP_PASS_A = 5'b00000;
    localparam OP_PASS_B = 5'b00001;
    localparam OP_ADD    = 5'b00010;
    localparam OP_SUB    = 5'b00011;
    localparam OP_INC    = 5'b00100;
    localparam OP_DEC    = 5'b00101;
    localparam OP_AND    = 5'b00110;
    localparam OP_OR     = 5'b00111;
    localparam OP_XOR    = 5'b01000;
    localparam OP_XNOR   = 5'b01001;
    localparam OP_NOT    = 5'b01010;
    localparam OP_SHL    = 5'b01011;
    localparam OP_SHR    = 5'b01100;
    localparam OP_SAR    = 5'b01101;
    localparam OP_ROL    = 5'b01110;
    localparam OP_ROR    = 5'b01111;
    localparam OP_CMP    = 5'b10000;

    // ------------------------------------------------------------------------
    // Decode Logic
    // ------------------------------------------------------------------------
    always_comb begin
        is_pass_a_o = (opcode_i == OP_PASS_A);
        is_pass_b_o = (opcode_i == OP_PASS_B);
        is_add_o    = (opcode_i == OP_ADD);
        is_sub_o    = (opcode_i == OP_SUB);
        is_inc_o    = (opcode_i == OP_INC);
        is_dec_o    = (opcode_i == OP_DEC);
        is_and_o    = (opcode_i == OP_AND);
        is_or_o     = (opcode_i == OP_OR);
        is_xor_o    = (opcode_i == OP_XOR);
        is_xnor_o   = (opcode_i == OP_XNOR);
        is_not_o    = (opcode_i == OP_NOT);
        is_shl_o    = (opcode_i == OP_SHL);
        is_shr_o    = (opcode_i == OP_SHR);
        is_sar_o    = (opcode_i == OP_SAR);
        is_rol_o    = (opcode_i == OP_ROL);
        is_ror_o    = (opcode_i == OP_ROR);
        is_cmp_o    = (opcode_i == OP_CMP);

        // Groupings for flag generation and datapath muxing
        is_arithmetic_o = is_add_o | is_sub_o | is_inc_o | is_dec_o | is_cmp_o;
        is_logical_o    = is_and_o | is_or_o | is_xor_o | is_xnor_o | is_not_o | is_pass_a_o | is_pass_b_o;
        is_shift_rot_o  = is_shl_o | is_shr_o | is_sar_o | is_rol_o | is_ror_o;
    end

endmodule
