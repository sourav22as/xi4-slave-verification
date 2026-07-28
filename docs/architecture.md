# AXI4 Slave Verification — Testbench Architecture

---

## Table of Contents

1. [Overview](#overview)
2. [File Compilation Order](#file-compilation-order)
3. [Interface](#interface)
4. [Sequence Item (axi_trx)](#sequence-item-axi_trx)
5. [Driver](#driver)
6. [Monitor](#monitor)
7. [Scoreboard](#scoreboard)
8. [Coverage](#coverage)
9. [Agent](#agent)
10. [Environment](#environment)
11. [Sequences](#sequences)
12. [Tests](#tests)
13. [Top Module](#top-module)
14. [Data Flow](#data-flow)
15. [Key Design Decisions](#key-design-decisions)

---

## Overview

The testbench follows the standard UVM layered architecture. All classes are compiled inside `axi_pkg` and imported into `axi4_top_tb.sv`. The interface passes from the top module to UVM components via `uvm_config_db`.

```
axi4_top_tb.sv
    ├── axi_if (interface — connects DUT to TB)
    ├── axi_slave (DUT)
    └── UVM hierarchy (via run_test())
            └── axi_test
                    └── environment
                            ├── agent
                            │     ├── sequencer
                            │     ├── driver  ──────► axi_if (master_cb)
                            │     └── monitor ◄────── axi_if (monitor_cb)
                            │                 │
                            │                 └──analysis_port──►scoreboard
                            │                                  └──►coverage
                            ├── scoreboard
                            └── coverage
```

---

## File Compilation Order

Inside `package.sv`, files are included in strict dependency order:

```systemverilog
package axi_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    `include "tb_defines.sv"      // 1. parameters first
    `include "seq_item.sv"        // 2. no dependencies
    `include "sequencer.sv"       // 3. depends on seq_item
    `include "sequence.sv"        // 4. depends on seq_item
    `include "driver.sv"          // 5. depends on seq_item
    `include "monitor.sv"         // 6. depends on seq_item
    `include "scoreboard.sv"      // 7. depends on seq_item
    `include "coverage.sv"        // 8. depends on seq_item
    `include "agent.sv"           // 9. depends on driver, monitor, sequencer
    `include "environment.sv"     // 10. depends on agent, scoreboard, coverage
    `include "test.sv"            // 11. depends on environment, sequence
endpackage
```

**Why this order matters:** SystemVerilog class declarations must appear before they are referenced. If `agent.sv` is included before `driver.sv`, the compiler sees `driver drv` but doesn't know what `driver` is yet — causing "Invalid type" errors.

---

## Interface

**File:** `tb/interface.sv`

```
axi_if
├── All 30+ AXI4 signals (logic declarations)
├── master_cb (clocking block)
│   ├── output #1 — driver drives signals 1ns before clock edge
│   └── input  #1 — driver samples signals 1ns after clock edge
├── monitor_cb (clocking block)
│   └── input  #1 — monitor samples signals 1ns after clock edge
└── modports
    ├── MASTER  (clocking master_cb)
    ├── MONITOR (clocking monitor_cb)
    └── SLAVE   (direct signal access for DUT)
```

**Clocking block purpose:** Without clocking blocks, the driver could drive signals at the same simulation timestep as the DUT samples them, causing race conditions. The `output #1` skew ensures driver-driven values are stable before the rising edge. The `input #1` skew ensures the monitor samples after the DUT has settled.

**Why `virtual axi_if` not `axi_if.MASTER`:** UVM classes use `virtual axi_if` (a pointer to the interface instance) rather than modport-typed virtual interfaces, because virtual interfaces are declared in the class body. Clocking blocks are accessed as `vif.master_cb.signal` and `vif.monitor_cb.signal`.

---

## Sequence Item (axi_trx)

**File:** `tb/seq_item.sv`

Represents one complete AXI4 burst transaction at the abstract level. The driver decomposes one seq_item into multiple clock-cycle handshake sequences across 5 channels.

### Key Fields

```
Write path:  awaddr, awid, awlen, awsize, awburst, wdata[], wstrb[], bresp
Read path:   araddr, arid, arlen, arsize, arburst, rdata[], r_data, rresp
Common:      txn_type (WRITE/READ/WRITE_READ/CONC_WRITE_READ)
Monitor:     w_data, w_strb (single-beat fields — monitor uses these)
```

### Why dynamic arrays for wdata/wstrb?

Burst length varies transaction to transaction (awlen 0–15). Fixed-size arrays would waste memory for short bursts or be undersized for long ones. Dynamic arrays are sized by the constraint `wdata.size() == awlen+1` during randomization.

### Why single-beat w_data/w_strb fields?

The monitor creates a new transaction object per channel event. It cannot accumulate an entire burst's data beats into the dynamic array (which would require knowing awlen in advance and managing array indexing across multiple clock events). Instead, the monitor uses `w_data` and `w_strb` as single-beat capture fields — one per W channel event. The scoreboard uses these single fields for reference model updates.

---

## Driver

**File:** `tb/driver.sv`

The driver translates abstract `axi_trx` objects into pin-level AXI4 signal sequences.

### Build Phase

```systemverilog
uvm_config_db #(virtual axi_if)::get(this, "", "vif", vif)
```

Retrieves the virtual interface handle set by tb_top. Fatal if not found.

### Run Phase

```systemverilog
forever begin
    seq_item_port.get_next_item(req);
    case(req.txn_type)
        WRITE:           drive_write(req);
        READ:            drive_read(req);
        WRITE_READ:      drive_write(req); drive_read(req);
        CONC_WRITE_READ: fork drive_write(req); drive_read(req); join
    endcase
    seq_item_port.item_done();
end
```

### Write Path

```
1. @(vif.master_cb) — align to clock
2. Drive AW channel: awid, awaddr, awlen, awsize, awburst, awvalid=1
3. @(posedge ACLK iff master_cb.awready) — wait for handshake
4. Deassert awvalid
5. For each beat (0 to awlen):
   a. Drive wdata[i], wstrb[i], wlast=(i==awlen), wvalid=1
   b. @(posedge ACLK iff master_cb.wready) — wait for beat acceptance
6. Deassert wvalid, wlast
7. Assert bready=1
8. @(posedge ACLK iff master_cb.bvalid) — wait for response
9. Check bresp — uvm_error if not OKAY (unless error test)
10. Deassert bready
```

### Read Path

```
1. @(vif.master_cb) — align to clock
2. Drive AR channel: arid, araddr, arlen, arsize, arburst, arvalid=1
3. @(posedge ACLK iff master_cb.arready) — wait for handshake
4. Deassert arvalid
5. Assert rready=1
6. For each beat (0 to arlen):
   a. @(posedge ACLK iff master_cb.rvalid) — wait for valid data
   b. Capture rdata, rresp
   c. Check rresp — uvm_error if not OKAY
   d. Check rlast on last beat — uvm_error if not asserted
7. Deassert rready
```

### Critical Bug Fix — `@(posedge ACLK iff ready)` vs `wait(ready)`

Using `wait(awready==1)` caused a bug from transaction 2 onwards. Since the slave returns to IDLE and reasserts awready after transaction 1 completes, awready is already high when transaction 2 starts. `wait(awready)` fires immediately — before `awaddr` has been driven through the clocking block's `#1` output skew. The slave latches a stale (zero) address.

`@(posedge ACLK iff master_cb.awready)` only fires on a clock edge where awready is high — guaranteeing awaddr has been stable for at least one full clock period before the handshake is recognized.

---

## Monitor

**File:** `tb/monitor.sv`

Passively observes all 5 AXI4 channels and sends completed transactions to the analysis port for the scoreboard and coverage.

### Key Design — Two Persistent Objects

```systemverilog
axi_trx wr_trx;   // accumulates AW → W → B events
axi_trx rd_trx;   // accumulates AR → R events
```

**Why two objects?** Write and read channels are independent in AXI4. An AR handshake can occur while a W beat is still in progress. If a single shared `trx` object were used, the AR event would overwrite fields still needed by the W path. Separate objects prevent this cross-contamination.

### Event Flow

```
AW handshake fires:
    wr_trx = new()
    wr_trx.awvalid = 1
    wr_trx.awaddr  = vif.monitor_cb.awaddr
    wr_trx.awlen   = vif.monitor_cb.awlen
    ... capture all AW fields

W beat fires (wvalid && wready):
    wr_trx.w_data = vif.monitor_cb.wdata
    wr_trx.w_strb = vif.monitor_cb.wstrb
    wr_trx.wlast  = vif.monitor_cb.wlast
    mon_scb.write(wr_trx)   ← send to scoreboard per beat

B handshake fires:
    wr_trx.bresp = vif.monitor_cb.bresp
    mon_scb.write(wr_trx)   ← send final write transaction

AR handshake fires:
    rd_trx = new()
    rd_trx.awvalid = 0      ← flag: this is a read
    rd_trx.araddr  = vif.monitor_cb.araddr
    ... capture all AR fields
    mon_scb.write(rd_trx)   ← send AR info immediately

R beat fires (rvalid && rready):
    rd_trx.r_data = vif.monitor_cb.rdata
    rd_trx.rresp  = vif.monitor_cb.rresp
    rd_trx.rlast  = vif.monitor_cb.rlast
    mon_scb.write(rd_trx)   ← send R beat
```

---

## Scoreboard

**File:** `tb/scoreboard.sv`

Maintains a shadow copy of the DUT's register file (`ref_reg[16]`) and compares read data against expected values.

### Reference Model

```
ref_reg[0:NUM_REG-1]   — initialized to 0 in build_phase
indx                   — current write register index
indx_cm                — current read compare index
count_len              — beat counter within current burst
trx_sc                 — latched AW transaction (address, len, burst type)
```

### write() Function — called by analysis port on every monitor transaction

```
if awvalid && awready:
    latch trx_sc = trx (save AW info for subsequent W beats)

if wvalid && wready:
    call write_reg(trx) — update ref_reg

if arvalid && arready:
    indx_cm = int'(trx.araddr >> 2)   ← set immediately, not queued

if rvalid && rready:
    push to read_data_q               ← queue for comparison
```

### write_reg() — updates reference model

```
on first beat (count_len==0):
    addr_curt = trx_sc.awaddr
    indx = int'(addr_curt >> 2)

for each byte i:
    if(trx.w_strb[i]) ref_reg[indx][i*8+:8] = trx.w_data[i*8+:8]

if count_len == trx_sc.awlen: reset count_len=0
else: count_len++, if INCR: indx++
```

### compare() — checks read data

```
if ref_reg[indx_cm] === trx.r_data:
    uvm_info DATA MATCHED
else:
    uvm_error DATA MISMATCH
indx_cm++
```

### Why indx_cm is set immediately on AR (not queued with R beats)

If both AR and R events go into `read_data_q`, ordering is not guaranteed — an R beat could be processed before the AR that set the starting address. Setting `indx_cm` immediately in `write()` when AR fires ensures it is always correct before the first R beat arrives in the queue.

---

## Coverage

**File:** `tb/coverage.sv`

Extends `uvm_subscriber` — has a built-in `analysis_export` so it connects directly to the monitor's `mon_scb` analysis port without any monitor changes.

### Connection in Environment

```systemverilog
agn.mon.mon_scb.connect(scb.sb_mon);          // scoreboard
agn.mon.mon_scb.connect(cov.analysis_export); // coverage
```

One analysis port broadcasts the same transaction to both subscribers simultaneously.

### Covergroups

```
cg_write_address  — awburst, awlen, awaddr, awsize, cross burst×len, cross len×addr
cg_write_data     — wstrb (7 patterns), wdata corner cases
cg_write_response — bresp (OKAY/SLVERR)
cg_read_address   — arburst, arlen, araddr, arsize, cross burst×len, cross len×addr
cg_read_response  — rresp (OKAY/SLVERR)
```

### ignore_bin usage

```systemverilog
cx_addr_len: cross cp_awlen, cp_awaddr {
    ignore_bins addr_exclude = binsof(cp_awaddr.out_range);
}
```

Out-of-range addresses with valid burst lengths are excluded from the cross because for INCR bursts, the addr_overflow constraint prevents them from co-occurring with non-zero lengths. Without ignore_bin, these bins would be impossible to hit and would block coverage closure at 100%.

---

## Agent

**File:** `tb/agent.sv`

Standard UVM active agent containing sequencer, driver, and monitor.

```systemverilog
class agent extends uvm_agent;
    axi_sequencer sqr;
    driver        drv;
    monitor       mon;

    // connect_phase
    drv.seq_item_port.connect(sqr.seq_item_export);
endclass
```

The TLM connection `seq_item_port → seq_item_export` is the path through which sequence items flow from sequencer to driver.

---

## Environment

**File:** `tb/environment.sv`

```systemverilog
class environment extends uvm_env;
    agent       agn;
    scoreboard  scb;
    axi4_coverage cov;

    // connect_phase
    agn.mon.mon_scb.connect(scb.sb_mon);
    agn.mon.mon_scb.connect(cov.analysis_export);
endclass
```

The environment is the top-level UVM component that owns all verification components and establishes all TLM connections.

---

## Sequences

**File:** `tb/sequence.sv`

| Sequence | Purpose |
|---|---|
| `axi_sequence` | 5× random WRITE_READ INCR — core regression |
| `axi_sequence_direct` | Known data (i+10) to all 16 regs |
| `axi_sequence_one_beat` | FIXED, len=0, single register |
| `axi_sequence_strb` | 9× random WSTRB — all patterns |
| `axi_sequence_error` | Out-of-range addr → SLVERR |
| `axi_sequence_boundary_addr` | First (0x00) and last (0x3C) register |
| `axi_sequence_zero_len` | 6× INCR len=0, random addresses |
| `axi_sequence_fixed_len` | 6× FIXED random length |
| `axi_sequence_max_len` | INCR len=15 and FIXED len=15 |
| `axi_sequence_concur_write_read` | Concurrent write+read (fork) |
| `axi_sequence_full_cov` | Targeted — closes remaining coverage bins |

### Sequence Item Usage Pattern

```systemverilog
// Correct pattern
trx = axi_trx::type_id::create("trx");
start_item(trx);
if(!trx.randomize() with { ... })
    `uvm_fatal("RAND", "failed")
// post-randomize overrides AFTER the if, not inside
for(int i = 0; i <= trx.awlen; i++)
    trx.wstrb[i] = 4'b1111;
finish_item(trx);
```

**Never put `uvm_fatal` inside an if block that also has other statements** — without `begin/end`, only the immediately following statement belongs to the if. `uvm_fatal` placed after a `for` loop will execute unconditionally.

---

## Tests

**File:** `tb/test.sv`

All tests extend the base `test` class which creates the environment in `build_phase`.

```systemverilog
class test extends uvm_test;
    environment env;
    function void build_phase(uvm_phase phase);
        env = environment::type_id::create("env", this);
    endfunction
endclass
```

Each test creates its specific sequence and starts it on the sequencer:

```systemverilog
class axi_test extends test;
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        seq = axi_sequence::type_id::create("seq");
        seq.start(env.agn.sqr);
        #100ns;
        phase.drop_objection(this);
    endtask
endclass
```

---

## Top Module

**File:** `tb/axi4_top_tb.sv`

```systemverilog
module axi4_top_tb;
    // Clock and reset generation
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    initial begin
        rst_n = 0;
        repeat(RESET_CYCLES) @(posedge clk);
        rst_n = 1;
    end

    // Interface instantiation
    axi4_if intf(.ACLK(clk), .ARESETn(rst_n));

    // DUT instantiation — connects to interface signals directly
    axi_slave #(...) dut (.ACLK(intf.ACLK), .awaddr(intf.awaddr), ...);

    // Pass interface to UVM via config_db
    initial begin
        uvm_config_db #(virtual axi_if)::set(null, "*", "vif", intf);
        run_test();
    end

    // Watchdog
    initial begin
        #1_000_000;
        `uvm_fatal("TIMEOUT", "Simulation exceeded timeout")
    end
endmodule
```

**Why `set` and `run_test()` in the same initial block?** Placing them in separate `initial` blocks creates a non-deterministic ordering — `run_test()` might start before `set()` completes, causing the driver/monitor's `get()` call to fail. Same block guarantees `set()` executes before UVM phases begin.

---

## Data Flow

Complete path of one WRITE_READ transaction:

```
1. Test raises objection, creates axi_sequence, calls seq.start(sqr)

2. Sequence body():
   - creates axi_trx
   - start_item(trx)  ← requests slot from sequencer, blocks until driver ready
   - randomize() with constraints
   - finish_item(trx) ← sends item to driver

3. Sequencer receives item, forwards to driver via TLM port

4. Driver write path:
   - drives AWID, AWADDR, AWLEN, AWSIZE, AWBURST, AWVALID=1
   - waits @(posedge ACLK iff master_cb.awready)
   - for each beat: drives WDATA, WSTRB, WLAST, WVALID=1
   - waits @(posedge ACLK iff master_cb.wready) per beat
   - asserts BREADY, waits for BVALID

5. DUT processes:
   - AW FSM: IDLE→ACTIVE on handshake, latches address
   - W FSM: IDLE→ACTIVE when AW_ACTIVE, writes reg_file with WSTRB
   - B FSM: IDLE→VALID after W_DONE, drives BRESP=OKAY

6. Driver read path:
   - drives ARADDR, ARLEN, ARVALID=1
   - waits @(posedge ACLK iff master_cb.arready)
   - asserts RREADY=1
   - waits for each RVALID beat, captures RDATA

7. DUT read path:
   - AR FSM: IDLE→ACTIVE, latches address
   - R FSM: IDLE→ACTIVE, drives RDATA per beat, RLAST on last beat

8. Monitor observes:
   - AW event → wr_trx.awaddr captured, mon_scb.write(wr_trx)
   - W beat  → wr_trx.w_data/w_strb captured, mon_scb.write(wr_trx)
   - B event → wr_trx.bresp captured, mon_scb.write(wr_trx)
   - AR event→ rd_trx.araddr captured, mon_scb.write(rd_trx) ← indx_cm set
   - R beat  → rd_trx.r_data captured, mon_scb.write(rd_trx)

9. Scoreboard write():
   - AW: latch trx_sc
   - W:  write_reg() updates ref_reg with WSTRB mask
   - AR: indx_cm = araddr>>2 immediately
   - R:  push to read_data_q

10. Scoreboard run_phase():
    - pops read_data_q
    - compare() checks ref_reg[indx_cm] === r_data
    - prints PASS or FAIL, increments indx_cm

11. Coverage write():
    - samples all covergroups based on which channel handshake fired

12. Sequence completes, test drops objection, report_phase prints summary
```

---

## Key Design Decisions

### 1. Clocking block output skew prevents back-to-back transaction bug
Without `output #1`, the driver's signal assignments land at the same timestep as the clock edge. When transaction 2 starts with the slave already asserting READY, the handshake fires before the new address propagates — slave latches address=0 for every transaction after the first.

### 2. Five separate FSMs enable true concurrent R/W
A single FSM cannot be in two states simultaneously. Five independent FSMs allow the slave to process an AW handshake on the same clock cycle as an AR handshake — correctly modeling AXI4's independent channel behavior.

### 3. aw_error_r/ar_error_r set at address phase, propagated to data phase
The address is only available on the AW/AR channel. By the time W beats arrive, AWADDR is no longer driven on the interface. The error flag latched at address phase is used throughout the data phase to generate SLVERR on B/R channels without re-checking the address each beat.

### 4. Pre-fetch rdata inside if(rvalid && rready) for INCR
Because `rdata <= reg_file[r_addr_cur]` uses non-blocking assignment, it reflects the current address on the CURRENT cycle but is visible next cycle. For INCR bursts, the address increments in the same cycle as the transfer. Pre-fetching `reg_file[(r_addr_cur + increment)]` inside the handshake block ensures beat N+1's data is ready when cycle N+1 arrives.

### 5. ignore_bin on out_range×length cross
The addr_overflow constraint prevents INCR bursts from having out-of-range start addresses with non-zero lengths. This makes certain cross bins mathematically impossible. ignore_bin prevents them from blocking 100% coverage closure.
