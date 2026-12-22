`timescale 1ns/1ps
// Synthetic hardware-level cases: undriven (z) and unknown (x) inputs.
module tb_unknown_inputs;
    reg reset, enable, input_a, input_b;
    wire output_y;
    digital_controller dut (.reset(reset), .enable(enable),
        .input_a(input_a), .input_b(input_b), .output_y(output_y));
    task check(input [8*24-1:0] name, input [3:0] in, input exp);
        begin
            {reset, enable, input_a, input_b} = in; #10;
            $display("%0s in=%b expected=%b observed=%b %0s", name, in, exp,
                output_y, (output_y === exp) ? "PASS" : "FAIL");
        end
    endtask
    initial begin
        check("undriven_input_a",   4'b01z1, 1'bx);
        check("unknown_enable",     4'b0x11, 1'bx);
        check("reset_masks_unknown",4'b1xxx, 1'b0);
    end
endmodule
