vlib work
vlog sv_tb.sv +acc
vsim -debugDB tb
add schematic -tb
add wave -r *
run -all
