`timescale 1ns/1ps

module uart_rx_tb;

// Clock and reset
reg clk;
reg rx;
wire [7:0] leds;

// Instantiate the UART receiver
uart_rx #(
    .CLK_FREQ(12000000),
    .BAUD_RATE(9600)
) dut (
    .clk(clk),
    .RX(rx),
    .LED1(leds[0]),
    .LED2(leds[1]),
    .LED3(leds[2]),
    .LED4(leds[3]),
    .LED5(leds[4]),
    .LED6(leds[5]),
    .LED7(leds[6]),
    .LED8(leds[7])
);

// Clock generation (12 MHz)
initial begin
    clk = 0;
    forever #41.667 clk = ~clk; // 12 MHz = 83.333ns period
end

// UART bit time calculation
localparam real BIT_TIME = 1000000000.0 / 9600.0; // nanoseconds per bit

// Task to send a UART byte
task send_uart_byte;
    input [7:0] data;
    integer i;
    begin
        // Start bit
        rx = 0;
        #BIT_TIME;
        
        // Data bits (LSB first)
        for (i = 0; i < 8; i = i + 1) begin
            rx = data[i];
            #BIT_TIME;
        end
        
        // Stop bit
        rx = 1;
        #BIT_TIME;
    end
endtask

// Test stimulus
initial begin
    // Initialize
    rx = 1; // Idle state
    
    // Create VCD file for waveform viewing
    $dumpfile("uart_rx.vcd");
    $dumpvars(0, uart_rx_tb);
    
    // Wait for a bit
    #1000;
    
    // Send test byte 0x55 (01010101)
    $display("Sending 0x55...");
    send_uart_byte(8'h55);
    #1000;
    $display("Received: 0x%h (LEDs: %b)", leds, leds);
    
    // Send test byte 0xAA (10101010)
    $display("Sending 0xAA...");
    send_uart_byte(8'hAA);
    #1000;
    $display("Received: 0x%h (LEDs: %b)", leds, leds);
    
    // Send test byte 0xFF
    $display("Sending 0xFF...");
    send_uart_byte(8'hFF);
    #1000;
    $display("Received: 0x%h (LEDs: %b)", leds, leds);
    
    // Send test byte 0x00
    $display("Sending 0x00...");
    send_uart_byte(8'h00);
    #1000;
    $display("Received: 0x%h (LEDs: %b)", leds, leds);
    
    // Send test byte 0xA5
    $display("Sending 0xA5...");
    send_uart_byte(8'hA5);
    #1000;
    $display("Received: 0x%h (LEDs: %b)", leds, leds);
    
    $display("Simulation complete!");
    $finish;
end

// Monitor for debugging
initial begin
    $monitor("Time=%0t rx=%b state=%d bit_idx=%d rx_data=%h data_out=%h", 
             $time, rx, dut.uart_state, dut.bit_idx, dut.rx_data, dut.data_out);
end

endmodule