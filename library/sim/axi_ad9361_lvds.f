// Compile from library/sim.
// axi_ad9361 is the DUT. xilinx_lvds_sim.v replaces unisims.
// The testbench is not in this list: pass tb_axi_ad9361_lvds_sine.v,
// tb_axi_ad9361_lvds_prbs.v, or tb_axi_ad9361_lvds_bist.v on the command line.

stubs/xilinx_lvds_sim.v

../axi_ad9361/axi_ad9361.v
../axi_ad9361/axi_ad9361_rx.v
../axi_ad9361/axi_ad9361_rx_channel.v
../axi_ad9361/axi_ad9361_rx_pnmon.v
../axi_ad9361/axi_ad9361_tx.v
../axi_ad9361/axi_ad9361_tx_channel.v
../axi_ad9361/axi_ad9361_tdd.v
../axi_ad9361/axi_ad9361_tdd_if.v
../axi_ad9361/xilinx/axi_ad9361_lvds_if.v
../axi_ad9361/xilinx/axi_ad9361_cmos_if.v

../common/ad_rst.v
../common/ad_pnmon.v
../common/ad_dds_cordic_pipe.v
../common/ad_dds_sine_cordic.v
../common/ad_dds_sine.v
../common/ad_dds_2.v
../common/ad_dds_1.v
../common/ad_dds.v
../common/ad_datafmt.v
../common/ad_iqcor.v
../common/ad_addsub.v
../common/ad_tdd_control.v
../common/ad_pps_receiver.v
../common/up_axi.v
../common/up_xfer_cntrl.v
../common/up_xfer_status.v
../common/up_clock_mon.v
../common/up_delay_cntrl.v
../common/up_adc_common.v
../common/up_adc_channel.v
../common/up_dac_common.v
../common/up_dac_channel.v
../common/up_tdd_cntrl.v

../xilinx/common/ad_data_clk.v
../xilinx/common/ad_data_in.v
../xilinx/common/ad_data_out.v
../xilinx/common/ad_dcfilter.v
../xilinx/common/ad_mul.v

apb_to_axi_lite.v