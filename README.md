# PN Sequence Generator — ASIC Design
### RTL-to-GDSII Flow using OpenLane & SkyWater Sky130 PDK

![PDK](https://img.shields.io/badge/PDK-SkyWater%20Sky130-blue)
![Flow](https://img.shields.io/badge/Flow-OpenLane%20v1-green)
![HDL](https://img.shields.io/badge/HDL-Verilog-orange)
![Status](https://img.shields.io/badge/Status-GDS%20Generated-brightgreen)
![Timing](https://img.shields.io/badge/Timing-Closed%20@%20100MHz-success)
![DRC](https://img.shields.io/badge/DRC-0%20Violations-success)
![LVS](https://img.shields.io/badge/LVS-MATCH-success)

---

## Overview

This repository contains the complete RTL-to-GDSII ASIC implementation of a **Pseudo-Noise (PN) Sequence Generator** — a maximal-length 10-bit Linear Feedback Shift Register (LFSR) — implemented as part of the **EC23611 Digital VLSI Design Laboratory** at **College of Engineering, Guindy, Anna University**.

The design was taken through the full physical design flow using the **OpenLane** open-source EDA framework and the **SkyWater Sky130 130nm CMOS PDK**, producing a tape-out-ready GDSII layout file.

---

## Team

| Name | Roll Number |
|---|---|
| Muthushankar | 2023105044 |
| Ragul S | 2023105041 |
| Divyadharshini | 2023105042 |
| Pravinbaala | 2023105043 |

---

## Design Specifications

| Parameter | Value |
|---|---|
| Architecture | 10-bit Maximal-Length LFSR |
| Feedback Polynomial | x¹⁰ + x³ + 1 (taps: bit 9, bit 2) |
| Sequence Length | 2¹⁰ − 1 = 1023 bits |
| Clock Frequency Target | 100 MHz (10 ns period) |
| Technology Node | SkyWater Sky130 (130 nm CMOS) |
| Standard Cell Library | sky130_fd_sc_hd |
| Total Standard Cells | 22 cells |
| Die Area | ~5298.5 µm² |
| Core Area | ~3078.0 µm² |
| Core Utilisation | ~58% |
| Total Power (estimated) | ~12.8 µW @ 100 MHz |

---

## RTL Design

The PN sequence generator is implemented as a 10-bit LFSR with XOR feedback taps at positions 9 and 2, using the primitive polynomial x¹⁰ + x³ + 1.

```verilog
module pn_seq_generator (
    input  clk,
    input  reset,
    output reg pn_out
);
    reg  [9:0] lfsr;
    wire       feedback;

    assign feedback = lfsr[9] ^ lfsr[2];

    always @(posedge clk or posedge reset) begin
        if (reset) lfsr <= 10'b0000000001;   // non-zero seed
        else       lfsr <= {lfsr[8:0], feedback};
    end

    always @(*) pn_out = lfsr[9];   // output MSB
endmodule
```

---

## ASIC Design Flow

The full OpenLane flow was executed interactively inside the Docker container:

```bash
# Mount OpenLane environment
cd ~/OpenLane && make mount

# Start interactive flow
./flow.tcl -design pn_seq_generator -tag RUN_001 -interactive

# Execute each stage
package require openlane
prep          -design pn_seq_generator
run_synthesis
run_floorplan
run_placement
run_cts
run_routing
run_magic
run_magic_spice_export
run_lvs
run_magic_drc
run_antenna_check
```

### Flow Stages Summary

| Stage | Tool | Status |
|---|---|---|
| RTL Simulation | GTKWave / Iverilog | ✅ Passed |
| Synthesis | Yosys | ✅ 22 cells mapped |
| Floorplanning + PDN | OpenROAD | ✅ Core: 55×55 µm |
| Placement | RePlAce + OpenDP | ✅ Density: 0.53 |
| Clock Tree Synthesis | TritonCTS | ✅ 6 buffers inserted |
| Routing | FastRoute + TritonRoute | ✅ 0 DRC violations |
| GDSII Generation | Magic VLSI | ✅ ~2.1 MB GDS file |
| SPICE Extraction | Magic | ✅ Parasitics extracted |
| LVS | Netgen | ✅ MATCH — 0 errors |
| DRC | Magic + KLayout | ✅ 0 violations |

---

## Timing Analysis

Static Timing Analysis (STA) was performed using **OpenROAD's OpenSTA** at the Typical process corner.

| Check | Worst Slack | Critical Path | Status |
|---|---|---|---|
| Setup (max delay) | +6.85 ns | `_32_` (lfsr[9]) → `pn_out` | ✅ MET |
| Hold (min delay) | +0.59 ns | `_27_` (lfsr[4]) → `_28_` (lfsr[5]) | ✅ MET |
| TNS | 0.00 ps | — | ✅ CLEAN |

> The design can operate up to approximately **317 MHz** based on the available setup slack.

---

## Power Estimation

| Parameter | Value |
|---|---|
| Dynamic Power (100 MHz, 50% toggle) | ~12.0 µW |
| Static Leakage Power | ~0.8 µW |
| **Total Power** | **~12.8 µW** |

---

## Repository Structure

```
pn_seq_generator/
├── src/
│   └── pn_seq_generator.v          # RTL source (Verilog)
├── tb/
│   └── pn_seq_generator_tb.v       # Testbench
├── config.json                      # OpenLane configuration
├── runs/
│   └── RUN_001/
│       ├── results/
│       │   ├── synthesis/           # Gate-level netlist
│       │   ├── floorplan/           # DEF + PDN
│       │   ├── placement/           # Placement DEF
│       │   ├── cts/                 # Post-CTS DEF
│       │   ├── routing/             # Post-routing DEF + SPEF
│       │   └── magic/               # GDS, MAG, LEF, SPICE
│       ├── reports/                 # Timing, area, DRC, LVS reports
│       └── logs/                    # Per-stage tool logs
└── README.md
```

---

## OpenLane Configuration

```json
{
  "DESIGN_NAME": "pn_seq_generator",
  "VERILOG_FILES": "dir::src/pn_seq_generator.v",
  "CLOCK_PORT": "clk",
  "CLOCK_NET": "clk",
  "CLOCK_PERIOD": 10.0,
  "FP_CORE_UTIL": 45,
  "FP_ASPECT_RATIO": 1,
  "FP_IO_MODE": 1,
  "PL_TARGET_DENSITY": 0.55,
  "PL_RESIZER_TIMING_OPTIMIZATIONS": 1,
  "PL_RESIZER_DESIGN_OPTIMIZATIONS": 1,
  "SYNTH_STRATEGY": "DELAY 0",
  "SYNTH_BUFFERING": 1,
  "ROUTING_CORES": 4,
  "DIODE_INSERTION_STRATEGY": 3
}
```

---

## Known Issues & Resolutions

| Issue | Root Cause | Fix Applied |
|---|---|---|
| `[ERROR PDN-0081]` Power strap pitch too small | `FP_CORE_UTIL` set to 50% — insufficient space for power stripes | Reduced `FP_CORE_UTIL` from 50 → 30 |

---

## System Requirements

| Component | Requirement |
|---|---|
| OS | Ubuntu 22.04 / 24.04 LTS (64-bit) |
| RAM | Minimum 8 GB (16 GB recommended) |
| Storage | Minimum 50 GB free |
| CPU | x86_64, 4+ cores |
| Docker | Engine 24.x or later |
| Python | 3.8+ |

---

## How to Reproduce

```bash
# 1. Clone OpenLane
git clone https://github.com/The-OpenROAD-Project/OpenLane.git
cd OpenLane
make   # pulls Docker image (~5 GB)

# 2. Copy design files
cp -r /path/to/pn_seq_generator designs/

# 3. Mount and run
make mount
./flow.tcl -design pn_seq_generator -tag RUN_001 -interactive
```

---

## References

- [OpenLane Documentation](https://openlane.readthedocs.io)
- [SkyWater Sky130 PDK](https://skywater-pdk.readthedocs.io)
- [OpenROAD Project](https://theopenroadproject.org)
- [Yosys Open Synthesis Suite](https://yosyshq.net/yosys)
- [Magic VLSI Layout Tool](http://opencircuitdesign.com/magic)
- [KLayout](https://www.klayout.de)
- Weste & Harris, *CMOS VLSI Design*, 4th Ed., Addison-Wesley, 2011
- Proakis & Salehi, *Digital Communications*, 5th Ed., McGraw-Hill, 2008

---

## License

This project was submitted as an academic laboratory report under **EC23611 – Digital VLSI Design Laboratory**, College of Engineering Guindy, Anna University. All design files are open for educational reference.
# PN-Sequence-Generator
