`timescale 1ns/1ps
// Combinational enable-gated AND controller with active-high reset.
// output_y = 1 only when reset=0 and enable=input_a=input_b=1.
module digital_controller (
    input  wire reset,     // active high, forces output low
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output wire output_y
);
    assign output_y = ~reset & enable & input_a & input_b;
endmodule
