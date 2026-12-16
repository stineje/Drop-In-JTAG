# Drop-In-JTAG | Accumulator core handoff

Standalone subset of Drop-In-JTAG-main.zip. Place this directory anywhere, including under the repository root. Run commands here. No parent files, memory image, processor or FPGA project are needed.

## Build

- `make check` verifies the source snapshot against SHA256SUMS. Run before editing.
- `make sim` requires Questa or ModelSim with SystemVerilog support. Look for “All checks PASSED” in build/scan.log. The batch test checks HALT and SAMPLE/PRELOAD scan readback with a timeout and unknown-bit rejection. It does not verify every TAP instruction or flag. Use only one testbench per build.
- `make synth` requires Yosys with SystemVerilog support. It targets generic logic and writes build/top_accum.v and build/synth.log. No technology library or timing constraints are applied.
- For other flows, use rtl.f from this directory, define SYNTHESIS and select top_accum. defines.sv is an include file. Exclude both testbenches.

The original simple_example folder contains the interactive testbench, top.do, scan documentation. Run the original script from that folder in a fresh simulation workspace, since it deletes its local work library. The batch test is derived from that testbench with explicit failure and completion handling. The device ID RTL guards the device ID simulation check during synthesis and supplies the numeric fatal severity. The temporary simulator file was omitted.

## Core interface

| Ports | Direction | Function |
|---|---|---|
| sysclk, sys_reset | In | System clock and active-high reset |
| tck, tms, tdi, trst | In | TAP clock, mode, serial data and active-low reset |
| tdo | Out | Serial output, driven low when disabled |
| success, fail | Out | Sticky indicators for observed accumulator values 0x2A and 0xFF |

The accumulator starts at zero and adds six modulo 256. It reaches 42 after seven enabled edges. HALT takes time, so scan readback may be later. The 29-bit scan returns flags, result, accumulator, operand and opcode in that order. See simple_example/README.md for field positions.

## Before physical implementation

1. Confirm the foundry, process, PDK revision, shuttle wrapper, voltage domains, package and pad assignment. Confirm the example IDCODE (0x1002AC05) and whether TDO needs a pad output enable.
2. Decide whether to retain fail. Only even values are reachable, so synthesis may tie it low. Check that optimization preserves the required 29 scan stages and intended observation points.
3. Replace the simulation periods in constraints/clocks.sdc with actual targets. Define generated clocks, I/O delays, loads, uncertainty and reset constraints. Review the gated debug and scan clocks, crossing paths and reset release before applying any timing exceptions.
4. Run RTL and gate-level verification, technology mapping, floorplanning, power routing, placement, clock tree synthesis and routing. Complete timing, power integrity, DRC and LVS checks and the shuttle checklist before releasing layout.

This snapshot contains source and build recipes only. Verilator results are included below. Synthesis and physical signoff remain outstanding.

## Extended Questa regression

From this directory, run `vsim -c -do questa/run.do` or `make regression`.
For interactive waves, run `vsim -do questa/run.do`. Use a fresh session.
This separate test uses qreg_lib and runs for up to 10 us under the script.
The standalone bench has a 50 us watchdog. Batch success requires done=1
and errors=0. Look for REGRESSION PASSED or timestamped FAIL lines.

The regression checks reset, IDCODE, IR capture, BYPASS, 130 cycles of
accumulation including wraparound and sticky status, HALT, 29-bit SAMPLE,
STEP, RESUME and debug RESET. It uses internal RTL probes, not a gate netlist.
The clocks are 4 ns sysclk and 21 ns TCK. No DUT state is forced.

## Verilator

Run `make verilator` for 280 checks, `make verilator ARGS=+waves` for
build/accum.vcd or `make seeds` for 100 randomized initializations.
Requires Verilator 5 with timing support, C++20, Python 3 and Make.

This standalone copy includes two fixes in JTAG-HDL/jtag_test_logic.sv.
STEP uses a rising edge detector on its synchronized level. Debug reset
samples active-low TRST through the existing synchronizer. Hold TRST low
for several running sysclk cycles. Both simulators and synthesis use this
local RTL. The parent repository's shared JTAG files are unchanged.

Verilator 5.054 reports a width warning for the instruction decoder's
default X value. Four-state simulation, reset and clock crossing analysis
and physical signoff remain outstanding.

## Verification guide

[Read the illustrated guide](docs/verification.pdf) or edit the
[LaTeX source](docs/verification.tex). Run `make docs` here with a full
TeX Live installation to regenerate the PDF. The guide covers the pinout,
scan format, regression checks, reproduction commands and synthesis results.
