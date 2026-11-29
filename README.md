# UART with SystemVerilog Class-Based Verification Environment

A UART (transmitter + receiver) written in Verilog, verified with a class-based SystemVerilog testbench (generator, driver, monitor, scoreboard) and two directed testbenches.

## Features
- UART frame: 1 start bit, 8 data bits (LSB first), 1 even parity bit, 1 stop bit
- Baud rate 115200 (parameterized `clk_freq` and `baud` in the baud generators)
- Transmitter on `clk1` (100 MHz), 1x baud tick, FSM-based control path, PISO shift register, parity generator and output mux
- Receiver on `clk2` (50 MHz), 16x oversampling baud tick, start-bit validation, SIPO shift register, parity checker and stop-bit checker
- Error flags: `parity_error`, `stop_error`
- Status outputs: `tx_busy`, `rx_busy`
- Asynchronous active-high reset (`rst`)
- Class-based SV testbench with randomized stimulus and self-checking scoreboard

## Architecture

```
                 +------------------- uart_top -------------------+
                 |                                                |
 data_in[7:0] -->|  tx_top  --(tx_out)-->  rx_top  --> data_out   |
 start ---------->|  (clk1)                 (clk2)   --> parity_error
                 |    |                       |      --> stop_error
                 |    +--> tx_busy            +----> rx_busy      |
                 +------------------------------------------------+

 tx_top : baudgen + uart_controlpath (FSM) + uart_datapath (tx_piso, tx_gen, mux)
 rx_top : baudgen_rx + controlpath (FSM) + datapath (start, sipo, parity, stop)
```

### Transmitter FSM
`idle -> start -> data (8 bits) -> parity -> stop -> idle`

| `mux_select` | Output on `tx_out`  |
|--------------|---------------------|
| `2'b00`      | Start bit (0)       |
| `2'b01`      | Data bit from PISO  |
| `2'b10`      | Parity bit          |
| `2'b11`      | Stop / idle (1)     |

### Receiver FSM
`idle -> data (8 bits) -> parity -> stop -> idle`, started by `start_valid` from the start-bit detector (falling edge + mid-bit re-check).

## Repository Structure

```
uart-sv-verification/
├── README.md
├── rtl/
│   ├── uart_top.v            # Top level: TX -> RX connected back to back
│   ├── tx_top.v              # Transmitter top
│   ├── tx_baud_gen.v         # TX baud generator (module baudgen)
│   ├── tx_controlpath.v      # TX FSM (module uart_controlpath)
│   ├── tx_datapath.v         # TX datapath (module uart_datapath)
│   ├── tx_piso.v             # Parallel-in serial-out register
│   ├── tx_gen.v              # Parity generator
│   ├── tx_mux.v              # Output mux (module mux)
│   ├── rx_top.v              # Receiver top
│   ├── rx_baud_gen.v         # RX 16x baud generator (module baudgen_rx)
│   ├── rx_controlpath.v      # RX FSM (module controlpath)
│   ├── rx_datapath.v         # RX datapath (module datapath)
│   ├── rx_start.v            # Start-bit detector (module start)
│   ├── rx_sipo.v             # Serial-in parallel-out register (module sipo)
│   ├── rx_parity_checker.v   # Parity checker (module parity)
│   └── rx_stop.v             # Stop-bit checker (module stop)
├── tb/
│   ├── sv_tb.sv              # SV testbench top (module tb)
│   ├── interface.sv          # Interface intf
│   ├── packet.sv             # Transaction class
│   ├── generator.sv          # Randomized packet generator (10 packets)
│   ├── driver.sv             # Drives data_in / start
│   ├── monitor.sv            # Samples DUT outputs
│   ├── scorebaord.sv         # Scoreboard (file name kept as in the source)
│   ├── agent.sv              # Generator + driver + monitor
│   ├── environment.sv        # Agent + scoreboard
│   ├── program.sv            # Test program
│   ├── uart_tb.v             # Directed loopback testbench (7 patterns)
│   └── tb.v                  # Directed TX-only testbench (4 patterns)
└── sim/
    ├── run.do                # QuestaSim run script
    └── transcript            # QuestaSim log of the SV testbench run
```

## Verification Environment

```
 generator --(mailbox)--> driver --> [ interface ] --> uart_top (DUT)
                                           |
                                        monitor --(mailbox)--> scoreboard
```

| Component    | Role |
|--------------|------|
| `packet`     | Transaction: random `data_in`, `start`; captured `data_out`, `stop_error`, `parity_error`, busy flags |
| `generator`  | Creates 10 randomized packets |
| `driver`     | Waits for TX and RX idle, drives `data_in` and a one-cycle `start`, waits for the frame to complete |
| `monitor`    | Samples outputs when `rx_busy` falls |
| `scoreboard` | PASS if `data_out == data_in` and `stop_error == 0` and `parity_error == 0` |

### Result (from `sim/transcript`, QuestaSim 10.7c)
- 10 randomized transactions: **10 PASS, 0 FAIL**
- Compile: 0 errors, 1 warning (`randomize()` return value ignored in `generator.sv`)

### Directed testbenches
- `uart_tb.v`: loopback test with the patterns `10110101`, `00000000`, `11111111`, `10101010`, `01010101`, `11110000`, `00001111`
- `tb.v`: TX-only test with `10110101`, `11001100`, `11110000`, `11000011`

## How to Run

Requires QuestaSim / ModelSim. Run from the `sim/` folder.

SystemVerilog class-based testbench:
```
vlib work
vlog +acc +incdir+../rtl +incdir+../tb ../tb/sv_tb.sv
vsim -debugDB tb
run -all
```

Directed loopback testbench:
```
vlib work
vlog +incdir+../rtl ../tb/uart_tb.v
vsim tb
run -all
```

`sv_tb.sv`, `uart_tb.v` and `tb.v` all define a module named `tb`, so compile only one of them at a time.

If all files are kept in a single folder (as in the original project), the provided `run.do` works unchanged:
```
do run.do
```

## Possible Improvements
- Error-injection tests for `parity_error` and `stop_error`
- Functional coverage and constrained-random corner cases (all-zeros, all-ones, back-to-back frames)
- End-of-test PASS/FAIL summary in the scoreboard
- Baud-rate tolerance tests between `clk1` and `clk2`

## Status
RTL and SV testbench complete. Random test: 10/10 transactions passed.
