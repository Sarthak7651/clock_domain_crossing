# Clock Domain Crossing (CDC) in Verilog

Verilog implementations of common clock domain crossing techniques, each with a testbench, written while learning how to move signals and data safely between asynchronous clock domains.

## Why CDC matters

When a signal crosses from one clock domain to another, the receiving flip-flop can violate setup or hold time and go metastable. This can cause lost pulses, corrupted multi-bit data and bugs that only appear on silicon. Each design in this repository shows one standard way to handle a particular kind of crossing.

## Techniques covered

> Edit this table to match what is actually in the repository.

| Technique | Use case | Files |
|-----------|----------|-------|
| 2-FF synchronizer | Single-bit level signal, slow to fast or fast to slow | `sync_2ff.v` |
| Pulse synchronizer | Single-cycle pulse from a fast domain to a slow domain | `pulse_sync.v` |
| Toggle synchronizer | Reliable pulse or event transfer | `toggle_sync.v` |
| Handshake (req/ack) synchronizer | Multi-bit data with a request and acknowledge handshake | `handshake_sync.v` |
| Gray code counter | Multi-bit counter pointers that change one bit at a time | `gray_counter.v` |
| Asynchronous FIFO | Streaming multi-bit data between two clocks | `async_fifo.v` |

## Repository structure

```
.
├── rtl/        # design modules
├── tb/         # testbenches
└── README.md
```

> Update this tree to match your actual folders.

## Tools

- **Simulator:** Xilinx Vivado (XSim) *(change if you used something else)*
- **Waveform viewer:** Vivado waveform window or GTKWave

## How to run

### Vivado

1. Create an RTL project and add the files from `rtl/` as design sources.
2. Add the matching testbench from `tb/` as a simulation source.
3. Set it as the top simulation module and run behavioral simulation.
4. Check the waveforms for correct data transfer across the two clocks.

### Icarus Verilog

```bash
iverilog -o sim rtl/<design>.v tb/<design>_tb.v
vvp sim
gtkwave dump.vcd
```

## Testing approach

- Testbenches use two unrelated clock frequencies to model asynchronous domains.
- Each test checks that every transferred value arrives correctly and in order.
- Cases include a fast-to-slow crossing and a slow-to-fast crossing.

## Key points to remember

- Never pass a multi-bit bus through plain 2-FF synchronizers. Use Gray coding, a handshake or an async FIFO instead.
- A pulse from a fast clock can be missed by a slow clock, so it must be stretched or converted to a toggle.
- Synchronize a signal before using it, and avoid combinational logic between the source flop and the synchronizer.
- Reset also needs a safe crossing: assert asynchronously, deassert synchronously.

## Author

**Sarthak**
GitHub: [@Sarthak7651](https://github.com/Sarthak7651)
