`timescale 1ns / 1ps
`default_nettype none

module and_gate_tb;
    reg sw0;
    reg sw1;
    wire led0;
    integer errors;

    and_gate dut (.sw0(sw0), .sw1(sw1), .led0(led0));

    task check;
        input a;
        input b;
        input expected;
        begin
            sw0 = a;
            sw1 = b;
            #10;
            // Case inequality also rejects unexpected X or Z outputs.
            if (led0 !== expected) begin
                $display("FAIL: sw0=%b sw1=%b led0=%b expected=%b", a, b, led0, expected);
                errors = errors + 1;
            end else begin
                $display("PASS: sw0=%b sw1=%b led0=%b expected=%b", a, b, led0, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("and_gate_tb.vcd");
        $dumpvars(0, and_gate_tb);
        errors = 0;
        check(1'b0, 1'b0, 1'b0);
        check(1'b0, 1'b1, 1'b0);
        check(1'b1, 1'b0, 1'b0);
        check(1'b1, 1'b1, 1'b1);
        if (errors != 0)
            $fatal(1, "FAIL: %0d of 4 tests failed", errors);
        $display("PASS: all 4 tests passed");
        $finish;
    end
endmodule

`default_nettype wire
