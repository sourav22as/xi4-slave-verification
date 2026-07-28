# =============================================================================
# run.do — QuestaSim Compile + Regression + Coverage Script
# AXI4 Slave Verification Project
#
# Usage:
#   Open QuestaSim
#   cd sim
#   do run.do
#
# Project structure:
#   ../rtl/
#   ../tb/
#   ../sim/
# =============================================================================


# ============================================================================
# 1. HEADER
# ============================================================================

echo ""
echo "============================================================"
echo "   AXI4 Slave Verification — Regression Suite"
echo "============================================================"
echo ""


# ============================================================================
# 2. CLEAN WORK LIBRARY
# ============================================================================

echo "Cleaning previous simulation library..."

if {[file exists work]} {
    vdel -lib work -all
}

vlib work

echo "Work library created."
echo ""


# ============================================================================
# 3. CREATE OUTPUT DIRECTORIES
# ============================================================================

echo "Creating output directories..."

file mkdir logs
file mkdir coverage_report
file mkdir coverage_report/ucdb

echo "Output directories ready."
echo ""


# ============================================================================
# 4. COMPILE
#
# axi4_top_tb.sv already includes/instantiates the AXI slave RTL.
# Therefore, only the top-level testbench needs to be compiled here.
# ============================================================================

echo "============================================================"
echo "   COMPILATION"
echo "============================================================"
echo ""

echo "Compiling AXI4 Slave UVM Testbench..."

vlog -sv +incdir+../tb ../tb/axi4_top_tb.sv

echo ""
echo "Compilation PASSED."
echo ""


# ============================================================================
# 5. TEST LIST
# ============================================================================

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


# ============================================================================
# 6. INITIALIZE REGRESSION VARIABLES
# ============================================================================

set pass_count 0
set fail_count 0
set unknown_count 0

set results {}


# ============================================================================
# 7. RUN EACH TEST
# ============================================================================

foreach test $tests {

    echo ""
    echo "============================================================"
    echo " Running Test: $test"
    echo "============================================================"

    # Log file for this test
    set log "logs/${test}.log"

    # UCDB file for this test
    set ucdb "coverage_report/ucdb/${test}.ucdb"


    # ------------------------------------------------------------
    # Run simulation
    # ------------------------------------------------------------

    vsim -c axi_top_tb \
         +UVM_TESTNAME=$test \
         +UVM_VERBOSITY=UVM_MEDIUM \
         -coverage \
         -do "run -all; coverage save -onexit $ucdb; quit -f" \
         -l $log


    # ------------------------------------------------------------
    # Check simulation log
    # ------------------------------------------------------------

    if {[file exists $log]} {

        set fp [open $log r]
        set content [read $fp]
        close $fp


        # --------------------------------------------------------
        # Check for UVM_FATAL or UVM_ERROR
        # --------------------------------------------------------

        if {[string match *UVM_FATAL* $content] ||
            [string match *UVM_ERROR* $content]} {

            echo " >> FAIL: $test"

            incr fail_count

            lappend results \
                [format "  FAIL  %-40s  (see logs/%s.log)" $test $test]

        } else {

            echo " >> PASS: $test"

            incr pass_count

            lappend results \
                [format "  PASS  %-40s" $test]
        }

    } else {

        echo " >> UNKNOWN: Log file missing"

        incr unknown_count

        lappend results \
            [format "  ????  %-40s  (log not found)" $test]
    }

}


# ============================================================================
# 8. MERGE COVERAGE DATABASES
# ============================================================================

echo ""
echo "============================================================"
echo "   MERGING COVERAGE DATABASES"
echo "============================================================"
echo ""

set merged_ucdb "coverage_report/merged.ucdb"

# Remove old merged UCDB if it exists
if {[file exists $merged_ucdb]} {
    file delete -force $merged_ucdb
}


# Build list of generated UCDB files
set ucdb_files {}

foreach test $tests {

    set ucdb "coverage_report/ucdb/${test}.ucdb"

    if {[file exists $ucdb]} {
        lappend ucdb_files $ucdb
    }
}


# Merge all UCDB files
if {[llength $ucdb_files] > 0} {

    echo "Merging [llength $ucdb_files] coverage databases..."

    eval vcover merge -out $merged_ucdb $ucdb_files

    echo ""
    echo "Coverage merge completed."
    echo "Merged UCDB: $merged_ucdb"

} else {

    echo "WARNING: No UCDB files found."
}


# ============================================================================
# 9. GENERATE COVERAGE REPORT
# ============================================================================

echo ""
echo "============================================================"
echo "   GENERATING COVERAGE REPORT"
echo "============================================================"
echo ""


set coverage_txt "coverage_report/coverage_report.txt"


if {[file exists $merged_ucdb]} {

    # Detailed coverage report
    vcover report $merged_ucdb \
        -details \
        -output $coverage_txt


    echo ""
    echo "Coverage report generated:"
    echo "  $coverage_txt"


    # Simple coverage summary
    set coverage_summary "coverage_report/coverage_summary.txt"

    vcover report $merged_ucdb \
        -output $coverage_summary

    echo "Coverage summary generated:"
    echo "  $coverage_summary"

} else {

    echo "WARNING: Merged UCDB not found."
    echo "Coverage report was not generated."
}


# ============================================================================
# 10. REGRESSION SUMMARY
# ============================================================================

set total [expr {$pass_count + $fail_count + $unknown_count}]

echo ""
echo ""
echo "============================================================"
echo "                  REGRESSION SUMMARY"
echo "============================================================"

foreach r $results {
    echo $r
}

echo "------------------------------------------------------------"
echo "  Total Tests : $total"
echo "  Passed      : $pass_count"
echo "  Failed      : $fail_count"
echo "  Unknown     : $unknown_count"
echo "============================================================"


# ============================================================================
# 11. FINAL STATUS
# ============================================================================

if {$fail_count > 0 || $unknown_count > 0} {

    echo ""
    echo "  REGRESSION FAILED"
    echo "  Review logs/ for failing tests."
    echo ""

} else {

    echo ""
    echo "  ALL TESTS PASSED"
    echo ""

}


echo "============================================================"
echo "   AXI4 Slave Verification — Regression Complete"
echo "============================================================"
echo ""