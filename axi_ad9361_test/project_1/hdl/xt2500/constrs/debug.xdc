create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list u_ad9361_top/u_axi_ad9361/i_dev_if/i_clk/clk]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 4 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pnseq_sel[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pnseq_sel[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pnseq_sel[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pnseq_sel[3]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 24 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_pn[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe2]
set_property port_width 24 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_data_in[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe3]
set_property port_width 4 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pnseq_sel[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pnseq_sel[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pnseq_sel[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pnseq_sel[3]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe4]
set_property port_width 24 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_pn[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe5]
set_property port_width 24 [get_debug_ports u_ila_0/probe5]
connect_debug_port u_ila_0/probe5 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_data_in[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe6]
set_property port_width 4 [get_debug_ports u_ila_0/probe6]
connect_debug_port u_ila_0/probe6 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pnseq_sel[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pnseq_sel[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pnseq_sel[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pnseq_sel[3]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe7]
set_property port_width 24 [get_debug_ports u_ila_0/probe7]
connect_debug_port u_ila_0/probe7 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_pn[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe8]
set_property port_width 24 [get_debug_ports u_ila_0/probe8]
connect_debug_port u_ila_0/probe8 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_data_in[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe9]
set_property port_width 4 [get_debug_ports u_ila_0/probe9]
connect_debug_port u_ila_0/probe9 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pnseq_sel[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pnseq_sel[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pnseq_sel[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pnseq_sel[3]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe10]
set_property port_width 24 [get_debug_ports u_ila_0/probe10]
connect_debug_port u_ila_0/probe10 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_pn[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe11]
set_property port_width 24 [get_debug_ports u_ila_0/probe11]
connect_debug_port u_ila_0/probe11 [get_nets [list {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[0]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[1]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[2]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[3]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[4]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[5]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[6]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[7]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[8]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[9]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[10]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[11]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[12]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[13]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[14]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[15]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[16]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[17]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[18]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[19]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[20]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[21]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[22]} {u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_data_in[23]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe12]
set_property port_width 1 [get_debug_ports u_ila_0/probe12]
connect_debug_port u_ila_0/probe12 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_valid_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe13]
set_property port_width 1 [get_debug_ports u_ila_0/probe13]
connect_debug_port u_ila_0/probe13 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_oos]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe14]
set_property port_width 1 [get_debug_ports u_ila_0/probe14]
connect_debug_port u_ila_0/probe14 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_3/i_rx_pnmon/d_adc_pn_err]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe15]
set_property port_width 1 [get_debug_ports u_ila_0/probe15]
connect_debug_port u_ila_0/probe15 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_err]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe16]
set_property port_width 1 [get_debug_ports u_ila_0/probe16]
connect_debug_port u_ila_0/probe16 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_oos]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe17]
set_property port_width 1 [get_debug_ports u_ila_0/probe17]
connect_debug_port u_ila_0/probe17 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_1/i_rx_pnmon/d_adc_pn_valid_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe18]
set_property port_width 1 [get_debug_ports u_ila_0/probe18]
connect_debug_port u_ila_0/probe18 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_err]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe19]
set_property port_width 1 [get_debug_ports u_ila_0/probe19]
connect_debug_port u_ila_0/probe19 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_valid_in]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe20]
set_property port_width 1 [get_debug_ports u_ila_0/probe20]
connect_debug_port u_ila_0/probe20 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_oos]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe21]
set_property port_width 1 [get_debug_ports u_ila_0/probe21]
connect_debug_port u_ila_0/probe21 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_oos]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe22]
set_property port_width 1 [get_debug_ports u_ila_0/probe22]
connect_debug_port u_ila_0/probe22 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_2/i_rx_pnmon/d_adc_pn_err]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe23]
set_property port_width 1 [get_debug_ports u_ila_0/probe23]
connect_debug_port u_ila_0/probe23 [get_nets [list u_ad9361_top/u_axi_ad9361/i_rx/i_rx_channel_0/i_rx_pnmon/d_adc_pn_valid_in]]
create_debug_core u_ila_1 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_1]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_1]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_1]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_1]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_1]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_1]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_1]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_1]
set_property port_width 1 [get_debug_ports u_ila_1/clk]
connect_debug_port u_ila_1/clk [get_nets [list u_ps_top/u_design_1/processing_system7_0/inst/FCLK_CLK0]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe0]
set_property port_width 1 [get_debug_ports u_ila_1/probe0]
connect_debug_port u_ila_1/probe0 [get_nets [list S_AXIS_S2MM_tready_d]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets BRAM_PORTA_clk]
