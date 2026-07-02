# Parameterized Synchronous FIFO in Verilog

## Overview

This project implements and verifies a parameterized synchronous FIFO using Verilog. The FIFO uses a single clock for both read and write operations and supports configurable data width and depth.

The design includes count-based full/empty detection, read/write pointer management, overflow and underflow handling, `data_count`, `dout_valid`, and simultaneous read-write operation.

## Features

- Parameterized data width and FIFO depth
- Synchronous single-clock FIFO design
- Count-based full and empty flag generation
- Read and write pointer management with wraparound
- Simultaneous read/write support
- Full + simultaneous read/write support
- Overflow detection for invalid write attempts
- Underflow detection for invalid read attempts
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
```

## Design Details

The FIFO uses an internal memory array to store data. A write pointer tracks the next location to write, while a read pointer tracks the next location to read. A count register tracks the number of valid entries currently stored in the FIFO.

- `empty` is asserted when `count == 0`
- `full` is asserted when `count == DEPTH`
- Write-only operation increments `count`
- Read-only operation decrements `count`
- Simultaneous read/write keeps `count` unchanged

The design also supports the case where the FIFO is full and both read and write are requested in the same clock cycle. Since the read operation creates space, the write is also accepted and overflow is not asserted.

## Interface

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Clock signal |
| `reset` | Input | Synchronous active-high reset |
| `wr_en` | Input | Write enable |
| `rd_en` | Input | Read enable |
| `din` | Input | Input data |
| `dout` | Output | Registered output data |
| `full` | Output | FIFO full flag |
| `empty` | Output | FIFO empty flag |
| `overflow` | Output | Indicates invalid write attempt |
| `underflow` | Output | Indicates invalid read attempt |
| `data_count` | Output | Number of valid entries in FIFO |
| `dout_valid` | Output | Indicates newly valid read data on `dout` |

## Parameters

| Parameter | Description | Default |
|---|---|---|
| `DATA_WIDTH` | Width of each FIFO data word | 8 |
| `DEPTH` | Number of FIFO entries | 8 |
| `ADDR_WIDTH` | Pointer width required to address FIFO depth | 3 |

## Verification

The testbench is a directed self-checking Verilog testbench. It verifies:

- Reset behavior
- Basic write operation
- FIFO ordering during reads
- Underflow when reading from an empty FIFO
- Full condition after filling the FIFO
- Overflow when writing to a full FIFO
- Simultaneous read/write operation
- Full + simultaneous read/write operation
- Correct insertion of new data during full simultaneous read/write

## Simulation

Run using Icarus Verilog:

```bash
iverilog -o fifo_tb rtl/sync_fifo.v tb/sync_fifo_tb.v
vvp fifo_tb
```

Expected final output:

```text
ALL FIFO TESTS PASSED
```

To view the waveform:

```bash
gtkwave fifo.vcd
```

## Waveform

The waveform shows reset, write/read operations, FIFO ordering, full/empty behavior, overflow/underflow pulses, `data_count`, and `dout_valid`.

![FIFO Waveform](waveform/fifo_waveform.png)

## Tools Used

- Verilog
- Icarus Verilog
- GTKWave

## Resume Summary

Designed and verified a parameterized synchronous FIFO in Verilog with count-based full/empty detection, overflow/underflow handling, `dout_valid`, pointer wraparound, and simultaneous read-write support using a directed self-checking testbench.
