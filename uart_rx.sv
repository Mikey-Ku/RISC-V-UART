// NEW IN PROJECT 2: UART receiver (8N1)

module uart_rx #(
    parameter CLKS_PER_BIT = 104            // CLK freq is 12MHz, so 104 cycles per bit is 115200 baud
)(
    input logic     clk,
    input logic     rx,
    input logic     clear,
    output logic    [7:0] data,
    output logic    valid
);

    // Define state variable values
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;

    logic [1:0] state = IDLE;
    logic [$clog2(CLKS_PER_BIT) - 1:0] clk_count = 0;
    logic [2:0] bit_index = 3'd0;
    logic [7:0] shift_value = 8'd0;

    // Pass the asynchronous rx line through two flip-flops.
    logic rx_meta = 1'b1;
    logic rx_sync = 1'b1;

    initial begin
        data = 8'd0;
        valid = 1'b0;
    end

    always_ff @(posedge clk) begin
        rx_meta <= rx;
        rx_sync <= rx_meta;
    end

    // Find the start bit, sample each data bit in its middle, then check the stop bit.
    always_ff @(posedge clk) begin
        unique case (state)
            IDLE:
                if (rx_sync == 1'b0) begin
                    state <= START;
                    clk_count <= 0;
                end
            START:
                if (clk_count == CLKS_PER_BIT / 2 - 1) begin
                    if (rx_sync == 1'b0) begin
                        state <= DATA;
                        bit_index <= 3'd0;
                    end
                    else begin
                        state <= IDLE;
                    end
                    clk_count <= 0;
                end
                else begin
                    clk_count <= clk_count + 1;
                end
            DATA:
                if (clk_count == CLKS_PER_BIT - 1) begin
                    shift_value <= { rx_sync, shift_value[7:1] };
                    clk_count <= 0;
                    if (bit_index == 3'd7)
                        state <= STOP;
                    else
                        bit_index <= bit_index + 1;
                end
                else begin
                    clk_count <= clk_count + 1;
                end
            STOP:
                if (clk_count == CLKS_PER_BIT - 1) begin
                    state <= IDLE;
                    clk_count <= 0;
                end
                else begin
                    clk_count <= clk_count + 1;
                end
        endcase
    end

    // Hold the received byte and flag it valid until software clears it.
    always_ff @(posedge clk) begin
        if (state == STOP && clk_count == CLKS_PER_BIT - 1 && rx_sync == 1'b1) begin
            data <= shift_value;
            valid <= 1'b1;
        end
        else if (clear == 1'b1) begin
            valid <= 1'b0;
        end
    end

endmodule
