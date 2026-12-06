`timescale 1ns / 1ps

// Exhaustive Self-Checking Testbench for 4-to-2 Combinational Priority Encoder
module tb_priority_encoder;

    reg  [3:0] in;
    wire [1:0] out;
    wire       valid;

    integer idx;
    integer errors;
    integer total_checks;

    reg [1:0] exp_out;
    reg       exp_valid;

    // Optional SDF back-annotation for post-layout timing simulation
`ifdef POST_LAYOUT_SDF
    initial begin
        $sdf_annotate(`SDF_FILE, dut);
    end
`endif

    priority_encoder dut (
        .in    (in),
        .out   (out),
        .valid (valid)
    );

    // Golden reference model (D3 > D2 > D1 > D0, active-high)
    task compute_expected;
        input  [3:0] vec;
        output [1:0] eo;
        output       ev;
        begin
            if (vec[3]) begin
                eo = 2'b11; ev = 1'b1;
            end else if (vec[2]) begin
                eo = 2'b10; ev = 1'b1;
            end else if (vec[1]) begin
                eo = 2'b01; ev = 1'b1;
            end else if (vec[0]) begin
                eo = 2'b00; ev = 1'b1;
            end else begin
                eo = 2'b00; ev = 1'b0;
            end
        end
    endtask

    task apply_and_check;
        input [3:0] vec;
        begin
            in = vec;
            #50; // Allow full pad-to-pad propagation (well above max delay)
            compute_expected(vec, exp_out, exp_valid);
            total_checks = total_checks + 1;
            if (out !== exp_out || valid !== exp_valid) begin
                $display("FAIL: in=%b -> got out=%b valid=%b, expected out=%b valid=%b at t=%0t",
                         in, out, valid, exp_out, exp_valid, $time);
                errors = errors + 1;
            end else begin
                $display("PASS: in=%b -> out=%b valid=%b (t=%0t)", in, out, valid, $time);
            end
        end
    endtask

    initial begin
`ifdef VCD_FILE
        $dumpfile(`VCD_FILE);
        $dumpvars(0, tb_priority_encoder);
`endif
        in = 4'b0000;
        errors = 0;
        total_checks = 0;
        #20;

        $display("=== 1. Exhaustive 16-Combination Truth Table Verification ===");
        for (idx = 0; idx < 16; idx = idx + 1) begin
            apply_and_check(idx[3:0]);
        end

        $display("=== 2. Reverse & Simultaneous Multi-Bit Priority Stress ===");
        apply_and_check(4'b1111); // All active -> D3 wins (11, 1)
        apply_and_check(4'b0111); // D2..D0 active -> D2 wins (10, 1)
        apply_and_check(4'b0011); // D1..D0 active -> D1 wins (01, 1)
        apply_and_check(4'b0001); // D0 only -> D0 wins (00, 1)
        apply_and_check(4'b0000); // None -> invalid (00, 0)
        apply_and_check(4'b1010); // D3+D1 -> D3 wins (11, 1)
        apply_and_check(4'b0101); // D2+D0 -> D2 wins (10, 1)
        apply_and_check(4'b1001); // D3+D0 -> D3 wins (11, 1)

        $display("============================================================");
        $display("SUMMARY: total_checks=%0d, errors=%0d", total_checks, errors);
        if (errors == 0) begin
            $display("STATUS: ALL FUNCTIONAL CHECKS PASSED");
        end else begin
            $display("STATUS: FAILED (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

endmodule
