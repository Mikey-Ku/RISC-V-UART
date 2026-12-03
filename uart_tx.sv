// NEW IN PROJECT 2: UART transmitter (8N1)

module uart_tx #(
    parameter CLKS_PER_BIT = 104            // CLK freq is 12MHz, so 104 cycles per bit is 115200 baud
)(
    input logic     clk,
    input logic     start,
    input logic     [7:0] data,
    output logic    tx,
    output logic    busy
);

    // Hold the stop bit, eight data bits, and start bit, sent LSB first.
    logic [9:0] shift_value = 10'h3FF;
    logic [3:0] bit_count = 4'd0;
    logic [$clog2(CLKS_PER_BIT) - 1:0] clk_count = 0;

    // Load a new byte when idle, then shift one bit out every bit period.
    always_ff @(posedge clk) begin
        if (bit_count == 4'd0) begin
            if (start == 1'b1) begin
                shift_value <= { 1'b1, data, 1'b0 };
                bit_count <= 4'd10;
                clk_count <= 0;
            end
        end
        else if (clk_count == CLKS_PER_BIT - 1) begin
            shift_value <= { 1'b1, shift_value[9:1] };
            bit_count <= bit_count - 1;
            clk_count <= 0;
        end
        else begin
            clk_count <= clk_count + 1;
        end
    end

    assign tx = shift_value[0];
    assign busy = (bit_count != 4'd0);

endmodule
