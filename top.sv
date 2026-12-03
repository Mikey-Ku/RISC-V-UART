// CHANGED IN PROJECT 2: added the UART pins _20a (tx) and _18a (rx) and
// connected them to memory.sv. The default program is now programs/hello.

`include "memory.sv"
`include "cpu.sv"

module top #(
    parameter PROGRAM = "programs/hello"
)(
    input logic clk,
    output logic LED,
    output logic RGB_R,
    output logic RGB_G,
    output logic RGB_B,
    output logic _20a,
    input logic _18a
);

    // Define CPU-to-memory and memory-mapped output signals.
    logic [2:0] funct3;
    logic dmem_wren;
    logic [31:0] dmem_address;
    logic [31:0] dmem_data_in;
    logic [31:0] dmem_data_out;
    logic [31:0] imem_address;
    logic [31:0] imem_data_out;

    logic reset;
    logic led;
    logic red;
    logic green;
    logic blue;
    logic uart_txd;

    // Instantiate the CPU and connect instruction/data memory.
    cpu u0 (
        .clk            (clk),
        .imem_data_out  (imem_data_out),
        .dmem_data_out  (dmem_data_out),
        .imem_address   (imem_address),
        .dmem_address   (dmem_address),
        .dmem_data_in   (dmem_data_in),
        .dmem_wren      (dmem_wren),
        .funct3         (funct3)
    );

    // Instantiate memory, peripherals, timers, and the UART.
    memory #(
        .IMEM_INIT_FILE_PREFIX  (PROGRAM)
    ) u1 (
        .clk            (clk),
        .funct3         (funct3),
        .dmem_wren      (dmem_wren),
        .dmem_address   (dmem_address),
        .dmem_data_in   (dmem_data_in),
        .imem_address   (imem_address),
        .imem_data_out  (imem_data_out),
        .dmem_data_out  (dmem_data_out),
        .reset          (reset),
        .led            (led),
        .red            (red),
        .green          (green),
        .blue           (blue),
        .uart_txd       (uart_txd),
        .uart_rxd       (_18a)
    );

    // Invert active-low board LED outputs.
    assign LED = ~led;
    assign RGB_R = ~red;
    assign RGB_G = ~green;
    assign RGB_B = ~blue;

    // Send UART output to the right header (_20a), input comes from _18a.
    assign _20a = uart_txd;

endmodule
