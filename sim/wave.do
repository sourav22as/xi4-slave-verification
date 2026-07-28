# =============================================================================
# wave.do — QuestaSim Waveform Setup Script
# AXI4 Slave Verification Project
#
# Usage:
#   vsim axi_top_tb +UVM_TESTNAME=axi_test -do wave.do
#
# Or after vsim is already open:
#   do wave.do
# =============================================================================

# Log everything
log -r /*

# Clear existing waves
delete wave *

# Clock & Reset
add wave -divider "CLOCK AND RESET"
add wave -color cyan   -label "ACLK"    sim:/axi_top_tb/intf/ACLK
add wave -color red    -label "ARESETn" sim:/axi_top_tb/intf/ARESETn

# Write Address Channel AW
add wave -divider "AW - Write Address Channel"
add wave -color gold   -label "AWVALID"  sim:/axi_top_tb/intf/awvalid
add wave -color gold   -label "AWREADY"  sim:/axi_top_tb/intf/awready
add wave -color white  -label "AWID"     sim:/axi_top_tb/intf/awid
add wave -color white  -label "AWADDR"   -radix hex      sim:/axi_top_tb/intf/awaddr
add wave -color white  -label "AWLEN"    -radix unsigned sim:/axi_top_tb/intf/awlen
add wave -color white  -label "AWSIZE"   -radix unsigned sim:/axi_top_tb/intf/awsize
add wave -color white  -label "AWBURST"  sim:/axi_top_tb/intf/awburst

# Write Data Channel W
add wave -divider "W - Write Data Channel"
add wave -color gold   -label "WVALID"  sim:/axi_top_tb/intf/wvalid
add wave -color gold   -label "WREADY"  sim:/axi_top_tb/intf/wready
add wave -color white  -label "WDATA"   -radix hex    sim:/axi_top_tb/intf/wdata
add wave -color white  -label "WSTRB"   -radix binary sim:/axi_top_tb/intf/wstrb
add wave -color orange -label "WLAST"   sim:/axi_top_tb/intf/wlast

# Write Response Channel B
add wave -divider "B - Write Response Channel"
add wave -color gold   -label "BVALID"  sim:/axi_top_tb/intf/bvalid
add wave -color gold   -label "BREADY"  sim:/axi_top_tb/intf/bready
add wave -color white  -label "BID"     sim:/axi_top_tb/intf/bid
add wave -color green  -label "BRESP"   sim:/axi_top_tb/intf/bresp

# Read Address Channel AR
add wave -divider "AR - Read Address Channel"
add wave -color gold   -label "ARVALID"  sim:/axi_top_tb/intf/arvalid
add wave -color gold   -label "ARREADY"  sim:/axi_top_tb/intf/arready
add wave -color white  -label "ARID"     sim:/axi_top_tb/intf/arid
add wave -color white  -label "ARADDR"   -radix hex      sim:/axi_top_tb/intf/araddr
add wave -color white  -label "ARLEN"    -radix unsigned sim:/axi_top_tb/intf/arlen
add wave -color white  -label "ARSIZE"   -radix unsigned sim:/axi_top_tb/intf/arsize
add wave -color white  -label "ARBURST"  sim:/axi_top_tb/intf/arburst

# Read Data Channel R
add wave -divider "R - Read Data Channel"
add wave -color gold   -label "RVALID"  sim:/axi_top_tb/intf/rvalid
add wave -color gold   -label "RREADY"  sim:/axi_top_tb/intf/rready
add wave -color white  -label "RID"     sim:/axi_top_tb/intf/rid
add wave -color white  -label "RDATA"   -radix hex sim:/axi_top_tb/intf/rdata
add wave -color green  -label "RRESP"   sim:/axi_top_tb/intf/rresp
add wave -color orange -label "RLAST"   sim:/axi_top_tb/intf/rlast

# DUT FSM States
add wave -divider "DUT FSM STATES"
add wave -color magenta -label "AW_STATE" sim:/axi_top_tb/dut/aw_state
add wave -color magenta -label "W_STATE"  sim:/axi_top_tb/dut/w_state
add wave -color magenta -label "B_STATE"  sim:/axi_top_tb/dut/b_state
add wave -color magenta -label "AR_STATE" sim:/axi_top_tb/dut/ar_state
add wave -color magenta -label "R_STATE"  sim:/axi_top_tb/dut/r_state

# DUT Write Path Internals
add wave -divider "DUT Write Path Internals"
add wave -color cyan -label "AW_ADDR"      -radix hex      sim:/axi_top_tb/dut/aw_addr
add wave -color cyan -label "AW_LEN"       -radix unsigned sim:/axi_top_tb/dut/aw_len
add wave -color cyan -label "AW_BURST"     sim:/axi_top_tb/dut/aw_burst
add wave -color cyan -label "AW_ERROR_R"   sim:/axi_top_tb/dut/aw_error_r
add wave -color cyan -label "W_ADDR_CUR"   -radix hex      sim:/axi_top_tb/dut/w_addr_cur
add wave -color cyan -label "W_BEAT_COUNT" -radix unsigned sim:/axi_top_tb/dut/w_beat_count

# DUT Read Path Internals
add wave -divider "DUT Read Path Internals"
add wave -color lime -label "AR_ADDR"      -radix hex      sim:/axi_top_tb/dut/ar_addr
add wave -color lime -label "AR_LEN"       -radix unsigned sim:/axi_top_tb/dut/ar_len
add wave -color lime -label "AR_BURST"     sim:/axi_top_tb/dut/ar_burst
add wave -color lime -label "AR_ERROR_R"   sim:/axi_top_tb/dut/ar_error_r
add wave -color lime -label "R_ADDR_CUR"   -radix hex      sim:/axi_top_tb/dut/r_addr_cur
add wave -color lime -label "R_BEAT_COUNT" -radix unsigned sim:/axi_top_tb/dut/r_beat_count

# Register File
add wave -divider "REGISTER FILE"
add wave -color gold -label "REG_FILE" -radix hex sim:/axi_top_tb/dut/reg_file

# Wave window formatting
configure wave -namecolwidth  220
configure wave -valuecolwidth 160
configure wave -justifyvalue  left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridperiod 10
configure wave -timelineunits ns

# Fit all in view and run
wave zoom full
run -all