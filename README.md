# 8-bit SystemVerilog ALU

This project implements a synthesizable, combinational 8-bit ALU compatible with the RTL subset supported by Vivado and suitable for integration with a Nexys A7-100T design.

## Interface

| Port | Width | Description |
|---|---:|---|
| `a` | 8 | First operand |
| `b` | 8 | Second operand |
| `opcode` | 3 | Operation select |
| `result` | 8 | ALU result |
| `zero` | 1 | `1` when `result` is zero |
| `carry` | 1 | Add carry-out; subtraction no-borrow indicator |
| `overflow` | 1 | Signed two's-complement overflow for add/subtract |

## Opcode map

| Opcode | Operation |
|---|---|
| `000` | Addition (`a + b`) |
| `001` | Subtraction (`a - b`) |
| `010` | Bitwise AND |
| `011` | Bitwise OR |
| `100` | Bitwise XOR |
| `101` | Pass through `a` |
| `110` | Pass through `b` |
| `111` | Reserved; produces zero |

For logical, pass-through, and reserved operations, `carry` and `overflow` are zero. Subtraction uses the conventional adder carry convention: `carry=1` means the subtraction did not borrow.

## Simulation

From the project root:

```sh
./simulation/run_sim.sh
```

The testbench uses:

```systemverilog
$dumpfile("waveform.vcd");
$dumpvars(0, alu_tb);
```

It exhaustively tests all `8 x 256 x 256 = 524,288` combinations against an independent reference model and reports a final PASS/FAIL summary. The VCD is written to `waveform.vcd` in the project root.

## Nexys A7 integration

The ALU itself has no clock or reset because it is combinational. In Vivado, instantiate it from a top-level wrapper and map `a`, `b`, and `opcode` to switches or other input interfaces. Map `result`, `zero`, `carry`, and `overflow` to LEDs, seven-segment display decode logic, or an internal debug interface.

Use the official Nexys A7-100T master XDC file to fill in `constraints/nexys_a7_template.xdc`. For each mapped port, assign the board package pin and `LVCMOS33` I/O standard. If a clocked wrapper is added for registered inputs/outputs or debouncing, assign the board clock pin and add a `create_clock` constraint with the board clock period. Pushbuttons are asynchronous mechanical inputs, so synchronize and debounce them before using them as control signals.
