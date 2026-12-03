    # NEW IN PROJECT 2: sends back every byte the UART receives.

    # Wait for a received byte, then send it back.
loop:
    lw t0, -20(x0)                  # 0xFFFFFFEC = { valid, byte }
    andi t1, t0, 256
    beq t1, x0, loop
    sw x0, -20(x0)                  # clear the valid flag
    andi a0, t0, 255
wait_tx:
    lw t1, -16(x0)                  # 0xFFFFFFF0 bit 0 = UART busy
    bne t1, x0, wait_tx
    sw a0, -16(x0)                  # send the byte
    jal x0, loop
