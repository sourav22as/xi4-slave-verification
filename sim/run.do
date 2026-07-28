# =============================================================================
# run.do — QuestaSim Compile + Regression Script
# AXI4 Slave Verification Project
#
# Usage (from QuestaSim transcript):
#   cd sim
#   do run.do
# =============================================================================

echo ""
echo "============================================================"
echo "   AXI4 Slave Verification — Regression Suite"
echo "============================================================"

# Clean and recreate work library
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# Create log directory
file mkdir logs

# Compile
echo ""
echo "Compiling..."
vlog -sv +incdir+../tb ../tb/axi4_top_tb.sv
echo "Compilation PASSED."
echo ""

# Test list
set tests {
    axi_test
    axi_test_direct_seq
    axi_test_one_beat
    axi_test_strb
    axi_test_error
    axi_test_boundary_addr
    axi_test_zero_len
    axi_test_fixed_len
    axi_test_max_len
    axi_test_concur_write_read
    axi_test_full_cov
}

set pass_count 0
set fail_count 0
set results {}

# Run each test
foreach test $tests {
    echo "------------------------------------------------------------"
    echo " Running: $test"
    echo "------------------------------------------------------------"

    set log "logs/${test}.log"

    vsim -c axi_top_tb \
         +UVM_TESTNAME=$test \
         +UVM_VERBOSITY=UVM_NONE \
         -do "run -all; quit -f" \
         -l $log

    if {[file exists $log]} {
        set fp [open $log r]
        set content [read $fp]
        close $fp

        if {[string match *UVM_FATAL* $content] || [string match *UVM_ERROR* $content]} {
            echo " >> FAIL"
            incr fail_count
            lappend results [format "  FAIL  %-40s  (see logs/%s.log)" $test $test]
        } else {
            echo " >> PASS"
            incr pass_count
            lappend results [format "  PASS  %s" $test]
        }
    } else {
        echo " >> UNKNOWN (log missing)"
        lappend results [format "  ????  %s  (log not found)" $test]
    }

    echo ""
}

# Summary
set total [expr {$pass_count + $fail_count}]

echo "============================================================"
echo "                  REGRESSION SUMMARY"
echo "============================================================"
foreach r $results { echo $r }
echo "------------------------------------------------------------"
echo "  Passed  : $pass_count / $total"
echo "  Failed  : $fail_count / $total"
echo "============================================================"

if {$fail_count > 0} {
    echo ""
    echo "  REGRESSION FAILED — review logs/ for failing tests"
    echo ""
} else {
    echo ""
    echo "  ALL TESTS PASSED"
    echo ""
}