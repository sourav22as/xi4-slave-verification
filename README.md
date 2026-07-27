# AXI4 Slave — RTL Design & UVM Verification

![Language](https://img.shields.io/badge/Language-SystemVerilog-blue)
![Methodology](https://img.shields.io/badge/Methodology-UVM%201.1d-green)
![Simulator](https://img.shields.io/badge/Simulator-QuestaSim%2010.7c-orange)
![Coverage](https://img.shields.io/badge/Functional%20Coverage-100%25-brightgreen)
![Protocol](https://img.shields.io/badge/Protocol-AXI4%20AMBA-red)

---

## Overview

End-to-end RTL design and UVM functional verification of an **AXI4 slave register file** implemented in SystemVerilog. The project covers the complete verification flow — from protocol understanding through RTL implementation, UVM testbench architecture, constrained-random stimulus, scoreboard checking, and functional coverage closure.

---

## Project Highlights

| Feature | Detail |
|---|---|
| Protocol | AXI4 (AMBA) — 5 independent channels |
| DUT | 16 × 32-bit register file slave |
| Burst Types | INCR, FIXED (up to 16 beats) |
| WSTRB | Per-byte write enable (all 7 patterns verified) |
| Error Handling | OKAY / SLVERR — out-of-range address detection |
| Testbench | Full UVM layered TB (agent, driver, monitor, scoreboard, coverage) |
| Test Cases | 11 directed + constrained-random test cases |
| Coverage | 100% functional coverage — 88 bins across 5 covergroups |
| Simulator | Mentor QuestaSim 10.7c |

---

## Repository Structure

```
axi4-slave-verification/
│
├── rtl/
│   └── axi4_slave.sv          # AXI4 slave DUT — 5 FSMs, register file
│
├── tb/
│   ├── tb_defines.sv          # Shared parameters — single source of truth
│   ├── interface.sv           # AXI4 interface with master_cb and monitor_cb
│   ├── package.sv             # UVM package — includes all TB files in order
│   ├── seq_item.sv            # Transaction class (axi_trx)
│   ├── sequencer.sv           # UVM sequencer
│   ├── driver.sv              # Drives all 5 AXI4 channels via master_cb
│   ├── monitor.sv             # Observes all channels via monitor_cb
│   ├── scoreboard.sv          # Shadow ref_reg, write_reg(), compare()
│   ├── coverage.sv            # 5 covergroups — 100% closure
│   ├── agent.sv               # Agent — sequencer + driver + monitor
│   ├── environment.sv         # Env — agent + scoreboard + coverage
│   ├── sequence.sv            # All sequences
│   ├── test.sv                # All test classes
│   └── axi4_top_tb.sv         # Top module — DUT + interface + UVM start
│
├── sim/
│   ├── run.do                 # QuestaSim compile + run all tests
│   └── wave.do                # Waveform setup script
│
├── coverage_report/
│   └── coverage_report.txt    # QuestaSim functional coverage report (100%)
│
├── docs/
│   └── architecture.md        # Detailed testbench architecture notes
│
└── README.md
```

---

## DUT Architecture — AXI4 Slave

### Module Parameters

| Parameter | Default | Description |
|---|---|---|
| `DATA_WIDTH` | 32 | Data bus width in bits |
| `ADDR_WIDTH` | 32 | Address bus width in bits |
| `ID_WIDTH` | 4 | Transaction ID width |
| `NUM_REG` | 16 | Number of 32-bit registers |

### Register Map

| Register | Byte Address | Index |
|---|---|---|
| REG_0 | 0x00 | 0 |
| REG_1 | 0x04 | 1 |
| ... | ... | ... |
| REG_15 | 0x3C | 15 |

### Five Independent FSMs

```
┌─────────┐   ┌─────────────┐   ┌─────────┐
│ AW FSM  │   │   W FSM     │   │ B FSM   │   Write Path
│IDLE→    │   │IDLE→ACTIVE→ │   │IDLE→    │
│ACTIVE   │   │DONE         │   │VALID    │
└─────────┘   └─────────────┘   └─────────┘

┌─────────┐   ┌─────────┐
│ AR FSM  │   │ R FSM   │                    Read Path
│IDLE→    │   │IDLE→    │
│ACTIVE   │   │ACTIVE   │
└─────────┘   └─────────┘
```

### Key RTL Features

- **WSTRB** — per-byte write enable using `for(i) if(wstrb[i]) reg_file[idx][i*8+:8] <= wdata[i*8+:8]`
- **addr_valid()** — checks word alignment (`addr[1:0]==2'b00`) and range (`addr>>2 < NUM_REG`)
- **aw_error_r / ar_error_r** — error flags set at address phase, propagated to B/R response
- **Reset initialization** — all 16 registers initialized to 0 on ARESETn assertion
- **Concurrent R/W** — write and read paths fully independent, can operate simultaneously

---

## UVM Testbench Architecture

```
┌─────────────────────────────────────────────────┐
│                     TEST                        │
│  (11 test classes — one per test scenario)      │
└───────────────────┬─────────────────────────────┘
                    │
┌───────────────────▼─────────────────────────────┐
│                 ENVIRONMENT                     │
│  ┌──────────────────────────┐  ┌─────────────┐  │
│  │          AGENT           │  │ SCOREBOARD  │  │
│  │  ┌────────┐  ┌────────┐  │  │  ref_reg[]  │  │
│  │  │  SEQ   │  │MONITOR │  │  │ write_reg() │  │
│  │  │ UENCER │  │        ├──┼──► compare()  │  │
│  │  └───┬────┘  └────────┘  │  └─────────────┘  │
│  │  ┌───▼────┐              │  ┌─────────────┐  │
│  │  │ DRIVER │              │  │  COVERAGE   │  │
│  │  └───┬────┘              │  │ 5 covergrps │  │
│  └───────┼──────────────────┘  └─────────────┘  │
└──────────┼──────────────────────────────────────┘
           │
┌──────────▼──────────────────────────────────────┐
│         SystemVerilog Interface (axi4_if)        │
│    master_cb (driver)  |  monitor_cb (monitor)  │
└──────────┬──────────────────────────────────────┘
           │
┌──────────▼──────────────────────────────────────┐
│              DUT: axi_slave                     │
│         5 FSMs  |  reg_file[16]                 │
└─────────────────────────────────────────────────┘
```

### Key Design Decisions

**Clocking blocks** — driver uses `master_cb` with `output #1` skew to drive signals before the clock edge. Monitor uses `monitor_cb` with `input #1` skew for correct sampling. Prevents race conditions between driver and DUT.

**Separate wr_trx / rd_trx in monitor** — write path and read path maintain separate transaction objects to prevent state corruption during concurrent AW and AR channel activity.

**indx_cm set on AR event (not queued)** — AR address captured immediately in scoreboard `write()` function to avoid ordering issues between AR and R beats arriving in the read queue.

**`@(posedge ACLK iff master_cb.awready)` in driver** — prevents premature handshake when READY is already high at start of transaction 2+. Critical fix for back-to-back transaction correctness.

---

## Transaction Model (seq_item)

```systemverilog
class axi_trx extends uvm_sequence_item;
    typedef enum {WRITE, READ, WRITE_READ, CONC_WRITE_READ} txn_type_e;
    typedef enum logic [1:0] {FIXED=2'b00, INCR=2'b01, WRAP=2'b10} burst_type;

    rand txn_type_e           txn_type;
    rand logic [ADDR_WIDTH-1:0] awaddr, araddr;
    rand logic [7:0]          awlen, arlen;
    rand logic [2:0]          awsize, arsize;
    rand burst_type           awburst, arburst;
    rand logic [DATA_WIDTH-1:0] wdata [];   // dynamic array — sized to awlen+1
    rand logic [DATA_WIDTH/8-1:0] wstrb []; // dynamic array — sized to awlen+1
endclass
```

### Key Constraints

| Constraint | Description |
|---|---|
| `c_addr_range` | awaddr word-aligned, inside {[0:NUM_REG\*4-1]} |
| `c_addr_overflow` | if INCR: (awaddr>>2)+awlen < NUM_REG |
| `c_data_size` | wdata.size() == awlen+1 |
| `c_wstrb_size` | wstrb.size() == awlen+1 |
| `c_write_strobe` | wstrb[i] inside {1,2,3,4,8,12,15} |

---

## Test Cases

| Test | Sequence | What it Verifies |
|---|---|---|
| `axi_test` | 5× random WRITE_READ INCR | Core burst correctness, random addresses/lengths |
| `axi_test_direct_seq` | All 16 regs, known data (i+10) | Full register file write/readback |
| `axi_test_one_beat` | FIXED, len=0, addr=0x4 | Minimum burst edge case |
| `axi_test_strb` | 9× random WSTRB patterns | All 7 byte-enable patterns |
| `axi_test_error` | addr > 0x3C | BRESP/RRESP=SLVERR for out-of-range |
| `axi_test_boundary_addr` | addr=0x00 and addr=0x3C | First and last register access |
| `axi_test_zero_len` | 6× INCR len=0, random addr | Single-beat INCR across addresses |
| `axi_test_fixed_len` | 6× FIXED random len | FIXED burst multi-beat overwrites |
| `axi_test_max_len` | INCR len=15, FIXED len=15 | Maximum burst length coverage |
| `axi_test_concur_write_read` | 6× CONC_WRITE_READ | Simultaneous R/W channel operation |
| `axi_test_full_cov` | Targeted bin hits | Closes remaining coverage gaps |

---

## Functional Coverage — 100% Closure

```
TOTAL COVERGROUP COVERAGE: 100.00%   COVERGROUP TYPES: 5

cg_write_address   100%   37/37 bins
cg_write_data      100%   10/10 bins
cg_write_response  100%    2/2  bins
cg_read_address    100%   37/37 bins
cg_read_response   100%    2/2  bins
```

### Covergroups

**cg_write_address / cg_read_address** — burst type (FIXED/INCR), burst length (single/short/medium/long/max), address range (first/last/mid/out-of-range), cross burst×length (10 bins), cross length×address (15 bins, ignore_bin for out-of-range)

**cg_write_data** — all 7 WSTRB patterns, data corner cases (zero, all-ones, random)

**cg_write_response / cg_read_response** — OKAY and SLVERR response codes

---

## How to Run

### Prerequisites
- Mentor QuestaSim 10.7c or later
- UVM 1.1d (included with QuestaSim)

### Compile

```bash
cd sim
vlog ../tb/axi4_top_tb.sv
```

### Run Individual Tests

```bash
vsim -c axi_top_tb +UVM_TESTNAME=axi_test              -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_direct_seq   -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_one_beat      -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_strb          -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_error         -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_boundary_addr -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_zero_len      -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_fixed_len     -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_max_len       -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_concur_write_read -do "run -all"
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_full_cov      -do "run -all"
```

### Run All Tests at Once

```bash
cd sim
do run.do
```

### View Waveforms (GUI)

```bash
vsim axi_top_tb +UVM_TESTNAME=axi_test -do wave.do
```

### Generate Coverage Report

```bash
vsim -c axi_top_tb +UVM_TESTNAME=axi_test_full_cov -do "run -all; coverage report -details"
```

---

## AXI4 Protocol Reference

| Channel | Direction | Key Signals |
|---|---|---|
| AW — Write Address | Master→Slave | AWID, AWADDR, AWLEN, AWSIZE, AWBURST, AWVALID, AWREADY |
| W — Write Data | Master→Slave | WDATA, WSTRB, WLAST, WVALID, WREADY |
| B — Write Response | Slave→Master | BID, BRESP, BVALID, BREADY |
| AR — Read Address | Master→Slave | ARID, ARADDR, ARLEN, ARSIZE, ARBURST, ARVALID, ARREADY |
| R — Read Data | Slave→Master | RID, RDATA, RRESP, RLAST, RVALID, RREADY |

**VALID/READY Handshake** — transfer occurs when both VALID and READY are high on the same rising clock edge. VALID cannot be deasserted once asserted until transfer completes.

**4KB Boundary Rule** — a single burst must not cross a 4KB-aligned address boundary. Enforced in testbench via constraint: `(awaddr + (awlen+1)*(1<<awsize) - 1) >> 12 == awaddr >> 12`

---

## Author

**Sourav**
DV Engineer — PRSsemicon Technologies, Bengaluru
B.E. Electronics & Communication — A.J. Institute of Engineering and Technology, Mangalore (2025)
