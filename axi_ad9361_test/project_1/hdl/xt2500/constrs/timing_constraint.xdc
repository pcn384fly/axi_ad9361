create_clock -period 6.250 -name clk_adc [get_ports DATA_CLK_P]

set_false_path -from [get_clocks clk_fpga_0] -to [get_clocks clk_adc]
set_false_path -from [get_clocks clk_adc] -to [get_clocks clk_fpga_0]

#set_false_path -from [get_clocks clk_fpga_0] -to [get_clocks clk_out1_clk_wiz_0]
#set_false_path -from [get_clocks clk_out1_clk_wiz_0] -to [get_clocks clk_fpga_0]

#set_false_path -from [get_clocks clk_fpga_0] -to [get_clocks clk_out2_clk_wiz_0]
#set_false_path -from [get_clocks clk_out2_clk_wiz_0] -to [get_clocks clk_fpga_0]

set_false_path -from [get_clocks clk_fpga_0] -to [get_clocks clk_out1_clk_wiz_1]
set_false_path -from [get_clocks clk_out1_clk_wiz_1] -to [get_clocks clk_fpga_0]


set_false_path -from [get_clocks clk_out2_clk_wiz_0] -to [get_clocks clk_adc]
set_false_path -from [get_clocks clk_adc] -to [get_clocks clk_out2_clk_wiz_0]


set_false_path -from [get_clocks clk_out2_clk_wiz_0] -to [get_clocks clk_out1_clk_wiz_1]
set_false_path -from [get_clocks clk_out1_clk_wiz_1] -to [get_clocks clk_out2_clk_wiz_0]

set_false_path -to [get_pins -hier -filter {NAME =~ */data_sync_reg0*/D}]