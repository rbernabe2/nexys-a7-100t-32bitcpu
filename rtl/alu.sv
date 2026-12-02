// 8-bit combinational arithmetic and logic unit.
//
// Opcode map:
//   3'b000 ADD     result = a + b
//   3'b001 SUB     result = a - b; carry = 1 means no borrow
//   3'b010 AND     result = a & b
//   3'b011 OR      result = a | b
//   3'b100 XOR     result = a ^ b
//   3'b101 PASS_A  result = a
//   3'b110 PASS_B  result = b
//   3'b111 RESERVED; result = 0
//
// Carry and overflow are meaningful for ADD/SUB. They are zero for
// logical, pass-through, and reserved operations. Zero is asserted when
// the selected result is 8'h00.
module alu (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [2:0] opcode,
    output logic [7:0] result,
    output logic       zero,
    output logic       carry,
    output logic       overflow
);
    localparam logic [2:0] OP_ADD    = 3'b000;
    localparam logic [2:0] OP_SUB    = 3'b001;
    localparam logic [2:0] OP_AND    = 3'b010;
    localparam logic [2:0] OP_OR     = 3'b011;
    localparam logic [2:0] OP_XOR    = 3'b100;
    localparam logic [2:0] OP_PASS_A = 3'b101;
    localparam logic [2:0] OP_PASS_B = 3'b110;

    logic [8:0] extended;

    // always @* is used here for broad simulator compatibility; it is
    // synthesizable SystemVerilog and describes purely combinational logic.
    always @* begin
        result   = 8'h00;
        carry    = 1'b0;
        overflow = 1'b0;
        extended = 9'h000;

        case (opcode)
            OP_ADD: begin
                extended = {1'b0, a} + {1'b0, b};
                result = extended[7:0];
                carry = extended[8];
                overflow = (~(a[7] ^ b[7])) & (result[7] ^ a[7]);
            end
            OP_SUB: begin
                // Two's-complement subtraction: a + (~b) + 1.
                extended = {1'b0, a} + {1'b0, ~b} + 9'd1;
                result = extended[7:0];
                carry = extended[8];
                overflow = (a[7] ^ b[7]) & (result[7] ^ a[7]);
            end
            OP_AND:    result = a & b;
            OP_OR:     result = a | b;
            OP_XOR:    result = a ^ b;
            OP_PASS_A: result = a;
            OP_PASS_B: result = b;
            default:   result = 8'h00;
        endcase

        zero = (result == 8'h00);
    end
endmodule
