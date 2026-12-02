module top (
    inout  [14:00]   DDR_addr             ,
    inout  [02:00]   DDR_ba               ,
    inout            DDR_cas_n            ,
    inout            DDR_ck_n             ,
    inout            DDR_ck_p             ,
    inout            DDR_cke              ,
    inout            DDR_cs_n             ,
    inout  [03:00]   DDR_dm               ,
    inout  [31:00]   DDR_dq               ,
    inout  [03:00]   DDR_dqs_n            ,
    inout  [03:00]   DDR_dqs_p            ,
    inout            DDR_odt              ,
    inout            DDR_ras_n            ,
    inout            DDR_reset_n          ,
    inout            DDR_we_n             ,
    inout            FIXED_IO_ddr_vrn     ,
    inout            FIXED_IO_ddr_vrp     ,
    inout  [53:00]   FIXED_IO_mio         ,
    inout            FIXED_IO_ps_clk      ,
    inout            FIXED_IO_ps_porb     ,
    inout            FIXED_IO_ps_srstb    ,
    // AD9361
    output           ctrl_in_0            ,
    output           ctrl_in_1            ,
    output           ctrl_in_2            ,
    output           ctrl_in_3            ,
    input            ctrl_out_0           ,
    input            ctrl_out_1           ,
    input            ctrl_out_2           ,
    input            ctrl_out_3           ,
    input            ctrl_out_4           ,
    input            ctrl_out_5           ,
    input            ctrl_out_6           ,
    input            ctrl_out_7           ,
    input            RX_D0_N              ,
    input            RX_D0_P              ,
    input            RX_D1_N              ,
    input            RX_D1_P              ,
    input            RX_D2_N              ,
    input            RX_D2_P              ,
    input            RX_D3_N              ,
    input            RX_D3_P              ,
    input            RX_D4_N              ,
    input            RX_D4_P              ,
    input            RX_D5_N              ,
    input            RX_D5_P              ,
    input            DATA_CLK_N           ,
    input            DATA_CLK_P           ,
    input            RX_FRAME_N           ,
    input            RX_FRAME_P           ,
    output           TX_D0_N              ,
    output           TX_D0_P              ,
    output           TX_D1_N              ,
    output           TX_D1_P              ,
    output           TX_D2_N              ,
    output           TX_D2_P              ,
    output           TX_D3_N              ,
    output           TX_D3_P              ,
    output           TX_D4_N              ,
    output           TX_D4_P              ,
    output           TX_D5_N              ,
    output           TX_D5_P              ,
    output           FB_CLK_N             ,
    output           FB_CLK_P             ,
    output           TX_FRAME_N           ,
    output           TX_FRAME_P           ,
    output           AD9361_TXNRX         ,
    output           AD9361_ENABLE        ,
    output           AD9361_EN_AGC        ,
    output           AD9361_RST           ,
    output           AD9361_SPI_CLK       ,
    input            AD9361_SPI_DO        ,
    output           AD9361_SPI_DI        ,
    output           AD9361_SPI_ENB       ,
    // emio
    // 3.3V
    output           AIR_SYNC_F           ,
    output           VC1_H_T1             ,
    output           TDD_SYNC_DIR         ,
    output           LED_RGB_B            ,
    output           LED_RGB_G            ,
    output           LED_RGB_R            ,
    inout            TDD_SYNC_F           ,
    output           VC2_LTR3             ,
    output           LED_RED              ,
    output           LED_GREEN            ,
    output           VC2_MTC6             ,
    output           VC1_LT2_N            ,
    output           VC1_MTC0             ,
    output           LED_BLUE             ,
    output           LED_YELLOW           ,
    input            PL_UART_rxd2         ,
    output           PL_UART_txd2         ,
    input            PL_UART_rxd3         ,
    output           PL_UART_txd3         ,
    // 2.5V
    output           VC1_LMT1             ,
    output           VC1_LT3              ,
    output           VC1_MTC1             ,
    output           VC2_LR1_N            ,
    output           VC1_MTC5             ,
    output           VC2_H_TXEN           ,
    output           VC1_LTR3             ,
    output           VC2_MTC5             ,
    output           VC2_LMT1             ,
    output           VC1_LR1_N            ,
    output           VC2_H_RXEN           ,
    output           VC1_MTC6             ,
    output           VC2_LT2_N            ,
    output           VC1_H_RXEN           ,
    output           VC2_LT3              ,
    output           VC2_MTC0             ,
    output           VC1_H_TXEN           ,
    output           VC2_H_T1             ,
    output           VC2_MTC1              
);

//========================================================
//  wires & regs
//========================================================
wire             pl_clk             ;
wire             pl_clk_reset_n     ;
wire [31:00]     APB_M_0_paddr      ;
wire             APB_M_0_penable    ;
wire [31:00]     APB_M_0_prdata     ;
wire             APB_M_0_pready     ;
wire             APB_M_0_psel       ;
wire             APB_M_0_pslverr    ;
wire [31:00]     APB_M_0_pwdata     ;
wire             APB_M_0_pwrite     ;

wire [31:00]     APB_M_1_paddr      ;
wire             APB_M_1_penable    ;
wire [31:00]     APB_M_1_prdata     ;
wire [00:00]     APB_M_1_pready     ;
wire [00:00]     APB_M_1_psel       ;
wire [00:00]     APB_M_1_pslverr    ;
wire [31:00]     APB_M_1_pwdata     ;
wire             APB_M_1_pwrite     ;
    
wire [12:00]     BRAM_PORTA_addr    ;
wire             BRAM_PORTA_clk     ;
wire [31:00]     BRAM_PORTA_din     ;
wire [31:00]     BRAM_PORTA_dout    ;
wire             BRAM_PORTA_en      ;
wire             BRAM_PORTA_rst     ;
wire [03:00]     BRAM_PORTA_we      ;

wire [63:00]   M_AXIS_MM2S_tdata    ;
wire [07:00]   M_AXIS_MM2S_tkeep    ;
wire           M_AXIS_MM2S_tlast    ;
wire           M_AXIS_MM2S_tready   ;
wire           M_AXIS_MM2S_tvalid   ;
wire [63:00]   S_AXIS_S2MM_tdata    ;
wire [07:00]   S_AXIS_S2MM_tkeep    ;
wire           S_AXIS_S2MM_tlast    ;
wire           S_AXIS_S2MM_tready   ;
wire           S_AXIS_S2MM_tvalid   ;

wire           s_ps_clk    ;
wire           s_ps_rst    ;
wire  [15:00]  s_ps_raddr  ;
wire  [15:00]  s_ps_waddr  ;
wire  [31:00]  s_ps_wdata  ;
wire  [31:00]  s_ps_rdata  ;
wire           s_ps_we     ;
wire           s_ps_re     ;
wire             psel_xlink         ;
wire             psel_ad9361         ;
wire [31:00]     prdata_xlink       ;
wire [31:00]     prdata_ad9361       ;

wire           delay_clk       ;
wire           clk_adc         ; // AD9361 run clock
wire           locked          ;
wire           clk_cfg         ;
wire           clk_cfg_50m     ;
wire           clk_main_4x        ;
wire           clk_main_2x        ;
wire           rst_clk_main_4x    ;
wire           rst_clk_main_2x    ;
wire           rst_clk_cfg_50m ;
wire           rst_clk_adc     ;
wire           rst_clk_cfg     ;


wire [11:00]    phy_tx_data_i0      ;
wire [11:00]    phy_tx_data_q0      ;
wire            phy_tx_data_valid0  ;
wire [11:00]    phy_tx_data_i1      ;
wire [11:00]    phy_tx_data_q1      ;
wire            phy_tx_data_valid1  ;

wire [11:00]    phy_rx_data_i0     ;
wire [11:00]    phy_rx_data_q0     ;
wire            phy_rx_data_valid0 ;
wire [11:00]    phy_rx_data_i1     ;
wire [11:00]    phy_rx_data_q1     ;
wire            phy_rx_data_valid1 ;     
wire            rx_path_swap       ;

wire  [11:0]    inf_rx_data_i0     ;
wire  [11:0]    inf_rx_data_i1     ;
wire  [11:0]    inf_rx_data_q0     ;
wire  [11:0]    inf_rx_data_q1     ;
wire            inf_rx_data_valid0  ;
wire            inf_rx_data_valid1  ;
wire  [11:0]    inf_tx_data_i0      ;
wire  [11:0]    inf_tx_data_i1      ;
wire  [11:0]    inf_tx_data_q0      ;
wire  [11:0]    inf_tx_data_q1      ;
wire            inf_tx_data_valid0  ;
wire            inf_tx_data_valid1  ;
wire  [07:00]   tx_axis_mac_tdata  ; 
wire            tx_axis_mac_tvalid ; 
wire            tx_axis_mac_tlast  ; 
wire            tx_axis_mac_tready ; 
wire  [07:00]   rx_axis_mac_tdata  ; 
wire            rx_axis_mac_tvalid ; 
wire            rx_axis_mac_tlast  ; 
wire            rx_axis_mac_tready ; 

wire [01:00]   o_ad0_rx_gain_ctrl   ;
wire [01:00]   o_ad1_rx_gain_ctrl   ;

//
wire [1:0]      rx_agc_code;

// tx_lo_power_down
wire            tx_lo_valid      ; 
wire            tx_lo_state      ; 
wire            tx_lo_valid_mux      ; 
wire            tx_lo_state_mux      ; 
// test signal
wire            uio_int_1      ;
wire            uio_int_2      ;
wire            tr_sw_apb      ;
wire            tr_sw_overide      ;
wire            rf_4320_ctrl      ;
wire            rf_4061_ctrl      ;
wire            dummy_eth_en;
wire  [10:00]   dummy_frame_len;
wire  [19:00]   dummy_frame_inter_num;
wire            soft_rst_zl    ;
wire            soft_rst_ofdm  ;
wire            zl_freq_ready_n       ;
wire            rst_dma_rx_fifo_n   ;
wire [15:00]    agc_idx             ;
wire            agc_idx_valid      ;
wire            rf_tx_en          ;
wire            rf_rx_en          ;
wire            gp1_active        ;
wire            gp2_active        ;
reg [5:0]       gp1_active_dly = 'b0   ;
reg [5:0]       gp2_active_dly = 'b0   ;
wire [1:0]      freq_band_idx_tx ;  
wire [1:0]      freq_band_idx_rx ; 
wire            freq_band_idx_valid   ; 
wire [7:0]      tx_power_atten    ;  
wire            tx_power_valid    ;
wire             tx_freq_config;
wire             rx_freq_config;
wire             rx_freq_switch_to_comm;

wire             tx_1P4G          ;
wire             tx_2P4G          ;
wire             tx_5P8G          ;
wire             rx_1P4G          ;
wire             rx_2P4G          ;
wire             rx_5P8G          ;

wire             tx_1P4G_apb      ;
wire             tx_2P4G_apb      ;
wire             tx_5P8G_apb      ;
wire             rx_1P4G_apb      ;
wire             rx_2P4G_apb      ;
wire             rx_5P8G_apb      ;
wire             freq_sw_override ;

wire             led_rgb_b_apb        ;
wire             led_rgb_g_apb        ;
wire             led_rgb_r_apb        ;
wire             led_red_apb          ;
wire             led_green_apb        ;
wire             led_blue_apb         ;
wire             led_yellow_apb       ;

//========================================================================
//  funcation des
//========================================================================
// assign RF_TR_CRTL = tr_sw_overide ? tr_sw_apb :  rf_tx_en; // T1R0
assign tx_1P4G       = rf_tx_en ? tx_1P4G_apb : 1'b0        ;
assign tx_2P4G       = rf_tx_en ? tx_2P4G_apb : 1'b0        ;
assign tx_5P8G       = rf_tx_en ? tx_5P8G_apb : 1'b0        ;
assign rx_1P4G       = rf_tx_en ? 1'b0        : rx_1P4G_apb ;
assign rx_2P4G       = rf_tx_en ? 1'b0        : rx_2P4G_apb ;
assign rx_5P8G       = rf_tx_en ? 1'b0        : rx_5P8G_apb ;

assign TDD_SYNC_DIR  = 1'b0 ;
assign AIR_SYNC_F    = 1'b0 ;
assign LED_RGB_B     = led_rgb_b_apb  ;
assign LED_RGB_G     = led_rgb_g_apb  ;
assign LED_RGB_R     = led_rgb_r_apb  ;
assign LED_RED       = led_red_apb    ;
assign LED_GREEN     = led_green_apb  ;
assign LED_BLUE      = led_blue_apb   ;
assign LED_YELLOW    = led_yellow_apb ;

assign VC1_LMT1      = freq_sw_override ? tx_1P4G_apb : tx_1P4G ;
assign VC1_LT2_N     = ~VC1_LMT1 ;
assign VC1_LT3       = VC1_LMT1  ;
assign VC1_LTR3      = freq_sw_override ? rx_1P4G_apb : rx_1P4G ;
assign VC1_LR1_N     = ~VC1_LTR3 ;
assign VC1_MTC0      = freq_sw_override ? tx_2P4G_apb : tx_2P4G ;
assign VC1_MTC1      = 1'b0 ;
assign VC1_MTC5      = freq_sw_override ? rx_2P4G_apb : rx_2P4G ;
assign VC1_MTC6      = VC1_MTC0 ; 
assign VC1_H_T1      = freq_sw_override ? tx_5P8G_apb : tx_5P8G ;
assign VC1_H_TXEN    = VC1_H_T1 ;
assign VC1_H_RXEN    = freq_sw_override ? rx_5P8G_apb : rx_5P8G ;

assign VC2_LMT1      = VC1_LMT1   ;
assign VC2_LT2_N     = VC1_LT2_N  ;
assign VC2_LT3       = VC1_LT3    ;
assign VC2_LTR3      = VC1_LTR3   ;
assign VC2_LR1_N     = VC1_LR1_N  ;
assign VC2_MTC0      = VC1_MTC0   ;
assign VC2_MTC1      = VC1_MTC1   ;
assign VC2_MTC5      = VC1_MTC5   ;
assign VC2_MTC6      = VC1_MTC6   ;
assign VC2_H_T1      = VC1_H_T1   ;
assign VC2_H_TXEN    = VC1_H_TXEN ;
assign VC2_H_RXEN    = VC1_H_RXEN ;

assign o_ad0_rx_gain_ctrl = {rx_agc_code[0],rx_agc_code[1]};
assign o_ad1_rx_gain_ctrl = {rx_agc_code[0],rx_agc_code[1]};
assign ctrl_in_0 = o_ad0_rx_gain_ctrl[0];
assign ctrl_in_1 = o_ad0_rx_gain_ctrl[1];
assign ctrl_in_2 = o_ad1_rx_gain_ctrl[0];
assign ctrl_in_3 = o_ad1_rx_gain_ctrl[1];
assign tx_lo_valid_mux = tx_lo_overide ? 1'b1 : gp1_active_dly[2] | gp2_active_dly[2]      ;
assign tx_lo_state_mux = tx_lo_overide ? tx_lo_apb : gp2_active_dly[2]      ;
//assign freq_band_idx_valid = gp2_active;
assign tx_power_valid   = gp2_active_dly[5];


always @(posedge clk_adc)  begin
    gp1_active_dly  <= {gp1_active_dly[4:0],gp1_active}; 
    gp2_active_dly  <= {gp2_active_dly[4:0],gp2_active}; 
end


//-----------------------------------------
//  test io
//-----------------------------------------
assign    s_ps_clk        = BRAM_PORTA_clk;
assign    s_ps_rst        = BRAM_PORTA_rst;
assign    s_ps_raddr      = {5'd0,BRAM_PORTA_addr[12:2]};
assign    s_ps_waddr      = {5'd0,BRAM_PORTA_addr[12:2]};
assign    s_ps_wdata      = BRAM_PORTA_din;
assign    BRAM_PORTA_dout = s_ps_rdata;
assign    s_ps_we         = BRAM_PORTA_en & BRAM_PORTA_we;
assign    s_ps_re         = BRAM_PORTA_en;

clk_gen u_clk_gen (
    .ps_clk              ( s_ps_clk       ) ,
    .ps_rst              ( s_ps_rst       ) ,
    .delay_clk           ( delay_clk      ) ,
    .clk_adc             ( clk_adc        ) ,
    .locked              ( locked         ) ,
    .clk_cfg_50m         ( clk_cfg_50m    ) ,
    .clk_cfg             ( clk_cfg        ) ,
    .clk_main_4x         ( clk_main_4x    ) ,
    .clk_main_2x         ( clk_main_2x    )
);

rst_gen u_rst_gen (
    .clk_cfg             ( clk_cfg            ) ,
    .clk_cfg_50m         ( clk_cfg_50m        ) ,
    .locked              ( locked             ) ,
    .clk_main_4x         ( clk_main_4x        ) ,
    .clk_main_2x         ( clk_main_2x        ) ,
    .clk_adc             ( clk_adc            ) ,
    .rst_clk_main_4x     ( rst_clk_main_4x    ) ,
    .rst_clk_main_2x     ( rst_clk_main_2x    ) ,
    .rst_clk_cfg_50m     ( rst_clk_cfg_50m    ) ,
    .rst_clk_cfg         ( rst_clk_cfg        ) ,
    .rst_clk_adc         ( rst_clk_adc        ) ,
    .rst_dma_rx_fifo_n   ( rst_dma_rx_fifo_n  ),
    .soft_rst_main_4x    ( soft_rst_zl        ) ,      
    .soft_rst_main_2x    ( soft_rst_ofdm      )  
);


phy_ad9361_inf u_phy_ad9361_inf(
      .clk_phy               (  clk_main_4x           ),
      .clk_inf               (  clk_main_2x           ),
      .rst_clk_phy           (  rst_clk_main_4x       ),
      .rst_clk_inf           (  rst_clk_main_2x       ),
      .rx_path_swap          (  1'b0                  ),
      .phy_tx_data_i0        (  phy_tx_data_i0        ) ,
      .phy_tx_data_q0        (  phy_tx_data_q0        ),
      .phy_tx_data_valid0    (  phy_tx_data_valid0    ),
      .phy_tx_data_i1        (  phy_tx_data_i1        ), 
      .phy_tx_data_q1        (  phy_tx_data_q1        ),
      .phy_tx_data_valid1    (  phy_tx_data_valid1    ),           
      .phy_rx_data_i0        (  phy_rx_data_i0        ),
      .phy_rx_data_q0        (  phy_rx_data_q0        ),
      .phy_rx_data_valid0    (  phy_rx_data_valid0    ),
      .phy_rx_data_i1        (  phy_rx_data_i1        ),
      .phy_rx_data_q1        (  phy_rx_data_q1        ),
      .phy_rx_data_valid1    (  phy_rx_data_valid1    ),      
      .inf_tx_data_i0        (  inf_tx_data_i0        ),
      .inf_tx_data_q0        (  inf_tx_data_q0        ),
      .inf_tx_data_valid0    (  inf_tx_data_valid0    ),    
      .inf_tx_data_i1        (  inf_tx_data_i1        ),
      .inf_tx_data_q1        (  inf_tx_data_q1        ),
      .inf_tx_data_valid1    (  inf_tx_data_valid1    ),               
      .inf_rx_data_i0        (  inf_rx_data_i0        ),
      .inf_rx_data_q0        (  inf_rx_data_q0        ),
      .inf_rx_data_i1        (  inf_rx_data_i1        ),
      .inf_rx_data_q1        (  inf_rx_data_q1        )
    );

 assign phy_tx_data_i1 = 12'd0;
 assign phy_tx_data_q1 = 12'd0;
 assign phy_tx_data_valid1 = phy_tx_data_valid0;


xlink_uav  u_xlink_uav(
    .clk                 ( clk_main_4x                 ),        
    .rst                 ( rst_clk_main_4x             ), 
    .o_rf_tx_en          (  rf_tx_en              ),   
    .o_rf_rx_en          (  rf_rx_en              ),   
    .o_gp1_active        (  gp1_active            ),   
    .o_gp2_active        (  gp2_active            ),   
//     .freq_band_idx      (  zl_freq_word           ), 
  //  .tx_power_level      (                        ), 
    .freq_band_idx_tx   (  freq_band_idx_tx     ), 
    .freq_band_idx_rx   (  freq_band_idx_rx     ),
    .o_tx_freq_config    ( tx_freq_config           ) ,
    .o_rx_freq_config    ( rx_freq_config           ) ,    
    .o_rx_freq_switch_to_comm    ( rx_freq_switch_to_comm           ) ,    
    .tx_power_level      (  tx_power_atten         ),     
    .phy_rx_rssi_ch0     (  agc_idx[15:08]       ), //
    .phy_rx_rssi_ch1     (  agc_idx[07:00]        ), //
    .phy_rx_rssi_valid   (  agc_idx_valid         ),
    .o_tdd_sync_irq      (  uio_int_1             ),
    .o_rx_time_out_irq     (  uio_int_2             ),
    .o_rx_agc_code      ( rx_agc_code             ),
    .o_rx_agc_code_1      (              ),
    .i_data_i           ( phy_rx_data_i0              ),  
    .i_data_q           ( phy_rx_data_q0              ), 
    .i_data_valid       ( phy_rx_data_valid0                    ), 
    .i_data_i_1         ( 12'd0              ),  
    .i_data_q_1         ( 12'd0              ), 
    .i_data_valid_1     ( phy_rx_data_valid1   ),         
    .o_data_i           ( phy_tx_data_i0               ),
    .o_data_q           ( phy_tx_data_q0               ),  
    .o_data_valid       ( phy_tx_data_valid0           ), 
    .s_axis_tx_tdata    ( tx_axis_mac_tdata       ),
    .s_axis_tx_tvalid   ( tx_axis_mac_tvalid      ),
    .s_axis_tx_tlast    ( tx_axis_mac_tlast       ),
    .s_axis_tx_tready   ( tx_axis_mac_tready      ),    
    .m_axis_rx_tdata    ( rx_axis_mac_tdata        ),
    .m_axis_rx_tvalid   ( rx_axis_mac_tvalid       ),
    .m_axis_rx_tlast    ( rx_axis_mac_tlast        ),
    .m_axis_rx_tready   ( rx_axis_mac_tready       ),     
    .pclk               ( s_ps_clk               ), 
    .presetn            ( ~s_ps_rst              ), 
    .paddr              ( APB_M_0_paddr          ), 
    .psel               ( psel_xlink             ), 
    .penable            ( APB_M_0_penable        ), 
    .pwrite             ( APB_M_0_pwrite         ), 
    .pwdata             ( APB_M_0_pwdata         ), 
    .prdata             ( prdata_xlink           )    


);

mac_eth_fifo  u_mac_eth_fifo
  (
   .clk_mac_tx           ( clk_main_4x              ) ,   
   .clk_mac_rx           ( clk_main_4x             ) ,   
   .rst_n_mac_tx         ( ~rst_clk_main_4x            ) ,
   .rst_n_mac_rx         ( ~rst_clk_main_4x            ) ,
   .rst_dma_rx_fifo_n    ( rst_dma_rx_fifo_n    ),
   .clk_dma              ( pl_clk               ) ,     
   .rst_n_dma            ( pl_clk_reset_n       ) ,   
    .dummy_eth_en        ( dummy_eth_en    ) ,
    .dummy_frame_len     ( dummy_frame_len    ) ,
    .dummy_frame_inter_num        ( dummy_frame_inter_num    ) ,     
   .tx_axis_dma_tdata    ( M_AXIS_MM2S_tdata    ) ,
   .tx_axis_dma_tkeep    ( M_AXIS_MM2S_tkeep    ) ,
   .tx_axis_dma_tvalid   ( M_AXIS_MM2S_tvalid   ) ,
   .tx_axis_dma_tlast    ( M_AXIS_MM2S_tlast    ) ,
   .tx_axis_dma_tready   ( M_AXIS_MM2S_tready   ) ,
   .tx_axis_mac_tdata    ( tx_axis_mac_tdata      ) ,
   .tx_axis_mac_tvalid   ( tx_axis_mac_tvalid     ) ,
   .tx_axis_mac_tlast    ( tx_axis_mac_tlast      ) ,
   .tx_axis_mac_tready   ( tx_axis_mac_tready     ) ,
   .rx_axis_mac_tdata    ( rx_axis_mac_tdata      ) ,
   .rx_axis_mac_tvalid   ( rx_axis_mac_tvalid     ) ,
   .rx_axis_mac_tlast    ( rx_axis_mac_tlast      ) ,
   .rx_axis_mac_tready   ( rx_axis_mac_tready     ) ,
   .rx_axis_dma_tdata   (  S_AXIS_S2MM_tdata     )  ,
   .rx_axis_dma_tkeep   (  S_AXIS_S2MM_tkeep     )  ,
   .rx_axis_dma_tvalid  (  S_AXIS_S2MM_tvalid    )  ,
   .rx_axis_dma_tlast   (  S_AXIS_S2MM_tlast     )  ,
   .rx_axis_dma_tready  (  S_AXIS_S2MM_tready    ) 
  );    
    
    
apb_arbit u_apb_arbit (
    .pclk                ( s_ps_clk ) ,
    .prst                ( s_ps_rst ) ,
    .APB_M_0_paddr       ( APB_M_0_paddr   ) ,
    .APB_M_0_penable     ( APB_M_0_penable ) ,
    .APB_M_0_prdata      ( APB_M_0_prdata  ) ,
    .APB_M_0_pready      ( APB_M_0_pready  ) ,
    .APB_M_0_psel        ( APB_M_0_psel    ) ,
    .APB_M_0_pslverr     ( APB_M_0_pslverr ) ,
    .APB_M_0_pwdata      ( APB_M_0_pwdata  ) ,
    .APB_M_0_pwrite      ( APB_M_0_pwrite  ) ,
    .psel_xlink          ( psel_xlink      ) ,
    .psel_ad9361          ( psel_ad9361      ) ,
    .prdata_xlink        ( prdata_xlink      ),
    .prdata_ad9361        ( prdata_ad9361      ),
    .dummy_eth_en        ( dummy_eth_en    ) ,
    .dummy_frame_len     ( dummy_frame_len    ) ,
    .dummy_frame_inter_num        ( dummy_frame_inter_num    ) ,    
    .tr_sw_apb           ( tr_sw_apb        ) ,
    .tr_sw_overide       ( tr_sw_overide        ) ,   
    .tx_lo_overide       ( tx_lo_overide    ),
    .tx_lo_apb           ( tx_lo_apb    ),     
    .soft_rst_zl         ( soft_rst_zl      ) ,
    .soft_rst_ofdm       ( soft_rst_ofdm      ),
    .tx_1P4G_apb         ( tx_1P4G_apb       ),
    .tx_2P4G_apb         ( tx_2P4G_apb       ),
    .tx_5P8G_apb         ( tx_5P8G_apb       ),
    .rx_1P4G_apb         ( rx_1P4G_apb       ),
    .rx_2P4G_apb         ( rx_2P4G_apb       ),
    .rx_5P8G_apb         ( rx_5P8G_apb       ),
    .freq_sw_override    ( freq_sw_override  ),
    .led_rgb_b_apb       ( led_rgb_b_apb     ),
    .led_rgb_g_apb       ( led_rgb_g_apb     ),
    .led_rgb_r_apb       ( led_rgb_r_apb     ),
    .led_red_apb         ( led_red_apb       ),
    .led_green_apb       ( led_green_apb     ),
    .led_blue_apb        ( led_blue_apb      ),
    .led_yellow_apb      ( led_yellow_apb    )        
);

ps_top u_ps_top (
    .APB_M_0_paddr           ( APB_M_0_paddr     ) ,
    .APB_M_0_penable         ( APB_M_0_penable   ) ,
    .APB_M_0_prdata          ( APB_M_0_prdata    ) ,
    .APB_M_0_pready          ( APB_M_0_pready    ) ,
    .APB_M_0_psel            ( APB_M_0_psel      ) ,
    .APB_M_0_pslverr         ( APB_M_0_pslverr   ) ,
    .APB_M_0_pwdata          ( APB_M_0_pwdata    ) ,
    .APB_M_0_pwrite          ( APB_M_0_pwrite    ) ,
    .APB_M_1_paddr           ( APB_M_1_paddr     ) ,
    .APB_M_1_penable         ( APB_M_1_penable   ) ,
    .APB_M_1_prdata          ( APB_M_1_prdata    ) ,
    .APB_M_1_pready          ( APB_M_1_pready    ) ,
    .APB_M_1_psel            ( APB_M_1_psel      ) ,
    .APB_M_1_pslverr         ( APB_M_1_pslverr   ) ,
    .APB_M_1_pwdata          ( APB_M_1_pwdata    ) ,
    .APB_M_1_pwrite          ( APB_M_1_pwrite    ) ,
    .BRAM_PORTA_0_addr       ( BRAM_PORTA_addr   ) ,
    .BRAM_PORTA_0_clk        ( BRAM_PORTA_clk    ) ,
    .BRAM_PORTA_0_din        ( BRAM_PORTA_din    ) ,
    .BRAM_PORTA_0_dout       ( BRAM_PORTA_dout   ) ,
    .BRAM_PORTA_0_en         ( BRAM_PORTA_en     ) ,
    .BRAM_PORTA_0_rst        ( BRAM_PORTA_rst    ) ,
    .BRAM_PORTA_0_we         ( BRAM_PORTA_we     ) ,
    .DDR_addr                ( DDR_addr          ) ,
    .DDR_ba                  ( DDR_ba            ) ,
    .DDR_cas_n               ( DDR_cas_n         ) ,
    .DDR_ck_n                ( DDR_ck_n          ) ,
    .DDR_ck_p                ( DDR_ck_p          ) ,
    .DDR_cke                 ( DDR_cke           ) ,
    .DDR_cs_n                ( DDR_cs_n          ) ,
    .DDR_dm                  ( DDR_dm            ) ,
    .DDR_dq                  ( DDR_dq            ) ,
    .DDR_dqs_n               ( DDR_dqs_n         ) ,
    .DDR_dqs_p               ( DDR_dqs_p         ) ,
    .DDR_odt                 ( DDR_odt           ) ,
    .DDR_ras_n               ( DDR_ras_n         ) ,
    .DDR_reset_n             ( DDR_reset_n       ) ,
    .DDR_we_n                ( DDR_we_n          ) ,
    .FIXED_IO_ddr_vrn        ( FIXED_IO_ddr_vrn  ) ,
    .FIXED_IO_ddr_vrp        ( FIXED_IO_ddr_vrp  ) ,
    .FIXED_IO_mio            ( FIXED_IO_mio      ) ,
    .FIXED_IO_ps_clk         ( FIXED_IO_ps_clk   ) ,
    .FIXED_IO_ps_porb        ( FIXED_IO_ps_porb  ) ,
    .FIXED_IO_ps_srstb       ( FIXED_IO_ps_srstb ) ,
    .M_AXIS_MM2S_0_tdata     ( M_AXIS_MM2S_tdata ) ,
    .M_AXIS_MM2S_0_tkeep     ( M_AXIS_MM2S_tkeep ) ,
    .M_AXIS_MM2S_0_tlast     ( M_AXIS_MM2S_tlast ) ,
    .M_AXIS_MM2S_0_tready    ( M_AXIS_MM2S_tready) ,
    .M_AXIS_MM2S_0_tvalid    ( M_AXIS_MM2S_tvalid) ,
    .S_AXIS_S2MM_0_tdata     ( S_AXIS_S2MM_tdata ) ,
    .S_AXIS_S2MM_0_tkeep     ( S_AXIS_S2MM_tkeep ) ,
    .S_AXIS_S2MM_0_tlast     ( S_AXIS_S2MM_tlast ) ,
    .S_AXIS_S2MM_0_tready    ( S_AXIS_S2MM_tready) ,
    .S_AXIS_S2MM_0_tvalid    ( S_AXIS_S2MM_tvalid) ,
    .FCLK_CLK0_0             ( pl_clk            ) , 
    .FCLK_RESET0_N_0         ( pl_clk_reset_n    ) ,
    .UART_0_rxd              ( PL_UART_rxd2      ) ,
    .UART_0_txd              ( PL_UART_txd2      ) ,
    .UART_1_rxd              ( PL_UART_rxd3      ) ,
    .UART_1_txd              ( PL_UART_txd3      ) ,
    .uio_int1                ( uio_int_1         ) ,  //interrupt 
    .uio_int2                ( uio_int_2         ) ,  //interrupt 
    .io_PL_LED               ( TDD_SYNC_F        ) 
);

wire          ad_axi_awvalid, ad_axi_awready, ad_axi_wvalid,  ad_axi_wready;
wire          ad_axi_bvalid,  ad_axi_bready,  ad_axi_arvalid, ad_axi_arready;
wire          ad_axi_rvalid,  ad_axi_rready;
wire [15:00]  ad_axi_awaddr,  ad_axi_araddr;
wire [02:00]  ad_axi_awprot,  ad_axi_arprot;
wire [31:00]  ad_axi_wdata,   ad_axi_rdata;
wire [03:00]  ad_axi_wstrb;
wire [01:00]  ad_axi_bresp,   ad_axi_rresp;

apb_to_axi_lite #(.ADDR_WIDTH(16)) u_apb_to_axi_lite (
    .pclk                    ( pl_clk                ),
    .presetn                 ( pl_clk_reset_n        ),
    .psel                    ( APB_M_1_psel          ),
    .penable                 ( APB_M_1_penable       ),
    .pwrite                  ( APB_M_1_pwrite        ),
    .paddr                   ( APB_M_1_paddr[15:00]  ),
    .pwdata                  ( APB_M_1_pwdata        ),
    .prdata                  ( APB_M_1_prdata        ),
    .pready                  ( APB_M_1_pready        ),
    .pslverr                 ( APB_M_1_pslverr       ),
    .m_axi_awvalid           ( ad_axi_awvalid        ),
    .m_axi_awaddr            ( ad_axi_awaddr         ),
    .m_axi_awprot            ( ad_axi_awprot         ),
    .m_axi_awready           ( ad_axi_awready        ),
    .m_axi_wvalid            ( ad_axi_wvalid         ),
    .m_axi_wdata             ( ad_axi_wdata          ),
    .m_axi_wstrb             ( ad_axi_wstrb          ),
    .m_axi_wready            ( ad_axi_wready         ),
    .m_axi_bvalid            ( ad_axi_bvalid         ),
    .m_axi_bresp             ( ad_axi_bresp          ),
    .m_axi_bready            ( ad_axi_bready         ),
    .m_axi_arvalid           ( ad_axi_arvalid        ),
    .m_axi_araddr            ( ad_axi_araddr         ),
    .m_axi_arprot            ( ad_axi_arprot         ),
    .m_axi_arready           ( ad_axi_arready        ),
    .m_axi_rvalid            ( ad_axi_rvalid         ),
    .m_axi_rdata             ( ad_axi_rdata          ),
    .m_axi_rresp             ( ad_axi_rresp          ),
    .m_axi_rready            ( ad_axi_rready         )
);

ad9361_top u_ad9361_top (
    .clk                  ( clk_cfg_50m            ) , // 50m , source s_ps_clk 100m
    .rst_clk              ( rst_clk_cfg_50m        ) ,
    .l_clk                ( clk_adc            ) , // output lvds : 160m
    .rst_l_clk            ( rst_clk_adc        ) ,
    .clk_tx_samp          ( clk_main_2x             ) , // lvds : 160m / 4 = 40m
    .clk_rx_samp          ( clk_main_2x             ) , // lvds : 160m / 4 = 40m
    .rst_clk_tx_samp      ( rst_clk_main_2x         ) ,
    .rst_clk_rx_samp      ( rst_clk_main_2x         ) ,
    .delay_clk            ( delay_clk              ),
     .pclk               ( s_ps_clk               ), 
     .prst               ( s_ps_rst              ), 
     .paddr              ( APB_M_0_paddr          ), 
     .psel               ( psel_ad9361             ), 
     .penable            ( APB_M_0_penable        ), 
     .pwrite             ( APB_M_0_pwrite         ), 
     .pwdata             ( APB_M_0_pwdata         ), 
     .prdata             ( prdata_ad9361           ) ,     
    .RX_D0_N              ( RX_D0_N            ) ,
    .RX_D0_P              ( RX_D0_P            ) ,
    .RX_D1_N              ( RX_D1_N            ) ,
    .RX_D1_P              ( RX_D1_P            ) ,
    .RX_D2_N              ( RX_D2_N            ) ,
    .RX_D2_P              ( RX_D2_P            ) ,
    .RX_D3_N              ( RX_D3_N            ) ,
    .RX_D3_P              ( RX_D3_P            ) ,
    .RX_D4_N              ( RX_D4_N            ) ,
    .RX_D4_P              ( RX_D4_P            ) ,
    .RX_D5_N              ( RX_D5_N            ) ,
    .RX_D5_P              ( RX_D5_P            ) ,
    .DATA_CLK_N           ( DATA_CLK_N         ) ,
    .DATA_CLK_P           ( DATA_CLK_P         ) ,
    .RX_FRAME_N           ( RX_FRAME_N         ) ,
    .RX_FRAME_P           ( RX_FRAME_P         ) ,
    .TX_D0_N              ( TX_D0_N            ) ,
    .TX_D0_P              ( TX_D0_P            ) ,
    .TX_D1_N              ( TX_D1_N            ) ,
    .TX_D1_P              ( TX_D1_P            ) ,
    .TX_D2_N              ( TX_D2_N            ) ,
    .TX_D2_P              ( TX_D2_P            ) ,
    .TX_D3_N              ( TX_D3_N            ) ,
    .TX_D3_P              ( TX_D3_P            ) ,
    .TX_D4_N              ( TX_D4_N            ) ,
    .TX_D4_P              ( TX_D4_P            ) ,
    .TX_D5_N              ( TX_D5_N            ) ,
    .TX_D5_P              ( TX_D5_P            ) ,
    .FB_CLK_N             ( FB_CLK_N           ) ,
    .FB_CLK_P             ( FB_CLK_P           ) ,
    .TX_FRAME_N           ( TX_FRAME_N         ) ,
    .TX_FRAME_P           ( TX_FRAME_P         ) ,
    .AD9361_TXNRX         ( AD9361_TXNRX       ) ,
    .AD9361_ENABLE        ( AD9361_ENABLE      ) ,
    .AD9361_EN_AGC        ( AD9361_EN_AGC      ) ,
    .AD9361_RST           ( AD9361_RST         ) ,
    .AD9361_SPI_CLK       ( AD9361_SPI_CLK     ) ,
    .AD9361_SPI_DO        ( AD9361_SPI_DO      ) ,
    .AD9361_SPI_DI        ( AD9361_SPI_DI      ) ,
    .AD9361_SPI_ENB       ( AD9361_SPI_ENB     ) ,
    .i_ps_clk             ( s_ps_clk           ) ,
    .i_ps_rst             ( s_ps_rst           ) ,
    .i_ps_raddr           ( s_ps_raddr         ) ,
    .i_ps_re              ( s_ps_re            ) ,
    .o_ps_rdata           ( s_ps_rdata         ) ,
    .i_ps_waddr           ( s_ps_waddr         ) ,
    .i_ps_wdata           ( s_ps_wdata         ) ,
    .i_ps_we              ( s_ps_we            ) ,
    .s_axi_aclk           ( pl_clk                  )  ,  // input           s_axi_aclk,
    .s_axi_aresetn        ( pl_clk_reset_n          )  ,  // input           s_axi_aresetn,
    .s_axi_awvalid        ( ad_axi_awvalid          )  ,
    .s_axi_awaddr         ( ad_axi_awaddr           )  ,
    .s_axi_awprot         ( ad_axi_awprot           )  ,
    .s_axi_awready        ( ad_axi_awready          )  ,
    .s_axi_wvalid         ( ad_axi_wvalid           )  ,
    .s_axi_wdata          ( ad_axi_wdata            )  ,
    .s_axi_wstrb          ( ad_axi_wstrb            )  ,
    .s_axi_wready         ( ad_axi_wready           )  ,
    .s_axi_bvalid         ( ad_axi_bvalid           )  ,
    .s_axi_bresp          ( ad_axi_bresp            )  ,
    .s_axi_bready         ( ad_axi_bready           )  ,
    .s_axi_arvalid        ( ad_axi_arvalid          )  ,
    .s_axi_araddr         ( ad_axi_araddr           )  ,
    .s_axi_arprot         ( ad_axi_arprot           )  ,
    .s_axi_arready        ( ad_axi_arready          )  ,
    .s_axi_rvalid         ( ad_axi_rvalid           )  ,
    .s_axi_rdata          ( ad_axi_rdata            )  ,
    .s_axi_rresp          ( ad_axi_rresp            )  ,
    .s_axi_rready         ( ad_axi_rready           )  ,
    .tx_lo_valid          ( tx_lo_valid_mux        ) ,
    .tx_lo_state          ( tx_lo_state_mux        ) ,
    .tx_freq_word         ( 'd0)  ,
    .rx_freq_word         ( 'd0)  ,
    .tx_freq_config         ( tx_freq_config           ) ,
    .rx_freq_config         ( rx_freq_config           ) ,
    .rx_freq_switch_to_comm  ( rx_freq_switch_to_comm           ) ,
    .zl_freq_word_valid   ( 1'b0     ) ,
    .zl_freq_level        ( zl_freq_ready_n          ) ,
    .tx_power_atten       ( {1'b0,tx_power_atten}         ) ,
    .tx_power_valid       ( tx_power_valid          ),
    .agc_idx              ( agc_idx                ),
    .agc_idx_valid        ( agc_idx_valid          ),
    .o_s_rx_i0            ( inf_rx_data_i0             ) , // AD9361 rx
    .o_s_rx_q0            ( inf_rx_data_q0             ) , // AD9361 rx
    .o_s_rx_i1            ( inf_rx_data_i1            ) ,
    .o_s_rx_q1            ( inf_rx_data_q1            ) ,
    .i_s_tx_i0            ( /*inf_tx_data_i0*/'d0            ) , // AD9361 tx 
    .i_s_tx_q0            ( /*inf_tx_data_q0*/'d0            ) , // AD9361 tx 
    .i_s_tx_i1            ( /*inf_tx_data_i1*/'d0            ) , // AD9361 tx 
    .i_s_tx_q1            ( /*inf_tx_data_q1*/'d0            )  // AD9361 tx     
);




//===================================
// fpga debug
//===================================

(* MARK_DEBUG="true" *)reg           M_AXIS_MM2S_tlast_d    ;
(* MARK_DEBUG="true" *)reg           M_AXIS_MM2S_tready_d   ;
(* MARK_DEBUG="true" *)reg           M_AXIS_MM2S_tvalid_d   ;

(* MARK_DEBUG="true" *)reg           S_AXIS_S2MM_tlast_d    ;
(* MARK_DEBUG="true" *)reg           S_AXIS_S2MM_tready_d   ;
(* MARK_DEBUG="true" *)reg           S_AXIS_S2MM_tvalid_d   ;
(* MARK_DEBUG="true" *)reg [11:00]  phy_tx_data_i0_d    ;
(* MARK_DEBUG="true" *)reg [11:00]  phy_tx_data_q0_d    ;
(* MARK_DEBUG="true" *)reg          phy_tx_data_valid0_d;
always @(posedge clk_main_4x)
begin
phy_tx_data_i0_d     <= phy_tx_data_i0     ;     
phy_tx_data_q0_d     <= phy_tx_data_q0     ;     
phy_tx_data_valid0_d <= phy_tx_data_valid0 ;

end

always @(posedge pl_clk)
begin
M_AXIS_MM2S_tlast_d    <=  M_AXIS_MM2S_tlast  ;
M_AXIS_MM2S_tready_d   <=  M_AXIS_MM2S_tready ;
M_AXIS_MM2S_tvalid_d   <=  M_AXIS_MM2S_tvalid ;

S_AXIS_S2MM_tlast_d    <=  S_AXIS_S2MM_tlast  ; 
S_AXIS_S2MM_tready_d   <=  S_AXIS_S2MM_tready ; 
S_AXIS_S2MM_tvalid_d   <=  S_AXIS_S2MM_tvalid ; 
end


endmodule

