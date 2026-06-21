# source C:/vpk18_plis/lokhov/sv_course1/lb2/run_sim/run.do

#####################################################
# library work create
vlib work
#####################################################
# add libraryes

#set path C:/std_lib_10_6_viv_19_1
#vmap secureip     $path/secureip
#vmap simprims_ver $path/simprims_ver
#vmap unisims_ver  $path/unisims_ver
#vmap unimacro_ver $path/unimacro_ver
#vmap xpm          $path/xpm

# compile glbl file 
#vlog $path/glbl.v

#####################################################
# add and compile source project files
vlog spi_counter.sv
vlog spi_edge_detector.sv
vlog spi_shift_register.sv
vlog spi_slave_rx.sv
vlog tb_spi_slave_rx.sv

#####################################################
# use top level testbench

vsim -c work.tb_spi_slave_rx

# add signals on waveform diagram
add wave -radix unsigned -group TOP sim:/tb_spi_slave_rx/*
add wave -radix unsigned -group dut sim:/tb_spi_slave_rx/dut/*
add wave -radix unsigned -group edge_detector sim:/tb_spi_slave_rx/dut/edge_detector_inst/*
add wave -radix unsigned -group shift_register sim:/tb_spi_slave_rx/dut/shift_reg_inst/*
add wave -radix unsigned -group counter sim:/tb_spi_slave_rx/dut/bit_counter_inst/*
 
# add wave *

#####################################################
# run simulation
run -a