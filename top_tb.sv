// CHANGED IN PROJECT 2: rewritten to run hello.s and echo.s and act as the
// serial terminal on their UART pins.

`timescale 10ns/10ns
`include "top.sv"

module top_tb;

    // One UART bit lasts 104 clock cycles, and one clock cycle is 8 time units.
    localparam BIT_TIME = 104 * 8;

    // Initialize clock and test state.
    logic clk = 0;
    int errors = 0;

    logic LED0, RGB_R0, RGB_G0, RGB_B0, tx0;
    logic LED1, RGB_R1, RGB_G1, RGB_B1, tx1;
    logic rx1 = 1'b1;

    // Received text, plus a copy with \r and \n written out for the log.
    string hello_text = "";
    string hello_shown = "";
    string echo_text = "";

    // Instantiate the two test programs.
    top #(
        .PROGRAM    ("programs/hello")
    ) u0 (
        .clk        (clk),
        .LED        (LED0),
        .RGB_R      (RGB_R0),
        .RGB_G      (RGB_G0),
        .RGB_B      (RGB_B0),
        ._20a       (tx0),
        ._18a       (1'b1)
    );

    top #(
        .PROGRAM    ("programs/echo")
    ) u1 (
        .clk        (clk),
        .LED        (LED1),
        .RGB_R      (RGB_R1),
        .RGB_G      (RGB_G1),
        .RGB_B      (RGB_B1),
        ._20a       (tx1),
        ._18a       (rx1)
    );

    // Print and count a single string comparison.
    task check(input string name, input string actual, input string expected, input string shown);
        if (actual == expected)
            $display("PASS  %-36s \"%s\"", name, shown);
        else begin
            $display("FAIL  %-36s \"%s\"", name, shown);
            errors++;
        end
    endtask

    // Drive one 8N1 byte onto the echo processor's rx line.
    task send_byte(input logic [7:0] value);
        rx1 = 1'b0;
        #(BIT_TIME);
        for (int i = 0; i < 8; i++) begin
            rx1 = value[i];
            #(BIT_TIME);
        end
        rx1 = 1'b1;
        #(BIT_TIME);
    endtask

    // Decode bytes from the hello processor's tx line.
    always begin
        logic [7:0] value;
        @(negedge tx0);
        #(BIT_TIME + BIT_TIME / 2);
        for (int i = 0; i < 8; i++) begin
            value[i] = tx0;
            #(BIT_TIME);
        end
        if (tx0 !== 1'b1)
            $display("FAIL  hello stop bit missing");
        hello_text = $sformatf("%s%c", hello_text, value);
        if (value == 8'h0D)
            hello_shown = { hello_shown, "\\r" };
        else if (value == 8'h0A)
            hello_shown = { hello_shown, "\\n" };
        else
            hello_shown = $sformatf("%s%c", hello_shown, value);
    end

    // Decode bytes from the echo processor's tx line.
    always begin
        logic [7:0] value;
        @(negedge tx1);
        #(BIT_TIME + BIT_TIME / 2);
        for (int i = 0; i < 8; i++) begin
            value[i] = tx1;
            #(BIT_TIME);
        end
        if (tx1 !== 1'b1)
            $display("FAIL  echo stop bit missing");
        echo_text = $sformatf("%s%c", echo_text, value);
    end

    // Type into the echo program while hello prints its first line.
    initial begin
        logic [87:0] typed = "Hi, RISC-V!";
        #(20 * BIT_TIME);
        for (int i = 10; i >= 0; i--)
            send_byte(typed[8 * i +: 8]);
    end

    // Check both programs after they have finished sending.
    initial begin
        $dumpfile("top_tb.vcd");
        $dumpvars(0, top_tb);
        #(200 * BIT_TIME);

        $display("\nprograms/hello");
        check("tx line prints the message", hello_text, "Hello, World!!\015\n", hello_shown);
        if (LED0 === 1'b0)
            $display("PASS  %-36s", "user LED toggled on after the line");
        else begin
            $display("FAIL  %-36s", "user LED toggled on after the line");
            errors++;
        end

        $display("\nprograms/echo");
        check("tx line echoes what rx received", echo_text, "Hi, RISC-V!", echo_text);

        if (errors == 0)
            $display("\nALL TESTS PASSED");
        else
            $display("\n%0d TESTS FAILED", errors);
        $finish;
    end

    // Toggle the shared clock continuously.
    always begin
        #4
        clk = ~clk;
    end

endmodule
