`timescale 1ns / 1ps
`default_nettype none

module and_gate (
    input  wire sw0,
    input  wire sw1,
    output wire led0
);
    assign led0 = sw0 & sw1;
endmodule

`default_nettype wire
