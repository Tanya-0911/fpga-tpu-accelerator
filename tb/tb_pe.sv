
`timescale 1ns/1ps

module tb_pe;

    logic clk;
    logic rst_n;
    logic clear_acc;
    logic valid_in;

    logic signed [7:0] a_in;
    logic signed [7:0] b_in;

    logic signed [7:0] a_out;
    logic signed [7:0] b_out;

    logic signed [31:0] acc_out;
    logic valid_out;

    integer errors = 0;

    // DUT instantiation
    pe dut (
        .clk(clk),
        .rst_n(rst_n),
        .clear_acc(clear_acc),
        .valid_in(valid_in),
        .a_in(a_in),
        .b_in(b_in),
        .a_out(a_out),
        .b_out(b_out),
        .acc_out(acc_out),
        .valid_out(valid_out)
    );

    // 100 MHz simulation clock
    always #5 clk = ~clk;

    // Check accumulator
    task automatic check_acc(
        input logic signed [31:0] expected,
        input string test_name
    );
        begin
            if (acc_out !== expected) begin
                $display("FAIL: %s | Expected=%0d Actual=%0d",
                         test_name, expected, acc_out);
                errors = errors + 1;
            end else begin
                $display("PASS: %s | ACC=%0d",
                         test_name, acc_out);
            end
        end
    endtask

    // Apply one valid MAC transaction
    task automatic apply_mac(
        input logic signed [7:0] a,
        input logic signed [7:0] b,
        input logic signed [31:0] expected,
        input string test_name
    );
        begin
            @(negedge clk);

            a_in = a;
            b_in = b;
            valid_in = 1'b1;

            @(posedge clk);
            #1;

            check_acc(expected, test_name);

            if (valid_out !== 1'b1 ||
                a_out !== a ||
                b_out !== b) begin

                $display("FAIL: Forwarding/valid: %s",
                         test_name);
                errors = errors + 1;

            end
        end
    endtask

    initial begin

        $dumpfile("sim/pe.vcd");
        $dumpvars(0, tb_pe);

        clk = 0;
        rst_n = 0;
        clear_acc = 0;
        valid_in = 0;
        a_in = 0;
        b_in = 0;

        // Reset
        #12;
        rst_n = 1;

        @(posedge clk);
        #1;

        check_acc(32'sd0, "Reset");

        // Positive multiplication: 10 * 5 = 50
        apply_mac(8'sd10, 8'sd5,
                  32'sd50, "Positive multiplication");

        // Accumulation: 50 + (-10) = 40
        apply_mac(-8'sd2, 8'sd5,
                  32'sd40, "Negative multiplication");

        // Accumulation: 40 + 12 = 52
        apply_mac(8'sd4, 8'sd3,
                  32'sd52, "Multiple MAC operations");

        // Extreme negative operand: -128 * 127
        apply_mac(-8'sd128, 8'sd127,
                  32'sd(-16204),
                  "INT8 minimum operand");

        // Insert invalid transaction
        @(negedge clk);
        valid_in = 0;
        a_in = 8'sd20;
        b_in = 8'sd20;

        @(posedge clk);
        #1;

        check_acc(32'sd(-16204), "Invalid transaction");

        if (valid_out !== 1'b0) begin
            $display("FAIL: Valid signal during bubble");
            errors = errors + 1;
        end

        // Clear accumulator
        @(negedge clk);
        clear_acc = 1;

        @(posedge clk);
        #1;

        check_acc(32'sd0, "Accumulator clear");

        @(negedge clk);
        clear_acc = 0;

        // Minimum x minimum: -128 * -128 = 16384
        apply_mac(-8'sd128, -8'sd128,
                  32'sd16384, "INT8 extreme multiplication");

        // Finish
        @(negedge clk);

        if (errors == 0)
            $display("\nALL PE TESTS PASSED");
        else
            $display("\nPE TESTS FAILED: %0d errors", errors);

        $finish;

    end

endmodule
