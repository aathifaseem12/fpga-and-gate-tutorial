# University laboratory tutorial: two-input AND gate

## Objective and equipment

Implement `LED0 = SW0 AND SW1` on the Digilent Nexys A7-100T using Verilog
and Vivado. The LED lights only when both switches are ON. You need the
Nexys A7-100T (`xc7a100tcsg324-1`), a USB data cable, Windows 11, Vivado with
Artix-7 support and cable drivers, and either Icarus Verilog plus GTKWave or
Vivado Simulator. No clock, reset, external circuit, or additional IP is needed.

## 1. Understand the Verilog

The complete logic in `src/and_gate.v` is:

```verilog
module and_gate (
    input  wire sw0,
    input  wire sw1,
    output wire led0
);
    assign led0 = sw0 & sw1;
endmodule
```

`input` receives a switch value and `output` drives the LED. Each wire is
one bit. `&` is bitwise AND; for these one-bit operands it implements the
AND truth table. `assign` continuously updates the output when an input
changes. There is no stored state and no clocked process. The source file
also sets simulation time units and disables implicit wires to catch typos.

**Screenshot 1: now**, open the source in your editor and capture the module
and continuous assignment with the filename visible.

## 2. Understand the constraints

| Verilog port | Board component | FPGA package pin | I/O standard |
| --- | --- | --- | --- |
| sw0 | SW0 | J15 | LVCMOS33 |
| sw1 | SW1 | L16 | LVCMOS33 |
| led0 | LED0 | H17 | LVCMOS33 |

`constraints/nexys_a7.xdc` maps each module port to the physical package pin
and its 3.3 V logic standard. Names are case sensitive and match the source
exactly. Pins are taken from the official Digilent Nexys A7-100T master XDC,
linked in README.md. There is no clock constraint because there is no clock.

**Screenshot 2: now**, capture all three active XDC lines and the filename.

## 3. Simulate before programming

Run the PowerShell simulation commands in README.md. The testbench creates
the design instance, applies 00, 01, 10 and 11 for 10 ns each, and compares
the output against explicit expected values 0, 0, 0 and 1. It prints PASS or
FAIL for each case and fails the run on any error. These delays are test
stimulus intervals, not measurements of physical board delay.

**Screenshot 3: immediately after simulation**, capture the command and all
four PASS lines plus the overall PASS result. If a case fails, correct it
and rerun before capturing the successful result.

Open `build/sim/and_gate_tb.vcd` in GTKWave. In the signal tree select
`and_gate_tb`, add `sw0`, `sw1` and `led0` to the wave view and zoom to fit
0-40 ns. LED0 is low over 0-30 ns and high over 30-40 ns.

**Screenshot 4: now**, capture the three named waveforms with the time axis
and all four intervals visible. This is simulated behavior, not a hardware
measurement. A real Icarus run has already passed; see the saved log in
`build/sim/simulation.log`. No screenshot has been fabricated.

## 4. Create and synthesize the Vivado project

Follow README.md's Vivado setup commands. For screenshots at each stage,
run `create_project.tcl` first, open `build/vivado/and_gate.xpr`, and use
the GUI stages below. Alternatively `build.tcl` executes the entire build;
afterward open the completed runs and reports to capture the same evidence.

Confirm top module `and_gate`, simulation top `and_gate_tb`, and part
`xc7a100tcsg324-1`. Only the design belongs in synthesis; the testbench
belongs under Simulation Sources.

**Screenshot 5: before synthesis**, capture the Sources pane and Project
Summary showing the correct top and device.

Select **Run Synthesis**. Synthesis translates the HDL into FPGA logic.
When it completes successfully, select **Open Synthesized Design** and
inspect the schematic or utilization report. Expect a small amount of
combinational LUT logic and I/O buffers, with no flip-flops. Exact counts
must come from your actual report.

**Screenshot 6: after successful synthesis**, capture its completed status
and the synthesized schematic or utilization report.

## 5. Implement and generate the bitstream

Select **Run Implementation**. Implementation places and routes the logic
on the selected FPGA. After success select **Open Implemented Design**;
check I/O assignments and DRC. This design has no specified clock or
external timing deadline, so a no-clock/unconstrained timing message does
not establish timing closure. Do not claim a measured maximum clock speed.

**Screenshot 7: after implementation**, capture the completed status and
I/O report showing the three assigned pins. Review errors before proceeding.

Select **Generate Bitstream**. A bitstream contains the configuration data
loaded into the FPGA. The expected output path after success is
`build/vivado/and_gate.runs/impl_1/and_gate.bit`.

**Screenshot 8: after successful bitstream generation**, capture the
completion dialog or run status and the actual `.bit` file location.

Vivado was not detected during project preparation. Synthesis,
implementation and bitstream results remain unverified until you run them;
the paths above describe future outputs, not files already generated.

## 6. Connect and program the FPGA

Follow README.md's numbered board programming procedure: select JP3 USB
power with power off, connect the PC to the board's J6 **PROG** port using
a data cable, then switch power on. In Vivado choose **Open Hardware Manager
> Open Target > Auto Connect**. Confirm the XC7A100T device, right-click it,
choose **Program Device**, browse to the generated `and_gate.bit`, and click
**Program**. JTAG works regardless of the JP1 boot-mode setting. This lab
does not program configuration flash.

**Screenshot 9: after programming succeeds**, capture Hardware Manager's
device and successful programming status. A connected target alone does
not prove that your design was programmed.

## 7. Verify the physical truth table

Move the board switches one combination at a time and record what LED0
actually does:

| SW0 | SW1 | Expected LED0 | Observed LED0 (fill in) |
| --- | --- | --- | --- |
| OFF | OFF | OFF | |
| OFF | ON | OFF | |
| ON | OFF | OFF | |
| ON | ON | ON | |

**Photos 10-13: at each combination**, take a clear photo that includes SW0,
SW1, LED0 and their labels. Record your observations in the table; do not
fill the observed column from simulation. Physical verification has not
been performed during project preparation. Reprogram if board power is lost.

## Screenshot submission checklist

- [ ] 1: Verilog source and module name.
- [ ] 2: XDC port names, pins and I/O standards.
- [ ] 3: Actual four-case simulation PASS output.
- [ ] 4: Actual waveform with three signals and time axis.
- [ ] 5: Vivado project sources, top and FPGA part.
- [ ] 6: Completed synthesis and schematic/utilization.
- [ ] 7: Completed implementation and physical pin assignments.
- [ ] 8: Successful bitstream generation and actual file path.
- [ ] 9: Hardware Manager after successful programming.
- [ ] 10-13: Real board photos covering all truth-table rows.

## 30-60 second demonstration speaking script

Use this script only after completing the corresponding steps (about 45-55
seconds at a natural pace). Show the source and simulation briefly, then
keep the switches and LED visible while demonstrating:

> This project implements a two-input AND gate on the Nexys A7-100T FPGA.
> SW0 and SW1 are the inputs, and LED0 is the output. The Verilog uses one
> continuous assignment: LED0 equals SW0 AND SW1. No clock or reset is needed.
> The constraints connect the switches to J15 and L16 and the LED to H17.
> My simulation checks all four input combinations. I then synthesized and
> implemented the design in Vivado, generated the bitstream, and programmed
> the FPGA through the USB PROG port. With both switches off, LED0 is off.
> With only SW1 on, it stays off. With only SW0 on, it stays off. With both
> switches on, LED0 lights. These observations match the AND gate truth table.

If a step has not succeeded, state that honestly and describe its current
status instead of claiming completion.
