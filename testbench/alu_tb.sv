`timescale 1ns/1ps

module alu_tb;
    localparam logic [2:0] OP_ADD     = 3'b000;
    localparam logic [2:0] OP_SUB     = 3'b001;
    localparam logic [2:0] OP_AND     = 3'b010;
    localparam logic [2:0] OP_OR      = 3'b011;
    localparam logic [2:0] OP_XOR     = 3'b100;
    localparam logic [2:0] OP_PASS_A  = 3'b101;
    localparam logic [2:0] OP_PASS_B  = 3'b110;
    localparam logic [2:0] OP_RESERVED = 3'b111;

    logic [7:0] a, b;
    logic [2:0] opcode;
    logic [7:0] result;
    logic zero, carry, overflow;

    logic [7:0] expected_result;
    logic expected_zero, expected_carry, expected_overflow;
    logic [8:0] expected_extended;
    integer test_count = 0;
    integer failure_count = 0;
    integer ai, bi, oi;

    alu dut (
        .a(a), .b(b), .opcode(opcode),
        .result(result), .zero(zero), .carry(carry), .overflow(overflow)
    );

    task automatic reference_model(
        input logic [7:0] ref_a,
        input logic [7:0] ref_b,
        input logic [2:0] ref_opcode
    );
        begin
            expected_result = 8'h00;
            expected_carry = 1'b0;
            expected_overflow = 1'b0;
            expected_extended = 9'h000;

            case (ref_opcode)
                OP_ADD: begin
                    expected_extended = {1'b0, ref_a} + {1'b0, ref_b};
                    expected_result = expected_extended[7:0];
                    expected_carry = expected_extended[8];
                    expected_overflow = (~(ref_a[7] ^ ref_b[7])) &
                                         (expected_result[7] ^ ref_a[7]);
                end
                OP_SUB: begin
                    expected_extended = {1'b0, ref_a} + {1'b0, ~ref_b} + 9'd1;
                    expected_result = expected_extended[7:0];
                    expected_carry = expected_extended[8];
                    expected_overflow = (ref_a[7] ^ ref_b[7]) &
                                         (expected_result[7] ^ ref_a[7]);
                end
                OP_AND:    expected_result = ref_a & ref_b;
                OP_OR:     expected_result = ref_a | ref_b;
                OP_XOR:    expected_result = ref_a ^ ref_b;
                OP_PASS_A: expected_result = ref_a;
                OP_PASS_B: expected_result = ref_b;
                default:   expected_result = 8'h00;
            endcase
            expected_zero = (expected_result == 8'h00);
        end
    endtask

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, alu_tb);

        // Exhaustively test all 256 x 256 x 8 input/opcode combinations.
        for (oi = 0; oi < 8; oi = oi + 1) begin
            for (ai = 0; ai < 256; ai = ai + 1) begin
                for (bi = 0; bi < 256; bi = bi + 1) begin
                    a = ai;
                    b = bi;
                    opcode = oi;
                    #1;
                    reference_model(a, b, opcode);
                    test_count = test_count + 1;

                    if ((result !== expected_result) ||
                        (zero !== expected_zero) ||
                        (carry !== expected_carry) ||
                        (overflow !== expected_overflow)) begin
                        failure_count = failure_count + 1;
                        if (failure_count <= 10)
                            $display("FAIL: op=%03b a=%02h b=%02h expected=%02h zcov=%b%b%b got=%02h zcov=%b%b%b",
                                     opcode, a, b, expected_result, expected_zero,
                                     expected_carry, expected_overflow, result, zero,
                                     carry, overflow);
                    end
                end
            end
        end

        if (failure_count == 0)
            $display("SUMMARY: PASS - %0d exhaustive tests passed", test_count);
        else
            $display("SUMMARY: FAIL - %0d of %0d tests failed", failure_count, test_count);

        $finish;
    end
endmodule
