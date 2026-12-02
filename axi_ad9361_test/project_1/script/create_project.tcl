# Rebuild axi_ad9361_test from the sources in this repository.
#
# Vivado 2020.2 Tcl console, from any directory:
#   source <repo>/axi_ad9361_test/project_1/script/create_project.tcl
#
# The new project is written to <repo>/axi_ad9361_test/build/project_1.
# That directory is generated output and is not part of the source tree.
# The original project_1.xpr is left in place.

set script_dir [file normalize [file dirname [info script]]]
set proj_root  [file normalize [file join $script_dir .. ..]]
set repo_root  [file normalize [file join $proj_root ..]]
set hdl_root   [file join $proj_root project_1 hdl xt2500]
set lib_root   [file join $repo_root library]
set build_dir  [file join $proj_root build project_1]

if { [string first 2020.2 [version -short]] == -1 } {
  error "create_project.tcl and build_bd.tcl were written for Vivado 2020.2, this session is [version -short]"
}

proc require_files {paths} {
  set missing {}
  foreach path $paths {
    if { ![file exists $path] } {
      lappend missing $path
    }
  }
  if { [llength $missing] } {
    error "missing source files:\n  [join $missing \n\ ]"
  }
}

proc add_rtl {paths} {
  add_files -norecurse $paths
}

proc add_custom_ip {vlnv module_name config} {
  create_ip -vlnv $vlnv -module_name $module_name
  set_property -dict $config [get_ips $module_name]
}

set rtl [list \
  [file join $hdl_root ad9361_pl_ctrl SPI_9361.v] \
  [file join $hdl_root ad9361_pl_ctrl ad9361_spi_mux.v] \
  [file join $hdl_root ad9361_pl_ctrl ad9361_top.v] \
  [file join $hdl_root ad9361_pl_ctrl reg_inf.v] \
  [file join $hdl_root ad9361_pl_ctrl get_dna_port.v] \
  [file join $hdl_root ad9361_pl_ctrl freq_change freq_change_apb.v] \
  [file join $hdl_root ad9361_pl_ctrl freq_change freq_change_ctrl.v] \
  [file join $hdl_root ad9361_pl_ctrl freq_change freq_change_top.v] \
  [file join $hdl_root ad9361_pl_ctrl freq_change freq_data_gen_9361.v] \
  [file join $hdl_root ad9361_pl_ctrl freq_change uav_freq_change_top.v] \
  [file join $hdl_root ad9361_pl_ctrl misc_ctrl misc_ctrl_top.v] \
  [file join $hdl_root ad9361_pl_ctrl power_ctrl power_ctrl_top.v] \
  [file join $hdl_root apb_arbit.v] \
  [file join $hdl_root apb_to_axi_lite.v] \
  [file join $hdl_root clk_gen.v] \
  [file join $hdl_root gpio_conv.v] \
  [file join $hdl_root mac_eth_fifo.v] \
  [file join $hdl_root ps_top.v] \
  [file join $hdl_root rst_gen.v] \
  [file join $hdl_root top.v] \
  [file join $hdl_root dummy_eth dummy_eth_64x.v] \
  [file join $hdl_root dummy_eth pn_generate_64x.v] \
  [file join $hdl_root misc edge_detector.v] \
  [file join $hdl_root misc phy_ad9361_inf.v] \
  [file join $hdl_root misc sync_block.v] \
  [file join $lib_root common ad_addsub.v] \
  [file join $lib_root common ad_datafmt.v] \
  [file join $lib_root common ad_dds.v] \
  [file join $lib_root common ad_dds_1.v] \
  [file join $lib_root common ad_dds_2.v] \
  [file join $lib_root common ad_dds_cordic_pipe.v] \
  [file join $lib_root common ad_dds_sine.v] \
  [file join $lib_root common ad_dds_sine_cordic.v] \
  [file join $lib_root common ad_iqcor.v] \
  [file join $lib_root common ad_pnmon.v] \
  [file join $lib_root common ad_pps_receiver.v] \
  [file join $lib_root common ad_rst.v] \
  [file join $lib_root common ad_tdd_control.v] \
  [file join $lib_root common up_adc_channel.v] \
  [file join $lib_root common up_adc_common.v] \
  [file join $lib_root common up_axi.v] \
  [file join $lib_root common up_clock_mon.v] \
  [file join $lib_root common up_dac_channel.v] \
  [file join $lib_root common up_dac_common.v] \
  [file join $lib_root common up_delay_cntrl.v] \
  [file join $lib_root common up_tdd_cntrl.v] \
  [file join $lib_root common up_xfer_cntrl.v] \
  [file join $lib_root common up_xfer_status.v] \
  [file join $lib_root xilinx common ad_data_clk.v] \
  [file join $lib_root xilinx common ad_data_in.v] \
  [file join $lib_root xilinx common ad_data_out.v] \
  [file join $lib_root xilinx common ad_dcfilter.v] \
  [file join $lib_root xilinx common ad_mul.v] \
  [file join $lib_root axi_ad9361 axi_ad9361.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_rx.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_rx_channel.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_rx_pnmon.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_tdd.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_tdd_if.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_tx.v] \
  [file join $lib_root axi_ad9361 axi_ad9361_tx_channel.v] \
  [file join $lib_root axi_ad9361 xilinx axi_ad9361_cmos_if.v] \
  [file join $lib_root axi_ad9361 xilinx axi_ad9361_lvds_if.v] \
]

set board_xdc [list \
  [file join $hdl_root constrs debug.xdc] \
  [file join $hdl_root constrs location_constraint.xdc] \
  [file join $hdl_root constrs timing_constraint.xdc] \
]

set scoped_xdc [list \
  [file join $lib_root axi_ad9361 axi_ad9361_constr.xdc] \
  [file join $lib_root xilinx common ad_rst_constr.xdc] \
  [file join $lib_root xilinx common up_clock_mon_constr.xdc] \
  [file join $lib_root xilinx common up_xfer_cntrl_constr.xdc] \
  [file join $lib_root xilinx common up_xfer_status_constr.xdc] \
]

require_files [concat $rtl $board_xdc $scoped_xdc]

file mkdir $build_dir
create_project project_1 $build_dir -part xc7z020clg400-2 -force
set_property target_language Verilog [current_project]

add_rtl $rtl

# Clocks used by clk_gen.v. Input of clk_wiz_0 is ps_clk at 100 MHz.
add_custom_ip xilinx.com:ip:clk_wiz:6.0 clk_wiz_0 [list \
  CONFIG.PRIM_IN_FREQ {100} \
  CONFIG.NUM_OUT_CLKS {3} \
  CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {20} \
  CONFIG.CLKOUT2_USED {true} \
  CONFIG.CLKOUT2_REQUESTED_OUT_FREQ {50} \
  CONFIG.CLKOUT3_USED {true} \
  CONFIG.CLKOUT3_REQUESTED_OUT_FREQ {200} \
]

# clk_adc is 160 MHz. This wizard has no reset port.
add_custom_ip xilinx.com:ip:clk_wiz:6.0 clk_wiz_1 [list \
  CONFIG.PRIM_IN_FREQ {160} \
  CONFIG.USE_RESET {false} \
  CONFIG.NUM_OUT_CLKS {2} \
  CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {80} \
  CONFIG.CLKOUT2_USED {true} \
  CONFIG.CLKOUT2_REQUESTED_OUT_FREQ {40} \
]

# mac_eth_fifo.v: 64-bit asynchronous packet FIFO into the DMA.
add_custom_ip xilinx.com:ip:axis_data_fifo:2.0 axis_data_fifo_dma [list \
  CONFIG.TDATA_NUM_BYTES {8} \
  CONFIG.FIFO_DEPTH {512} \
  CONFIG.FIFO_MODE {2} \
  CONFIG.IS_ACLK_ASYNC {1} \
  CONFIG.HAS_TKEEP {1} \
  CONFIG.HAS_TLAST {1} \
]
add_custom_ip xilinx.com:ip:axis_data_fifo:2.0 axis_data_fifo_dma_tx [list \
  CONFIG.TDATA_NUM_BYTES {8} \
  CONFIG.FIFO_DEPTH {64} \
  CONFIG.IS_ACLK_ASYNC {1} \
  CONFIG.HAS_TKEEP {1} \
  CONFIG.HAS_TLAST {1} \
]
add_custom_ip xilinx.com:ip:axis_dwidth_converter:1.1 axis_dwidth_converter_64to8 [list \
  CONFIG.S_TDATA_NUM_BYTES {8} \
  CONFIG.M_TDATA_NUM_BYTES {1} \
  CONFIG.HAS_TKEEP {1} \
  CONFIG.HAS_TLAST {1} \
]
add_custom_ip xilinx.com:ip:axis_dwidth_converter:1.1 axis_dwidth_converter_8to64 [list \
  CONFIG.S_TDATA_NUM_BYTES {1} \
  CONFIG.M_TDATA_NUM_BYTES {8} \
  CONFIG.HAS_TLAST {1} \
  CONFIG.HAS_MI_TKEEP {1} \
]

# Block design. ps_top instantiates the design_1 module directly.
set bd_status [source [file join $script_dir build_bd.tcl]]
if { $bd_status eq 1 || $bd_status eq 2 } {
  error "build_bd.tcl failed with status $bd_status"
}
generate_target all [get_files design_1.bd]

add_files -fileset constrs_1 -norecurse [concat $board_xdc $scoped_xdc]
foreach xdc $scoped_xdc {
  set_property SCOPED_TO_REF axi_ad9361 [get_files [file tail $xdc]]
}
set_property target_constrs_file [get_files debug.xdc] [get_filesets constrs_1]

# top.v instantiates xlink_uav. Its body is a checkpoint, not RTL.
set xlink_dcp [file join $proj_root project_1 xlink_dcp xlink_uav.dcp]
if { [file exists $xlink_dcp] } {
  add_files -norecurse $xlink_dcp
  set_property USED_IN {synthesis implementation} [get_files xlink_uav.dcp]
} else {
  puts "WARNING: $xlink_dcp is not in the repository. Synthesis of top stops at the xlink_uav black box until that checkpoint is added."
}

set_property top top [current_fileset]
set_property top top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "Project restored: [file join $build_dir project_1.xpr]"
