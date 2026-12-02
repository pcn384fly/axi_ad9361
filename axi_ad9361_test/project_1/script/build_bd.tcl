# Build design_1 for the xt2500 PS block design.
#
# Sourced by create_project.tcl. It can also be sourced from the
# Vivado 2020.2 Tcl console while project_1 is open and design_1.bd
# is not already in the project.
#
# PS7 pin electricals are generated from the bank voltages and the MIO
# map. Calculated PCW_ACT_* values are left for Vivado to fill in.

if { [current_project -quiet] eq "" } {
  error "open a project before sourcing build_bd.tcl"
}
if { [get_files -quiet design_1.bd] ne "" } {
  error "design_1.bd is already in [current_project]"
}

proc add_ip {vlnv name {config {}}} {
  set cell [create_bd_cell -type ip -vlnv $vlnv $name]
  if { [llength $config] } {
    set_property -dict $config $cell
  }
}

create_bd_design design_1
current_bd_design design_1

create_bd_intf_port -mode Master -vlnv xilinx.com:interface:apb_rtl:1.0 APB_M_0
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:apb_rtl:1.0 APB_M_1
set bram [create_bd_intf_port -mode Master -vlnv xilinx.com:interface:bram_rtl:1.0 BRAM_PORTA_0]
set_property -dict {
  CONFIG.MASTER_TYPE BRAM_CTRL
  CONFIG.READ_WRITE_MODE READ_WRITE
} $bram
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddrx_rtl:1.0 DDR_0
create_bd_intf_port -mode Master -vlnv xilinx.com:display_processing_system7:fixedio_rtl:1.0 FIXED_IO_0
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 GPIO_0_0
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:axis_rtl:1.0 M_AXIS_MM2S_0
set s_axis [create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:axis_rtl:1.0 S_AXIS_S2MM_0]
set_property -dict {
  CONFIG.HAS_TKEEP 1
  CONFIG.HAS_TLAST 1
  CONFIG.HAS_TREADY 1
  CONFIG.HAS_TSTRB 0
  CONFIG.LAYERED_METADATA undef
  CONFIG.TDATA_NUM_BYTES 8
  CONFIG.TDEST_WIDTH 0
  CONFIG.TID_WIDTH 0
  CONFIG.TUSER_WIDTH 0
} $s_axis
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:uart_rtl:1.0 UART_0
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:uart_rtl:1.0 UART_1

set fclk [create_bd_port -dir O -type clk FCLK_CLK0_0]
set_property CONFIG.ASSOCIATED_BUSIF {S_AXIS_S2MM_0:M_AXIS_MM2S_0} $fclk
create_bd_port -dir O -type rst FCLK_RESET0_N_0
set_property CONFIG.SENSITIVITY EDGE_RISING [create_bd_port -dir I -type intr uio_int1]
set_property CONFIG.SENSITIVITY EDGE_RISING [create_bd_port -dir I -type intr uio_int2]

add_ip xilinx.com:ip:axi_apb_bridge:3.0 axi_apb_bridge_0 {CONFIG.C_APB_NUM_SLAVES 1}
add_ip xilinx.com:ip:axi_apb_bridge:3.0 axi_apb_bridge_1 {CONFIG.C_APB_NUM_SLAVES 1}
add_ip xilinx.com:ip:axi_bram_ctrl:4.1 axi_bram_ctrl_0 {CONFIG.SINGLE_PORT_BRAM 1}
add_ip xilinx.com:ip:axi_dma:7.1 axi_dma_0 {
  CONFIG.c_include_mm2s_dre 1
  CONFIG.c_include_s2mm_dre 1
  CONFIG.c_include_sg 0
  CONFIG.c_m_axi_mm2s_data_width 64
  CONFIG.c_m_axis_mm2s_tdata_width 64
  CONFIG.c_mm2s_burst_size 16
  CONFIG.c_sg_length_width 23
}
add_ip xilinx.com:ip:axi_interconnect:2.1 axi_interconnect_0 {CONFIG.NUM_MI 7}
add_ip xilinx.com:ip:axi_uartlite:2.0 axi_uartlite_0 {CONFIG.C_BAUDRATE 115200}
add_ip xilinx.com:ip:axi_uartlite:2.0 axi_uartlite_1 {CONFIG.C_BAUDRATE 115200}
add_ip xilinx.com:ip:processing_system7:5.5 processing_system7_0 {
  CONFIG.PCW_CRYSTAL_PERIPHERAL_FREQMHZ 40
  CONFIG.PCW_PRESET_BANK1_VOLTAGE {LVCMOS 1.8V}
  CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ 100
  CONFIG.PCW_FPGA_FCLK0_ENABLE 1
  CONFIG.PCW_USE_FABRIC_INTERRUPT 1
  CONFIG.PCW_IRQ_F2P_INTR 1
  CONFIG.PCW_USE_S_AXI_HP0 1
  CONFIG.PCW_DDR_RAM_HIGHADDR 0x1FFFFFFF
  CONFIG.PCW_UIPARAM_DDR_PARTNO Custom
  CONFIG.PCW_UIPARAM_DDR_BUS_WIDTH {16 Bit}
  CONFIG.PCW_UIPARAM_DDR_DRAM_WIDTH {16 Bits}
  CONFIG.PCW_UIPARAM_DDR_DEVICE_CAPACITY {4096 MBits}
  CONFIG.PCW_UIPARAM_DDR_SPEED_BIN DDR3_1600H
  CONFIG.PCW_UIPARAM_DDR_ROW_ADDR_COUNT 15
  CONFIG.PCW_UIPARAM_DDR_COL_ADDR_COUNT 10
  CONFIG.PCW_UIPARAM_DDR_BANK_ADDR_COUNT 3
  CONFIG.PCW_UIPARAM_DDR_CL 7
  CONFIG.PCW_UIPARAM_DDR_CWL 6
  CONFIG.PCW_UIPARAM_DDR_T_RCD 7
  CONFIG.PCW_UIPARAM_DDR_T_RP 7
  CONFIG.PCW_UIPARAM_DDR_T_RC 48.75
  CONFIG.PCW_UIPARAM_DDR_T_RAS_MIN 35
  CONFIG.PCW_UIPARAM_DDR_T_FAW 40
  CONFIG.PCW_UIPARAM_DDR_ECC Disabled
  CONFIG.PCW_UIPARAM_DDR_USE_INTERNAL_VREF 1
  CONFIG.PCW_UIPARAM_DDR_BOARD_DELAY0 0.16
  CONFIG.PCW_UIPARAM_DDR_BOARD_DELAY1 0.16
  CONFIG.PCW_UIPARAM_DDR_BOARD_DELAY2 0.16
  CONFIG.PCW_UIPARAM_DDR_BOARD_DELAY3 0.16
  CONFIG.PCW_UIPARAM_DDR_DQS_TO_CLK_DELAY_0 0.159
  CONFIG.PCW_UIPARAM_DDR_DQS_TO_CLK_DELAY_1 0.159
  CONFIG.PCW_UIPARAM_DDR_DQS_TO_CLK_DELAY_2 0.159
  CONFIG.PCW_UIPARAM_DDR_DQS_TO_CLK_DELAY_3 0.159
  CONFIG.PCW_QSPI_PERIPHERAL_ENABLE 1
  CONFIG.PCW_QSPI_PERIPHERAL_FREQMHZ 200
  CONFIG.PCW_QSPI_QSPI_IO {MIO 1 .. 6}
  CONFIG.PCW_QSPI_GRP_SINGLE_SS_ENABLE 1
  CONFIG.PCW_QSPI_GRP_SINGLE_SS_IO {MIO 1 .. 6}
  CONFIG.PCW_QSPI_GRP_FBCLK_ENABLE 0
  CONFIG.PCW_QSPI_GRP_IO1_ENABLE 0
  CONFIG.PCW_QSPI_GRP_SS1_ENABLE 0
  CONFIG.PCW_SINGLE_QSPI_DATA_MODE x4
  CONFIG.PCW_EN_QSPI 1
  CONFIG.PCW_ENET0_PERIPHERAL_ENABLE 1
  CONFIG.PCW_ENET0_PERIPHERAL_FREQMHZ {1000 Mbps}
  CONFIG.PCW_ENET0_PERIPHERAL_CLKSRC {IO PLL}
  CONFIG.PCW_ENET0_ENET0_IO {MIO 16 .. 27}
  CONFIG.PCW_ENET0_GRP_MDIO_ENABLE 1
  CONFIG.PCW_ENET0_GRP_MDIO_IO {MIO 52 .. 53}
  CONFIG.PCW_ENET0_RESET_ENABLE 1
  CONFIG.PCW_ENET0_RESET_IO {MIO 9}
  CONFIG.PCW_ENET_RESET_ENABLE 1
  CONFIG.PCW_ENET_RESET_SELECT {Share reset pin}
  CONFIG.PCW_EN_ENET0 1
  CONFIG.PCW_EN_EMIO_ENET0 0
  CONFIG.PCW_USB0_PERIPHERAL_ENABLE 1
  CONFIG.PCW_USB0_USB0_IO {MIO 28 .. 39}
  CONFIG.PCW_USB0_RESET_ENABLE 1
  CONFIG.PCW_USB0_RESET_IO {MIO 51}
  CONFIG.PCW_USB_RESET_ENABLE 1
  CONFIG.PCW_USB_RESET_SELECT {Share reset pin}
  CONFIG.PCW_EN_USB0 1
  CONFIG.PCW_SD0_PERIPHERAL_ENABLE 1
  CONFIG.PCW_SD0_SD0_IO {MIO 40 .. 45}
  CONFIG.PCW_SD0_GRP_CD_ENABLE 0
  CONFIG.PCW_SD0_GRP_POW_ENABLE 0
  CONFIG.PCW_SD0_GRP_WP_ENABLE 0
  CONFIG.PCW_SDIO_PERIPHERAL_FREQMHZ 100
  CONFIG.PCW_SDIO_PERIPHERAL_VALID 1
  CONFIG.PCW_EN_SDIO0 1
  CONFIG.PCW_UART0_PERIPHERAL_ENABLE 1
  CONFIG.PCW_UART0_UART0_IO {MIO 14 .. 15}
  CONFIG.PCW_UART0_GRP_FULL_ENABLE 0
  CONFIG.PCW_UART_PERIPHERAL_FREQMHZ 100
  CONFIG.PCW_UART_PERIPHERAL_VALID 1
  CONFIG.PCW_UART1_PERIPHERAL_ENABLE 0
  CONFIG.PCW_EN_UART0 1
  CONFIG.PCW_EN_UART1 0
  CONFIG.PCW_EN_EMIO_UART0 0
  CONFIG.PCW_EN_EMIO_UART1 0
  CONFIG.PCW_GPIO_MIO_GPIO_ENABLE 1
  CONFIG.PCW_GPIO_MIO_GPIO_IO MIO
  CONFIG.PCW_GPIO_EMIO_GPIO_ENABLE 1
  CONFIG.PCW_GPIO_EMIO_GPIO_IO 64
  CONFIG.PCW_GPIO_EMIO_GPIO_WIDTH 64
  CONFIG.PCW_EN_GPIO 1
  CONFIG.PCW_EN_EMIO_GPIO 1
  CONFIG.PCW_I2C_RESET_ENABLE 0
  CONFIG.PCW_MIO_TREE_PERIPHERALS {GPIO#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#GPIO#GPIO#ENET Reset#GPIO#GPIO#GPIO#GPIO#UART 0#UART 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#Enet 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#USB 0#SD 0#SD 0#SD 0#SD 0#SD 0#SD 0#GPIO#GPIO#GPIO#GPIO#GPIO#USB Reset#Enet 0#Enet 0}
  CONFIG.PCW_MIO_TREE_SIGNALS {gpio[0]#qspi0_ss_b#qspi0_io[0]#qspi0_io[1]#qspi0_io[2]#qspi0_io[3]/HOLD_B#qspi0_sclk#gpio[7]#gpio[8]#reset#gpio[10]#gpio[11]#gpio[12]#gpio[13]#rx#tx#tx_clk#txd[0]#txd[1]#txd[2]#txd[3]#tx_ctl#rx_clk#rxd[0]#rxd[1]#rxd[2]#rxd[3]#rx_ctl#data[4]#dir#stp#nxt#data[0]#data[1]#data[2]#data[3]#clk#data[5]#data[6]#data[7]#clk#cmd#data[0]#data[1]#data[2]#data[3]#gpio[46]#gpio[47]#gpio[48]#gpio[49]#gpio[50]#reset#mdc#mdio}
}
add_ip xilinx.com:ip:proc_sys_reset:5.0 rst_ps7_0_100M
add_ip xilinx.com:ip:smartconnect:1.0 smartconnect_0
add_ip xilinx.com:ip:xadc_wiz:3.3 xadc_wiz_0 {
  CONFIG.CHANNEL_ENABLE_TEMPERATURE true
  CONFIG.CHANNEL_ENABLE_VP_VN false
  CONFIG.ENABLE_VCCDDRO_ALARM false
  CONFIG.ENABLE_VCCPAUX_ALARM false
  CONFIG.ENABLE_VCCPINT_ALARM false
  CONFIG.EXTERNAL_MUX_CHANNEL VP_VN
  CONFIG.OT_ALARM false
  CONFIG.SEQUENCER_MODE Continuous
  CONFIG.SINGLE_CHANNEL_SELECTION TEMPERATURE
  CONFIG.USER_TEMP_ALARM false
  CONFIG.VCCAUX_ALARM false
  CONFIG.VCCINT_ALARM false
  CONFIG.XADC_STARUP_SELECTION channel_sequencer
}
add_ip xilinx.com:ip:xlconcat:2.1 xlconcat_0 {CONFIG.NUM_PORTS 6}

# Bank 0 is 3.3 V and bank 1 is 1.8 V. QSPI data/clock pins (MIO 2-8) have no pull-up.
set ps [get_bd_cells processing_system7_0]
for {set mio 0} {$mio < 54} {incr mio} {
  set iotype [expr {$mio < 16 ? "LVCMOS 3.3V" : "LVCMOS 1.8V"}]
  set pullup [expr {$mio >= 2 && $mio <= 8 ? "disabled" : "enabled"}]
  set_property -dict [list \
    CONFIG.PCW_MIO_${mio}_IOTYPE $iotype \
    CONFIG.PCW_MIO_${mio}_PULLUP $pullup \
    CONFIG.PCW_MIO_${mio}_SLEW slow \
  ] $ps
}

connect_bd_intf_net [get_bd_intf_ports S_AXIS_S2MM_0] [get_bd_intf_pins axi_dma_0/S_AXIS_S2MM]
connect_bd_intf_net [get_bd_intf_ports M_AXIS_MM2S_0] [get_bd_intf_pins axi_dma_0/M_AXIS_MM2S]
connect_bd_intf_net [get_bd_intf_ports APB_M_0] [get_bd_intf_pins axi_apb_bridge_0/APB_M]
connect_bd_intf_net [get_bd_intf_ports APB_M_1] [get_bd_intf_pins axi_apb_bridge_1/APB_M]
connect_bd_intf_net [get_bd_intf_ports BRAM_PORTA_0] [get_bd_intf_pins axi_bram_ctrl_0/BRAM_PORTA]
connect_bd_intf_net [get_bd_intf_ports UART_0] [get_bd_intf_pins axi_uartlite_0/UART]
connect_bd_intf_net [get_bd_intf_ports UART_1] [get_bd_intf_pins axi_uartlite_1/UART]
connect_bd_intf_net [get_bd_intf_ports DDR_0] [get_bd_intf_pins processing_system7_0/DDR]
connect_bd_intf_net [get_bd_intf_ports FIXED_IO_0] [get_bd_intf_pins processing_system7_0/FIXED_IO]
connect_bd_intf_net [get_bd_intf_ports GPIO_0_0] [get_bd_intf_pins processing_system7_0/GPIO_0]
connect_bd_intf_net [get_bd_intf_pins axi_dma_0/M_AXI_MM2S] [get_bd_intf_pins smartconnect_0/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_dma_0/M_AXI_S2MM] [get_bd_intf_pins smartconnect_0/S01_AXI]
connect_bd_intf_net [get_bd_intf_pins smartconnect_0/M00_AXI] [get_bd_intf_pins processing_system7_0/S_AXI_HP0]
connect_bd_intf_net [get_bd_intf_pins processing_system7_0/M_AXI_GP0] [get_bd_intf_pins axi_interconnect_0/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M00_AXI] [get_bd_intf_pins axi_apb_bridge_0/AXI4_LITE]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M01_AXI] [get_bd_intf_pins axi_bram_ctrl_0/S_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M02_AXI] [get_bd_intf_pins axi_dma_0/S_AXI_LITE]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M03_AXI] [get_bd_intf_pins axi_uartlite_0/S_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M04_AXI] [get_bd_intf_pins xadc_wiz_0/s_axi_lite]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M05_AXI] [get_bd_intf_pins axi_uartlite_1/S_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M06_AXI] [get_bd_intf_pins axi_apb_bridge_1/AXI4_LITE]

connect_bd_net [get_bd_pins axi_dma_0/mm2s_introut] [get_bd_pins xlconcat_0/In0]
connect_bd_net [get_bd_pins axi_dma_0/s2mm_introut] [get_bd_pins xlconcat_0/In1]
connect_bd_net [get_bd_ports uio_int1] [get_bd_pins xlconcat_0/In2]
connect_bd_net [get_bd_pins axi_uartlite_0/interrupt] [get_bd_pins xlconcat_0/In3]
connect_bd_net [get_bd_ports uio_int2] [get_bd_pins xlconcat_0/In4]
connect_bd_net [get_bd_pins axi_uartlite_1/interrupt] [get_bd_pins xlconcat_0/In5]
connect_bd_net [get_bd_pins xlconcat_0/dout] [get_bd_pins processing_system7_0/IRQ_F2P]

set clk_pins {
  axi_apb_bridge_0/s_axi_aclk
  axi_apb_bridge_1/s_axi_aclk
  axi_bram_ctrl_0/s_axi_aclk
  axi_dma_0/m_axi_mm2s_aclk
  axi_dma_0/m_axi_s2mm_aclk
  axi_dma_0/s_axi_lite_aclk
  axi_interconnect_0/ACLK
  axi_interconnect_0/S00_ACLK
  axi_interconnect_0/M00_ACLK
  axi_interconnect_0/M01_ACLK
  axi_interconnect_0/M02_ACLK
  axi_interconnect_0/M03_ACLK
  axi_interconnect_0/M04_ACLK
  axi_interconnect_0/M05_ACLK
  axi_interconnect_0/M06_ACLK
  axi_uartlite_0/s_axi_aclk
  axi_uartlite_1/s_axi_aclk
  processing_system7_0/M_AXI_GP0_ACLK
  processing_system7_0/S_AXI_HP0_ACLK
  rst_ps7_0_100M/slowest_sync_clk
  smartconnect_0/aclk
  xadc_wiz_0/s_axi_aclk
}
set clk [get_bd_pins processing_system7_0/FCLK_CLK0]
connect_bd_net $clk [get_bd_ports FCLK_CLK0_0]
foreach pin [get_bd_pins $clk_pins] {
  connect_bd_net $clk $pin
}

set rst_pins {
  axi_apb_bridge_0/s_axi_aresetn
  axi_apb_bridge_1/s_axi_aresetn
  axi_bram_ctrl_0/s_axi_aresetn
  axi_dma_0/axi_resetn
  axi_interconnect_0/ARESETN
  axi_interconnect_0/S00_ARESETN
  axi_interconnect_0/M00_ARESETN
  axi_interconnect_0/M01_ARESETN
  axi_interconnect_0/M02_ARESETN
  axi_interconnect_0/M03_ARESETN
  axi_interconnect_0/M04_ARESETN
  axi_interconnect_0/M05_ARESETN
  axi_interconnect_0/M06_ARESETN
  axi_uartlite_0/s_axi_aresetn
  axi_uartlite_1/s_axi_aresetn
  smartconnect_0/aresetn
  xadc_wiz_0/s_axi_aresetn
}
connect_bd_net [get_bd_pins processing_system7_0/FCLK_RESET0_N] [get_bd_ports FCLK_RESET0_N_0] [get_bd_pins rst_ps7_0_100M/ext_reset_in]
set periph_rst [get_bd_pins rst_ps7_0_100M/peripheral_aresetn]
foreach pin [get_bd_pins $rst_pins] {
  connect_bd_net $periph_rst $pin
}

assign_bd_address -offset 0x00000000 -range 0x20000000 -target_address_space [get_bd_addr_spaces axi_dma_0/Data_MM2S] [get_bd_addr_segs processing_system7_0/S_AXI_HP0/HP0_DDR_LOWOCM] -force
assign_bd_address -offset 0x00000000 -range 0x20000000 -target_address_space [get_bd_addr_spaces axi_dma_0/Data_S2MM] [get_bd_addr_segs processing_system7_0/S_AXI_HP0/HP0_DDR_LOWOCM] -force
assign_bd_address -offset 0x40400000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_dma_0/S_AXI_LITE/Reg] -force
assign_bd_address -offset 0x42C00000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_uartlite_0/S_AXI/Reg] -force
assign_bd_address -offset 0x42C10000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_uartlite_1/S_AXI/Reg] -force
assign_bd_address -offset 0x43C00000 -range 0x00002000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs axi_bram_ctrl_0/S_AXI/Mem0] -force
assign_bd_address -offset 0x43C10000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs xadc_wiz_0/s_axi_lite/Reg] -force
assign_bd_address -offset 0x43C20000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs APB_M_0/Reg] -force
assign_bd_address -offset 0x43C30000 -range 0x00010000 -target_address_space [get_bd_addr_spaces processing_system7_0/Data] [get_bd_addr_segs APB_M_1/Reg] -force

validate_bd_design
save_bd_design
