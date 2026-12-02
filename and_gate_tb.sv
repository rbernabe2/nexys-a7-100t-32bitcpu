`timescale 1ns/1ps

module and_gate_tb;
    logic a;
    logic b;
    logic y;
    int failures = 0;

    and_gate dut (
        .a(a),
        .b(b),
        .y(y)
    );

    task automatic check(input logic test_a, input logic test_b, input logic expected);
        begin
            a = test_a;
            b = test_b;
            #1;
            if (y === expected) begin
                $display("PASS: a=%0b, b=%0b, y=%0b", a, b, y);
            end else begin
                $display("FAIL: a=%0b, b=%0b, expected y=%0b, got y=%0b", a, b, expected, y);
                failures++;
            end
        end
    endtask

    initial begin
        $dumpfile("and_gate.vcd");
        $dumpvars(0, and_gate_tb);

        check(1'b0, 1'b0, 1'b0);
        check(1'b0, 1'b1, 1'b0);
        check(1'b1, 1'b0, 1'b0);
        check(1'b1, 1'b1, 1'b1);

        if (failures == 0) begin
            $display("SUMMARY: ALL 4 TESTS PASSED");
        end else begin
            $display("SUMMARY: %0d TEST(S) FAILED", failures);
        end

        $finish;
    end
endmodule
