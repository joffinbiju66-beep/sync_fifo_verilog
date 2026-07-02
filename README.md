# Parameterized Synchronous FIFO in Verilog

## Overview

This project implements a parameterized synchronous FIFO in Verilog. The FIFO uses a single clock for both read and write operations and supports configurable data width and depth.

The design includes count-based full/empty detection, read/write pointer management, overflow and underflow handling, `dout_valid`, `data_count`, and simultaneous read-write operation.

## Features

- Parameterized data width and FIFO depth
- Synchronous single-clock FIFO design
- Count-based full and empty flag generation
- Read and write pointer management with wraparound
- Simultaneous read/write support
- Full + simultaneous read/write support
- Overflow detection
- Underflow detection
- `data_count` output to track FIFO occupancy
- `dout_valid` output to indicate valid read data
- Directed self-checking Verilog testbench

## Project Structure

```text
sync_fifo_verilog/
├── rtl/
│   └── sync_fifo.v
├── tb/
│   └── sync_fifo_tb.v
├── waveform/
│   └── fifo_waveform.png
├── README.md
└── .gitignore
