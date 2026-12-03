    # NEW IN PROJECT 2: prints "Hello, World!!" over the UART once a second.

    # Store "Hello, World!!\r\n" at data address 0 (the next word stays 0 as the terminator).
    lui t0, %hi(0x6C6C6548)         # "Hell"
    addi t0, t0, %lo(0x6C6C6548)
    sw t0, 0(x0)
    lui t0, %hi(0x57202C6F)         # "o, W"
    addi t0, t0, %lo(0x57202C6F)
    sw t0, 4(x0)
    lui t0, %hi(0x646C726F)         # "orld"
    addi t0, t0, %lo(0x646C726F)
    sw t0, 8(x0)
    lui t0, %hi(0x0A0D2121)         # "!!\r\n"
    addi t0, t0, %lo(0x0A0D2121)
    sw t0, 12(x0)
    addi s3, x0, 0                  # s3 = user LED brightness
    lui s4, 0xFF000                 # s4 = mask for the user LED byte

    # Send the string one byte at a time.
line:
    addi s1, x0, 0                  # s1 = address of the next character
next:
    lbu a0, 0(s1)
    beq a0, x0, done
wait_tx:
    lw t0, -16(x0)                  # 0xFFFFFFF0 bit 0 = UART busy
    bne t0, x0, wait_tx
    sw a0, -16(x0)                  # send the byte
    addi s1, s1, 1
    jal x0, next

    # Toggle the user LED, then wait one second using millis.
done:
    xor s3, s3, s4
    sw s3, -4(x0)
    lw s2, -8(x0)
wait_ms:
    lw t0, -8(x0)
    sub t0, t0, s2
    addi t1, x0, 1000
    bltu t0, t1, wait_ms
    jal x0, line
