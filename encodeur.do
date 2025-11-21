vlib work
vmap work work

vcom -2008 detecteur_front.vhd
vcom -2008 encodeur.vhd
vcom -2008 tb_encodeur.vhd

vsim tb_encodeur

add wave -r sim:/tb_encodeur/*
add wave -r sim:/tb_encodeur/dut/*

run 200 us
