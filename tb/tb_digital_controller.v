`timescale 1ns/1ps
// Self-checking testbench. Reads a CSV:
// case_id,reset,enable,input_a,input_b,expected_output
// Rows with missing or non 0/1 values are REJECTED, never replaced.
module tb_digital_controller;
    reg reset, enable, input_a, input_b;
    wire output_y;
    digital_controller dut (.reset(reset), .enable(enable),
        .input_a(input_a), .input_b(input_b), .output_y(output_y));

    reg [8*256-1:0] file, line, id;
    reg [4:0] v;              // {reset,enable,a,b,expected}
    reg [7:0] c;
    integer fd, code, i, field, len, bad;
    integer rows, pass, fail, rejected;

    initial begin
        if (!$value$plusargs("CSV=%s", file)) file = "data/practice-data.csv";
        if ($test$plusargs("VCD")) begin
            $dumpfile("results/waveform.vcd");
            $dumpvars(0, tb_digital_controller);
        end
        rows = 0; pass = 0; fail = 0; rejected = 0;
        fd = $fopen(file, "r");
        if (fd == 0) begin $display("ERROR: cannot open %0s", file); $finish; end
        code = $fgets(line, fd);                  // skip header
        while ($fgets(line, fd) > 0) begin
            id = 0; field = 0; len = 0; bad = 0; v = 0;
            for (i = 255; i >= 0; i = i - 1) begin
                c = line[i*8 +: 8];
                if (c == 0 || c == 8'h0d || c == 8'h0a) begin end
                else if (c == ",") begin
                    if (field > 0 && len != 1) bad = 1;
                    field = field + 1; len = 0;
                end else begin
                    len = len + 1;
                    if (field == 0) id = {id, c};
                    else if ((c == "0" || c == "1") && field <= 5) v[5-field] = (c == "1");
                    else bad = 1;
                end
            end
            if (field != 5 || len != 1) bad = 1;
            rows = rows + 1;
            if (bad) begin
                rejected = rejected + 1;
                $display("%0s REJECTED (missing or invalid field)", id);
            end else begin
                {reset, enable, input_a, input_b} = v[4:1];
                #10;
                if (output_y === v[0]) pass = pass + 1; else fail = fail + 1;
                $display("%0s reset=%b enable=%b a=%b b=%b expected=%b observed=%b %0s",
                    id, reset, enable, input_a, input_b, v[0], output_y,
                    (output_y === v[0]) ? "PASS" : "FAIL");
            end
        end
        $fclose(fd);
        $display("SUMMARY rows=%0d pass=%0d fail=%0d rejected=%0d", rows, pass, fail, rejected);
        if (rows == 0) $display("NO DATA: nothing was tested");
        $finish;
    end
endmodule
