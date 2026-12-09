
module pe (
    input  logic clk,
    input  logic rst_n,

    input  logic clear_acc,
    input  logic valid_in,

    input  logic signed [7:0] a_in,
    input  logic signed [7:0] b_in,

    output logic signed [7:0]  a_out,
    output logic signed [7:0]  b_out,

    output logic signed [31:0] acc_out,
    output logic               valid_out
);

    // Signed 8-bit x 8-bit multiplication
    logic signed [15:0] product;

    // Explicit signed multiplication
    assign product = $signed(a_in) * $signed(b_in);

    // Sequential PE operation
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            a_out     <= 8'sd0;
            b_out     <= 8'sd0;
            acc_out   <= 32'sd0;
            valid_out <= 1'b0;

        end else begin

            // Forward activation and weight
            if (valid_in) begin
                a_out <= a_in;
                b_out <= b_in;
            end

            // Propagate transaction validity
            valid_out <= valid_in;

            // Accumulator control
            if (clear_acc) begin

                acc_out <= 32'sd0;

            end else if (valid_in) begin

                acc_out <= acc_out + {{16{product[15]}}, product};


module pe (
    input  logic clk,
    input  logic rst_n,

    input  logic clear_acc,
    input  logic valid_in,

    input  logic signed [7:0] a_in,
    input  logic signed [7:0] b_in,

    output logic signed [7:0]  a_out,
    output logic signed [7:0]  b_out,

    output logic signed [31:0] acc_out,
    output logic               valid_out
);

    // Signed 8-bit x 8-bit multiplication
    logic signed [15:0] product;

    // Explicit signed multiplication
    assign product = $signed(a_in) * $signed(b_in);

    // Sequential PE operation
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            a_out     <= 8'sd0;
            b_out     <= 8'sd0;
            acc_out   <= 32'sd0;
            valid_out <= 1'b0;

        end else begin

            // Forward activation and weight
            if (valid_in) begin
                a_out <= a_in;
                b_out <= b_in;
            end

            // Propagate transaction validity
            valid_out <= valid_in;

            // Accumulator control
            if (clear_acc) begin

                acc_out <= 32'sd0;

            end else if (valid_in) begin

                acc_out <= acc_out + {{16{product[15]}}, product};

            end

        end
    end

endmodule
            end

        end
    end

endmodule
