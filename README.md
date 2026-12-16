# Two-input AND gate on Nexys A7-100T

SW0 and SW1 drive LED0 through `assign led0 = sw0 & sw1;`. There is no
clock, reset, processor, IP block, or board-file dependency.

| sw0 (SW0) | sw1 (SW1) | led0 (LED0) |
| --- | --- | --- |
| 0 | 0 | 0 (OFF) |
| 0 | 1 | 0 (OFF) |
| 1 | 0 | 0 (OFF) |
| 1 | 1 | 1 (ON) |

## Files

- `src/and_gate.v`: synthesizable top module `and_gate`.
- `testbench/and_gate_tb.v`: four self-checking cases and VCD output.
- `constraints/nexys_a7.xdc`: SW0/J15, SW1/L16, LED0/H17; all LVCMOS33.
- `scripts/create_project.tcl`: project creation for `xc7a100tcsg324-1`.
- `scripts/build.tcl`: synthesis, implementation, bitstream and reports.
- `TUTORIAL.md`: lab procedure, screenshots and demonstration script.

## Results actually verified on 2026-12-16

Icarus Verilog 12.0 (development build), vvp and GTKWave were found.
Icarus compilation completed without warnings; simulation exited successfully:

```text
PASS: sw0=0 sw1=0 led0=0 expected=0
PASS: sw0=0 sw1=1 led0=0 expected=0
PASS: sw0=1 sw1=0 led0=0 expected=0
PASS: sw0=1 sw1=1 led0=1 expected=1
PASS: all 4 tests passed
```

The run finished at 40 ns. Actual artifacts are
`build/sim/simulation.log`, `build/sim/and_gate_tb.vvp` and
`build/sim/and_gate_tb.vcd`. GTKWave is installed but its GUI was not opened.
Vivado was not detected on PATH, in the common C:\Xilinx / C:\AMD /
C:\Program Files\AMD / C:\Program Files\Xilinx installation roots, or in
the checked machine uninstall registry entries. Vivado synthesis,
implementation and bitstream generation have **not been run**. No bitstream
has been generated. Board programming and physical behavior are **not verified**.
The Tcl scripts require validation in Vivado. No software was installed.

## Repeat the simulation in Windows PowerShell

```powershell
Set-Location 'C:\Users\aathi\Desktop\fpga-and-gate-tutorial'
New-Item -ItemType Directory -Force -Path build\sim | Out-Null
iverilog -g2012 -Wall -s and_gate_tb -o build\sim\and_gate_tb.vvp src\and_gate.v testbench\and_gate_tb.v
if ($LASTEXITCODE -ne 0) { throw 'Compilation failed' }
Push-Location build\sim
try {
    vvp .\and_gate_tb.vvp 2>&1 | Tee-Object -FilePath simulation.log
    if ($LASTEXITCODE -ne 0) { throw 'Simulation failed' }
} finally { Pop-Location }
gtkwave .\build\sim\and_gate_tb.vcd
```

In GTKWave expand `and_gate_tb`, add `sw0`, `sw1`, `led0` and zoom to fit.
The four input intervals are 0-10, 10-20, 20-30 and 30-40 ns.
Each output is checked at the end of its interval. A mismatch, including X/Z,
prints FAIL and terminates with `$fatal(1, ...)`.

## Vivado commands for Windows PowerShell

Use Vivado with Artix-7 device support and the USB/JTAG cable drivers installed.
If installation is needed, install it yourself or authorize it separately;
this project does not download software. In a PowerShell session with Vivado
on PATH, run these exact commands:

```powershell
Set-Location 'C:\Users\aathi\Desktop\fpga-and-gate-tutorial'
$vivado = (Get-Command vivado.bat -ErrorAction Stop).Source
New-Item -ItemType Directory -Force -Path build | Out-Null
& $vivado -mode batch -source .\scripts\build.tcl -log .\build\vivado_build.log -journal .\build\vivado_build.jou
if ($LASTEXITCODE -ne 0) { throw 'Vivado build failed; inspect build\vivado_build.log' }
```

If Vivado is installed outside PATH, replace the `$vivado` assignment with its
actual path, for example `$vivado = 'C:\Xilinx\Vivado\2024.2\bin\vivado.bat'`
**only if that version and path exist**. Versions and installation folders vary.
Alternatively open Vivado's installed command-prompt shortcut, start PowerShell
there, then run the commands above.

To create the project without building (optional, run once):

```powershell
& $vivado -mode batch -source .\scripts\create_project.tcl -log .\build\vivado_create.log -journal .\build\vivado_create.jou
if ($LASTEXITCODE -ne 0) { throw 'Project creation failed' }
```

The build automatically creates a missing project or reopens an existing one.
It resets its synthesis/implementation runs before building. Creation alone
refuses to overwrite an existing project. Scripts resolve files relative to
their own location, so a working directory containing spaces is supported.

After a **successful future build**:

- Project: `build/vivado/and_gate.xpr`
- Bitstream: `build/vivado/and_gate.runs/impl_1/and_gate.bit`
- Reports: `build/reports/{utilization,io,drc,timing_summary}.rpt`

This is an asynchronous human-operated circuit with no specified propagation
deadline. No clock or I/O timing constraints are invented. Vivado may report
no clocks/unconstrained paths; that is not proof of timing closure. Review DRC
and pin reports and resolve genuine errors; do not suppress pin/voltage DRCs.

To open the project GUI after creation:

```powershell
& $vivado .\build\vivado\and_gate.xpr
```

Vivado Simulator alternative: open the project, select **Run Simulation > Run
Behavioral Simulation**, add the three signals to the waveform, then **Restart**
and **Run All** if necessary. The testbench stops at 40 ns. Check all four PASS
lines in the Tcl console. Its VCD is written in the simulator working directory,
normally `build/vivado/and_gate.sim/sim_1/behav/xsim/and_gate_tb.vcd`.

## Program the board after a successful build

1. With board power off, select USB power with JP3 set to **USB** if powering
   from the programming cable. Connect a USB-A to Micro-B **data cable** from
   the PC to J6, labeled **PROG**. Turn the board's power switch on.
2. Open the Vivado project. Select **Open Hardware Manager > Open Target >
   Auto Connect**. Confirm the detected device is the expected XC7A100T.
3. Right-click the FPGA device and select **Program Device**. Set **Bitstream
   file** to `C:\Users\aathi\Desktop\fpga-and-gate-tutorial\build\vivado\and_gate.runs\impl_1\and_gate.bit`.
   No debug probes file is needed. Click **Program** and wait for success.
4. Set SW0 and SW1 to OFF/OFF, OFF/ON, ON/OFF, ON/ON. LED0 must be OFF, OFF,
   OFF, ON respectively. Identify switches by the board silkscreen; ON is
   logic 1. Other switches are unused.
5. Capture real photos/video and record observations. JTAG programming is
   volatile: reprogram after power-off. No flash programming is required.

If Auto Connect finds no target, check board power, PROG port, data cable,
USB/JTAG cable drivers, and whether another application is using the board.
The JP1 configuration-mode jumper need not be changed for JTAG programming.

## Official references

- [Digilent master constraints](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc)
  confirm the three pins and LVCMOS33 standards used here.
- [Digilent Nexys A7 reference manual](https://digilent.com/reference/_media/reference/programmable-logic/nexys-a7/nexys-a7_rm.pdf)
  describes USB power, J6 PROG and JTAG configuration.
