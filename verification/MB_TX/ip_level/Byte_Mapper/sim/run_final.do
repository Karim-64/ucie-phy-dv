# ---------------------------------------------------------------------------
# 0. Start clean: remove the old library and every output of previous runs
# ---------------------------------------------------------------------------
# A crashed/aborted vish can leave work/_opt*__lock files behind.  If they are
# not removed, vdel silently keeps the old optimized design, and vsim can later
# load a stale _optN image (this is what causes "Bad pointer access" in vish).
if {[file exists work]} {
    foreach f [glob -nocomplain work/*__lock] { catch {file delete -force $f} }
    catch {vdel -lib work -all}
}
foreach f [glob -nocomplain _opt*__lock] { catch {file delete -force $f} }

foreach f [concat [glob -nocomplain coverage_*.ucdb] \
                  [glob -nocomplain Byte_Mapper_coverage_*.ucdb] \
                  [glob -nocomplain log_*.txt] \
                  [glob -nocomplain Byte_Mapper_coverage_report.txt] \
                  [glob -nocomplain vsim.wlf] [glob -nocomplain wlf*]] {
    catch {file delete -force $f}
}

if {[file exists work]} {
    echo ">>> WARNING: work library still present after vdel; forcing removal"
    catch {file delete -force work}
}

vlib work

# 1. Compile RTL with code coverage enabled (b=branch c=condition e=expression s=statement f=FSM t=toggle)
vlog +cover=bcesft ../RTL/*.sv

# 2. Compile UVM package, interface, and testbench
#    (the package includes the base test, all sequences, and all tests)
vlog +incdir+../ ../packages/Byte_Mapper_pkg.sv ../interfaces/Byte_Mapper_if.sv ../tb/tb_top.sv

# ---------------------------------------------------------------------------
# TEST LIST - all tests that extend Byte_Mapper_base_test
# Edit this list to add/remove tests. Each test gets its own coverage run.
# ---------------------------------------------------------------------------
set TEST_LIST {
    Byte_Mapper_test_idle_and_start_test
    Byte_Mapper_test_disabled_lanes_test
    Byte_Mapper_test_full_width_mapping_test
    Byte_Mapper_test_half_width_mapping_test
    Byte_Mapper_test_control_signals_test
    Byte_Mapper_test_mid_chunk_change_test
    Byte_Mapper_test_back_to_back_chunks_test
    Byte_Mapper_test_integrity_and_invariants_test
    Byte_Mapper_test_controller_integration_test
}

# ---------------------------------------------------------------------------
# Run each test individually with its own coverage database.
#  - "coverage save" runs after "run -all" (no -onexit callback: that callback
#    has been seen to crash vish after several iterations).
#  - "quit -sim" ends only the simulation, so the loop continues
#    ("quit -f" would close the whole Questa session after the first test).
#  - catch{} makes a failed vsim continue with the next test.
# If a test is not registered in the UVM factory, UVM reports a fatal
# error; we continue to the next test anyway.
# ---------------------------------------------------------------------------
set COVERAGE_FILES {}
set TOTAL_ERR 0
set TOTAL_FATAL 0
set RESULTS {}

foreach TEST_NAME $TEST_LIST {
    echo "============================================================"
    echo ">>> Running test: $TEST_NAME"
    echo "============================================================"

    set COV_FILE "coverage_${TEST_NAME}.ucdb"
    set LOG_FILE "log_${TEST_NAME}.txt"
    catch {file delete -force $COV_FILE}
    if {[catch {
        vsim -voptargs=+acc -classdebug work.tb_top -cover -uvmcontrol=all \
             +UVM_TESTNAME=$TEST_NAME -onfinish stop -c -l $LOG_FILE \
             -do "run -all; coverage save $COV_FILE; quit -sim"
    } vsim_err]} {
        echo ">>> WARNING: vsim failed for $TEST_NAME: $vsim_err"
    }

    if {[file exists $COV_FILE]} {
        lappend COVERAGE_FILES $COV_FILE
        echo ">>> Coverage saved: $COV_FILE"
    } else {
        echo ">>> WARNING: no coverage file produced for $TEST_NAME (skipped)"
    }

    # Parse the UVM report summary from the log
    set err 0
    set fat 0
    set mis "n/a"
    if {[file exists $LOG_FILE]} {
        set fh [open $LOG_FILE r]
        set txt [read $fh]
        close $fh
        regexp {UVM_ERROR\s*:\s*(\d+)} $txt -> err
        regexp {UVM_FATAL\s*:\s*(\d+)} $txt -> fat
        regexp {Mismatches/Errors\s*:\s*(\d+)} $txt -> mis
    }
    incr TOTAL_ERR   $err
    incr TOTAL_FATAL $fat
    lappend RESULTS [format "%-55s UVM_ERROR=%-4d UVM_FATAL=%-3d Mismatches=%s" $TEST_NAME $err $fat $mis]
}

# ---------------------------------------------------------------------------
# Coverage exclusions (applied to the merged database below)
# ---------------------------------------------------------------------------
set EXCL_CMDS {
    coverage exclude -du Byte_Mapper -togglenode {Valid[4]}
    coverage exclude -du Byte_Mapper -togglenode {Valid[5]}
    coverage exclude -du Byte_Mapper -togglenode {Valid[6]}
    coverage exclude -du Byte_Mapper -togglenode {Valid[7]}
    coverage exclude -du Byte_Mapper -togglenode {byte_index[0]}
    coverage exclude -du Byte_Mapper -togglenode {byte_index[1]}
    coverage exclude -du Byte_Mapper -togglenode {byte_index[2]}
    coverage exclude -src ../RTL/Byte_Mapper.sv -allfalse -linerange 53 -code b
}

# Functional coverage: the testbench has one covergroup, Byte_Mapper_cg (in the
# subscriber), so the covergroup report is not filtered by instance path.

# ---------------------------------------------------------------------------
# Merge all per-test coverage databases into one
# ---------------------------------------------------------------------------
echo "============================================================"
echo ">>> Merging coverage from all tests"
echo "============================================================"

if {[llength $COVERAGE_FILES] > 0} {
    vcover merge -out Byte_Mapper_coverage_merged.ucdb {*}$COVERAGE_FILES
    echo ">>> Merged coverage written to Byte_Mapper_coverage_merged.ucdb"

    # Apply the exclusions (EXCL_CMDS, defined above) to the merged database.
    # The excluded database is the one used for all reports below.
    # (quit -sim, not quit -f: quit -f would close the whole Questa session here
    #  and the reports below would never run.)
    vsim -c -viewcov Byte_Mapper_coverage_merged.ucdb \
         -do "$EXCL_CMDS; coverage save Byte_Mapper_coverage_final.ucdb; quit -sim"
    if {![file exists Byte_Mapper_coverage_final.ucdb]} {
        echo ">>> WARNING: exclusions step failed; reporting the un-excluded database"
        file copy -force Byte_Mapper_coverage_merged.ucdb Byte_Mapper_coverage_final.ucdb
    }

    # One combined report file: code + functional, summary first, then details
    set REPORT Byte_Mapper_coverage_report.txt
    set FINAL  Byte_Mapper_coverage_final.ucdb
    file delete -force $REPORT
    set fh [open $REPORT w]
    puts $fh "Byte_Mapper (DUT) - combined code + functional coverage report"
    puts $fh "Database: $FINAL (exclusions applied)\n"
    close $fh

    echo "============================================================"
    echo ">>> DUT CODE COVERAGE (Byte_Mapper, with exclusions)"
    echo "============================================================"
    vcover report -du=work.Byte_Mapper -code bcesft -summary $FINAL
    vcover report -append -output $REPORT -du=work.Byte_Mapper -code bcesft -summary $FINAL

    echo "============================================================"
    echo ">>> DUT FUNCTIONAL COVERAGE (Byte_Mapper_cg)"
    echo "============================================================"
    vcover report -cvg -summary $FINAL
    vcover report -append -output $REPORT -cvg -summary $FINAL

    # Details (code, then functional) into the same file
    vcover report -append -output $REPORT -details -du=work.Byte_Mapper -code bcesft $FINAL
    vcover report -append -output $REPORT -details -cvg $FINAL

    echo ">>> Combined coverage report written to $REPORT"
} else {
    echo ">>> No coverage files were produced; nothing to merge."
}

echo "============================================================"
echo ">>> REGRESSION ERROR SUMMARY"
echo "============================================================"
foreach r $RESULTS { echo $r }
echo "TOTAL UVM_ERROR = $TOTAL_ERR   TOTAL UVM_FATAL = $TOTAL_FATAL"

quit -f
