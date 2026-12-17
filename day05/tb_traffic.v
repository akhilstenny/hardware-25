`timescale 1ns/1ps
module tb_traffic;
localparam RED_CYCLES=4;
localparam GREEN_CYCLES=5;
localparam YELLOW_CYCLES=2;

reg clk;
reg reset;
wire red,yellow,green;

traffic #(.RED_CYCLES(RED_CYCLES),.GREEN_CYCLES(GREEN_CYCLES),.YELLOW_CYCLES(YELLOW_CYCLES)) dut(.clk(clk),.reset(reset),.red(red),.yellow(yellow),.green(green));

integer checks;
integer passed;
integer failed;
integer onehot_errors;

initial clk=1'b0;
always #5 clk=~clk;

always @(negedge clk) begin
        if (!reset) begin
            if ((red + yellow + green) !== 2'd1) begin
                $display("FAIL @ %0t [one-hot]: ryg=%b (sum=%0d)",
                         $time, {red, yellow, green}, 2'd0 + red + yellow + green);
                onehot_errors = onehot_errors + 1;
            end
        end
    end

    task check_light;
        input [2:0]   expected;
        input integer n;
        begin
            repeat (n) begin
                @(negedge clk);
                checks = checks + 1;
                if ({red, yellow, green} !== expected) begin
                    $display("FAIL @ %0t [duration]: expected ryg=%b, got %b",
                             $time, expected, {red, yellow, green});
                    failed = failed + 1;
                end else begin
                    passed = passed + 1;
                end
            end
        end
    endtask

    initial begin
        checks        = 0;
        passed        = 0;
        failed        = 0;
        onehot_errors = 0;

        $dumpfile("traffic.vcd");
        $dumpvars(0, tb_traffic);

        reset = 1'b1;
        repeat (2) @(posedge clk);
        #1;
        reset = 1'b0;

        check_light(3'b100, RED_CYCLES);
        check_light(3'b001, GREEN_CYCLES);
        check_light(3'b010, YELLOW_CYCLES);

        check_light(3'b100, RED_CYCLES);
        check_light(3'b001, GREEN_CYCLES);
        check_light(3'b010, YELLOW_CYCLES);

        $display("SUMMARY: %0d passed, %0d failed (out of %0d cycle checks), %0d one-hot error(s)",
                 passed, failed, checks, onehot_errors);

        if (failed == 0 && onehot_errors == 0)
            $display("PASS: traffic light verified.");
        else
            $display("FAIL: errors detected.");

        $finish;
    end
endmodule