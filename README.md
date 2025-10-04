UART receiver for the ice40-hx8k FPGA


# Flash FPGA
```bash
yosys -p "synth_ice40 -json top.json" uart.v
```

```bash
nextpnr-ice40 --hx8k --package ct256 --json top.json --pcf ice40.pcf --asc top.asc
```

```bash
icepack top.asc top.bin
```

```bash
sudo iceprog top.bin
```

# Run testbench
``` bash
iverilog -o uart_sim uart.v uart_tb.v
```

```bash
vvp uart_sim
```

```bash
gtkwave uart_rx.vcd 
```