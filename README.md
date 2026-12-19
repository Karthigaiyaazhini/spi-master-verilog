# Parameterized SPI Master (Verilog)

A clean, synthesizable **SPI Mode 0 (CPOL=0, CPHA=0)** full-duplex master controller implemented in Verilog HDL, featuring a configurable clock divider, active-low chip select (`cs_n`), `start`/`busy`/`done` handshake, and a self-checking loopback testbench.

## Features
- **Protocol:** SPI Mode 0 (`sclk` idles low; MOSI driven before/on falling edges; MISO sampled on rising edges)
- **Parameterized Divider:** `CLK_DIV` sets system clock cycles per half `sclk` period
- **FSM Control:** 3-state FSM (`IDLE`, `TRANSFER`, `FINISH`) with clean single-cycle `done` strobe
- **Verification:** Self-checking loopback testbench (`mosi` wired to `miso`) testing `0xA5`, `0x3C`, `0xFF`, `0x00`, and `0x5A`

## Files
- **`rtl/spi_master.v`:** Parameterized SPI Mode 0 master controller
- **`tb/tb_spi_master.v`:** Self-checking loopback testbench

## How to Run
    verilator --lint-only -Wall --top-module spi_master rtl/spi_master.v
    iverilog -o spi.vvp rtl/spi_master.v tb/tb_spi_master.v
    vvp spi.vvp
    gtkwave spi_master.vcd &

## Simulation Waveform
SPI Mode 0 (CPOL=0, CPHA=0) master transaction showing `sclk`, `cs_n`, `mosi`/`miso` loopback, and verified received byte.

![SPI Master GTKWave Waveform](docs/spi_master_waveform.png)
