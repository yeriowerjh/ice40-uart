module uart_rx(
    input clk,
    input RX,
    output LED1,
    output LED2,
    output LED3,
    output LED4,
    output LED5,
    output LED6,
    output LED7,
    output LED8
    );

parameter CLK_FREQ = 12000000;
parameter BAUD_RATE = 9600;

localparam DIVISOR = CLK_FREQ / BAUD_RATE;

reg[15:0] clk_counter = 0;

reg [2:0] uart_state = 0;
reg [2:0] bit_idx = 0;
reg [7:0] rx_data;
reg [7:0] data_out;

reg rx_sync1 = 1;
reg rx_sync2 = 1;

localparam IDLE = 3'd0;
localparam START = 3'd1;
localparam DATA = 3'd2;
localparam STOP = 3'd3;


always@(posedge clk)
begin
    rx_sync1 <= RX;
    rx_sync2 <= rx_sync1;
    if (uart_state == IDLE && rx_sync2 == 0)
    begin
        uart_state <= START;
        clk_counter <= 0;
    end

    else if (uart_state == START)
    begin
        clk_counter <= clk_counter + 1;
        if (clk_counter == DIVISOR / 2)
        begin
            uart_state <= DATA;
            clk_counter <= 0;
        end
    end

    else if(uart_state == DATA)
    begin
        clk_counter <= clk_counter + 1;
        if (clk_counter == DIVISOR - 1)
        begin
            rx_data[bit_idx] <= rx_sync2;
            bit_idx <= bit_idx + 1;
            if(bit_idx == 7)
            begin
                bit_idx <= 0;
                uart_state <= STOP;
            end
            clk_counter <= 0;
        end
    end

    else if (uart_state == STOP)
    begin
        clk_counter <= clk_counter + 1;
        if (clk_counter == DIVISOR - 1)
        begin
            data_out <= rx_data;
            clk_counter <= 0;
            uart_state <= IDLE;
        end
    end
end

assign {LED8, LED7, LED6, LED5, LED4, LED3, LED2, LED1} = data_out;

endmodule