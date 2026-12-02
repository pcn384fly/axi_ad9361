`timescale 1ns/1ps
module  ad9361_top #(
    parameter MODE_LVDS = 1,
    parameter MODE_1R1T = 0
) (
    input               clk                 ,
    input               rst_clk             ,
    output              l_clk               ,
    input               rst_l_clk           ,
    input               clk_tx_samp         ,
    input               rst_clk_tx_samp     ,
    input               clk_rx_samp         ,
    input               rst_clk_rx_samp     ,
    input               delay_clk           ,
    // APB
    input               pclk                ,
    input               prst                ,
    input               penable             ,
    input   [31:00]     paddr               ,
    input               pwrite              ,
    input   [31:00]     pwdata              ,
    input               psel                ,
    output  [31:00]     prdata              ,
    // AD9361
    input               RX_D0_N             ,
    input               RX_D0_P             ,
    input               RX_D1_N             ,
    input               RX_D1_P             ,
    input               RX_D2_N             ,
    input               RX_D2_P             ,
    input               RX_D3_N             ,
    input               RX_D3_P             ,
    input               RX_D4_N             ,
    input               RX_D4_P             ,
    input               RX_D5_N             ,
    input               RX_D5_P             ,
    input               DATA_CLK_N          ,
    input               DATA_CLK_P          ,
    input               RX_FRAME_N          ,
    input               RX_FRAME_P          ,
    output              TX_D0_N             ,
    output              TX_D0_P             ,
    output              TX_D1_N             ,
    output              TX_D1_P             ,
    output              TX_D2_N             ,
    output              TX_D2_P             ,
    output              TX_D3_N             ,
    output              TX_D3_P             ,
    output              TX_D4_N             ,
    output              TX_D4_P             ,
    output              TX_D5_N             ,
    output              TX_D5_P             ,
    output              FB_CLK_N            ,
    output              FB_CLK_P            ,
    output              TX_FRAME_N          ,
    output              TX_FRAME_P          ,
    output              AD9361_TXNRX        ,
    output              AD9361_ENABLE       ,
    output              AD9361_EN_AGC       ,
    output              AD9361_RST          ,
    output              AD9361_SPI_CLK      ,
    input               AD9361_SPI_DO       ,
    output              AD9361_SPI_DI       ,
    output              AD9361_SPI_ENB      ,
    // axi_bram          
    input               i_ps_clk            ,
    input               i_ps_rst            ,
    input   [15:0]      i_ps_raddr          ,
    input               i_ps_re             ,
    output  [31:0]      o_ps_rdata          ,
    input   [15:0]      i_ps_waddr          ,
    input   [31:0]      i_ps_wdata          ,
    input               i_ps_we             ,
    // axi
    input               s_axi_aclk         ,
    input               s_axi_aresetn      ,
    input               s_axi_awvalid      ,
    input   [15:00]     s_axi_awaddr       ,
    input   [02:00]     s_axi_awprot       ,
    output              s_axi_awready      ,
    input               s_axi_wvalid       ,
    input   [31:00]     s_axi_wdata        ,
    input   [03:00]     s_axi_wstrb        ,
    output              s_axi_wready       ,
    output              s_axi_bvalid       ,
    output  [01:00]     s_axi_bresp        ,
    input               s_axi_bready       ,
    input               s_axi_arvalid      ,
    input   [15:00]     s_axi_araddr       ,
    input   [02:00]     s_axi_arprot       ,
    output              s_axi_arready      ,
    output              s_axi_rvalid       ,
    output  [31:00]     s_axi_rdata        ,
    output  [01:00]     s_axi_rresp        ,
    input               s_axi_rready       ,
    // ctrl
    input               tx_lo_valid         ,
    input               tx_lo_state         ,
    output              tx_lo_finish        ,
    // input   [07:00]     zl_freq_word        ,
    input   [05:00]     tx_freq_word        , // from which domain ?
    input   [05:00]     rx_freq_word        , // from which domain ?
    input               zl_freq_word_valid  , // from which domain ?
    output              zl_freq_level       ,
    input               tx_freq_config         ,
    input               rx_freq_config         ,
    input               rx_freq_switch_to_comm ,
    output              freq_change_finish     ,
    input               tx_power_valid      , // sync
    input   [08:00]     tx_power_atten      , // sync
    output              tx_power_finish     ,
    output  [15:00]     agc_idx             , // {reg109,reg10c}
    output              agc_idx_valid       ,
    // BB_interface
    output wire  [11:0]    o_s_rx_i0        , // AD9361 rx , to BB
    output wire  [11:0]    o_s_rx_q0        , // AD9361 rx , to BB
    output wire  [11:0]    o_s_rx_i1        ,
    output wire  [11:0]    o_s_rx_q1        ,
    input  wire  [11:0]    i_s_tx_i0        , // AD9361 tx , from BB
    input  wire  [11:0]    i_s_tx_q0        , // AD9361 tx , from BB
    input  wire  [11:0]    i_s_tx_i1        ,
    input  wire  [11:0]    i_s_tx_q1           
);
////////////////////////////////////////////////////
// wire               pclk           ;
// wire               prst           ;
// wire               penable        ;
// wire   [31:00]     paddr          ;
// wire               pwrite         ;
// wire   [31:00]     pwdata         ;
// wire               psel           ;
// wire   [31:00]     prdata         ;

// wire                 tx_lo_finish  ;
// wire   [05:00]       tx_freq_word  ;
// wire   [05:00]       rx_freq_word  ;

// wire                 tx_freq_config          ;
// wire                 rx_freq_config          ;
// wire                 rx_freq_switch_to_comm  ;
// wire                 freq_change_finish      ;
// wire                 tx_power_valid          ;
// wire   [08:00]       tx_power_atten          ;
// wire                 tx_power_finish         ;
// wire   [15:00]       agc_idx                 ;
// wire                 agc_idx_valid           ;

// assign pclk    = 'd0;
// assign prst    = 'd0;
// assign penable = 'd0;
// assign paddr   = 'd0;
// assign pwrite  = 'd0;
// assign pwdata  = 'd0;
// assign psel    = 'd0;

// assign tx_freq_word = 'd0;
// assign rx_freq_word = 'd0;

// assign tx_freq_config          = 'd0;
// assign rx_freq_config          = 'd0;
// assign rx_freq_switch_to_comm  = 'd0;
// assign tx_power_valid          = 'd0;
// assign tx_power_atten          = 'd0;

////////////////////////////////////////////////////

//========================================================================================
//  funcation des     
//======================================================================================== 

wire    [11:00]     i_ad_rx_data  ;
wire    [11:00]     o_ad_tx_data  ;

wire                o_ad_txnrx    ;
wire                o_ad_enable   ;
wire                o_ad_enagc    ;
wire                o_ad_rst      ;
wire                pl_spi_clk    ;
wire                pl_spi_miso   ;
wire                pl_spi_mosi   ;
wire                pl_spi_cs     ;

wire    [05:00]     rx_data_in_p  ;
wire    [05:00]     rx_data_in_n  ;
wire    [05:00]     tx_data_out_p ;
wire    [05:00]     tx_data_out_n ;

//register generation
wire    [15:0]      userreg_0x0010;
wire    [15:0]      userreg_0x0011;
wire    [15:0]      userreg_0x0012;
wire    [15:0]      userreg_0x0013;
wire    [15:0]      userreg_0x0014;
wire    [15:0]      userreg_0x0020;
wire    [15:0]      userreg_0x0024;
wire    [31:0]      userreg_0x0025;
wire    [31:0]      userreg_0x0026;

wire    [31:0]      monitor_0x0080;
wire    [15:0]      monitor_0x0082;
wire    [31:0]      monitor_0x0083;
wire    [15:0]      monitor_0x0090;
wire    [15:0]      monitor_0x0091;

//ad spi interface    
wire                s_ad_spi_re;
wire                s_ad_spi_we;
wire    [9:0]       s_ad_spi_rw_addr;
wire    [7:0]       s_ad_spi_wdata;
wire    [7:0]       s_ad_spi_rdata;
wire    [7:0]       s_ad_spi_result;
reg     [4:0]       arm_valid_dly  ;

wire                arm_valid       ;
wire    [23:00]     arm_cfg_data    ;
wire    [07:00]     spi_read_data   ;

// AD9361
wire    [11:0]      s_rx_i0;
wire    [11:0]      s_rx_q0;
wire    [11:0]      s_rx_i1;
wire    [11:0]      s_rx_q1;

wire    [11:0]      s_tx_i0;
wire    [11:0]      s_tx_q0;
wire    [11:0]      s_tx_i1;
wire    [11:0]      s_tx_q1;

wire    [56:00]     fpga_dna         ;
wire                fpga_dna_vld     ;
wire                fpga_dna_match   ;
wire                fpga_dna_match_sync ;

// ad9361 data interface : ddr
reg   [11:00]    data_Q1, data_I1, data_Q0, data_I0;
reg              dac_valid   ;
reg   [47:0]     dac_data    ;

wire              adc_valid    ;
wire  [47:0]      adc_data     ;
wire              adc_status   ;

// adi
wire           enable          ;
wire           txnrx           ;
wire           dac_sync_in     ;
wire           dac_sync_out    ;
wire           tdd_sync        ;
wire           tdd_sync_cntr   ;
wire           gps_pps         ;
wire           gps_pps_irq     ;
// wire           delay_clk       ;
wire           rst             ;
wire           adc_enable_i0   ;
wire           adc_valid_i0    ;
wire [15:00]   adc_data_i0     ;
wire           adc_enable_q0   ;
wire           adc_valid_q0    ;
wire [15:00]   adc_data_q0     ;
wire           adc_enable_i1   ;
wire           adc_valid_i1    ;
wire [15:00]   adc_data_i1     ;
wire           adc_enable_q1   ;
wire           adc_valid_q1    ;
wire [15:00]   adc_data_q1     ;
wire           adc_dovf        ; // input 
wire           adc_r1_mode     ;
wire           dac_enable_i0   ;
wire           dac_valid_i0    ;
wire [15:00]   dac_data_i0     ; // input
wire           dac_enable_q0   ;
wire           dac_valid_q0    ;
wire [15:00]   dac_data_q0     ; // input
wire           dac_enable_i1   ;
wire           dac_valid_i1    ;
wire [15:00]   dac_data_i1     ; // input
wire           dac_enable_q1   ;
wire           dac_valid_q1    ;
wire [15:00]   dac_data_q1     ; // input
wire           dac_dunf        ; // input
wire           dac_r1_mode     ;

wire           up_enable       ;
wire           up_txnrx        ;
wire [31:00]   up_dac_gpio_in  ;
wire [31:00]   up_dac_gpio_out ;
wire [31:00]   up_adc_gpio_in  ;
wire [31:00]   up_adc_gpio_out ;

assign dac_sync_in    = 1'b0  ;
assign tdd_sync       = 1'b0  ;
assign gps_pps        = 1'b0  ;
// assign delay_clk      = 1'b0  ;
assign adc_dovf       = 1'b0  ;
assign dac_data_i0    = {s_tx_i0, 4'd0} ;
assign dac_data_q0    = {s_tx_q0, 4'd0} ;
assign dac_data_i1    = {s_tx_i1, 4'd0} ;
assign dac_data_q1    = {s_tx_q1, 4'd0} ;
assign dac_dunf       = 1'b0  ;
assign up_enable      = 1'b0  ;
assign up_txnrx       = 1'b0  ;
assign up_dac_gpio_in = 31'd0 ;
assign up_adc_gpio_in = 31'd0 ;


assign s_rx_q0 = data_Q0 ;
assign s_rx_i0 = data_I0 ;
assign s_rx_q1 = data_Q1 ;
assign s_rx_i1 = data_I1 ;

always @(posedge l_clk ) begin
    if(adc_valid_i0 == 'b1) begin
        data_Q1 <= adc_data_q1[11:00] ;
        data_I1 <= adc_data_i1[11:00] ;
        data_Q0 <= adc_data_q0[11:00] ;
        data_I0 <= adc_data_i0[11:00] ;
    end
    else begin
        data_Q0 <= data_Q0;
        data_I0 <= data_I0;
        data_Q1 <= data_Q1;
        data_I1 <= data_I1;        
    end
end

get_dna_port u_get_dna_port (
    .clk       ( i_ps_clk     ),
    .rst       ( i_ps_rst     ),
    .dna       ( fpga_dna     ),
    .dna_vld   ( fpga_dna_vld )
);
assign monitor_0x0080 = fpga_dna[31:00];
assign monitor_0x0083 = {fpga_dna_vld, 6'd0, fpga_dna[56:32]};
assign fpga_dna_match = fpga_dna_vld && userreg_0x0025 == fpga_dna[31:00] && userreg_0x0026[24:00] == fpga_dna[56:32];


// ad9361 control signal generation 

assign  o_ad_txnrx          =   userreg_0x0020[0];    
assign  o_ad_enable         =   userreg_0x0020[1];                 
assign  o_ad_enagc          =   userreg_0x0020[2];    
assign  o_ad_rst            =   userreg_0x0020[3];    

// ad spi interface   
assign  s_ad_spi_re     =   userreg_0x0010[0];
assign  s_ad_spi_we     =   userreg_0x0010[1];
assign  s_ad_spi_rw_addr=   userreg_0x0011[9:0];
assign  s_ad_spi_wdata  =   userreg_0x0012[7:0];
assign  monitor_0x0090  =   {8'd0,spi_read_data};

assign  arm_valid       =  |arm_valid_dly;
assign  arm_cfg_data    =  s_ad_spi_re ? {6'd0, s_ad_spi_rw_addr, 8'd0}                :
                           s_ad_spi_we ? {6'b100000, s_ad_spi_rw_addr, s_ad_spi_wdata} :
                                         24'd0;

always @(posedge i_ps_clk ) begin
    if(i_ps_rst)
        arm_valid_dly <= 5'd0;
    else
        arm_valid_dly <= {arm_valid_dly[4:1], s_ad_spi_re|s_ad_spi_we};
end

assign s_tx_i0       = i_s_tx_i0 ; //
assign s_tx_i1       = i_s_tx_i1 ; //
assign s_tx_q0       = i_s_tx_q0 ; //
assign s_tx_q1       = i_s_tx_q1 ; //

// assign s_tx_i0 = {12{fpga_dna_match_sync == 'b1}} & i_s_tx_i0 ;
// assign s_tx_i1 = {12{fpga_dna_match_sync == 'b1}} & i_s_tx_i1 ;
// assign s_tx_q0 = {12{fpga_dna_match_sync == 'b1}} & i_s_tx_q0 ;
// assign s_tx_q1 = {12{fpga_dna_match_sync == 'b1}} & i_s_tx_q1 ;

assign o_s_rx_i0 = s_rx_i0 ;
assign o_s_rx_q0 = s_rx_q0 ;
assign o_s_rx_i1 = s_rx_i1 ;
assign o_s_rx_q1 = s_rx_q1 ;

reg_inf u_reg_inf (
    .i_clk(i_ps_clk),
    .i_rst(i_ps_rst),
    .i_raddr(i_ps_raddr),
    .i_re(i_ps_re),
    .o_rdata(o_ps_rdata),    
    .i_waddr(i_ps_waddr),
    .i_wdata(i_ps_wdata),
    .i_we(i_ps_we),
    //reg info
    .userreg_0x0010(userreg_0x0010), // ad9361 spi
    .userreg_0x0011(userreg_0x0011), // ad9361 spi
    .userreg_0x0012(userreg_0x0012), // ad9361 spi
    .userreg_0x0013(userreg_0x0013), // tune
    .userreg_0x0014(userreg_0x0014), // 
    .userreg_0x0020(userreg_0x0020), // ad9361 io ctrl
    .userreg_0x0024(userreg_0x0024), // 
    .userreg_0x0025(userreg_0x0025), // fpga_dna[31:00]
    .userreg_0x0026(userreg_0x0026), // fpga_dna[56:32]
    
    .monitor_0x0080(monitor_0x0080), // 
    .monitor_0x0082(monitor_0x0082), // tune
    .monitor_0x0083(monitor_0x0083), // 
    .monitor_0x0090(monitor_0x0090), // ad9361 read_back_data
    .monitor_0x0091(monitor_0x0091)
);

ad9361_spi_mux u_ad9361_spi_mux(
    .pclk                ( pclk          ),
    .prst                ( prst          ),
    .penable             ( penable       ),
    .paddr               ( paddr         ),
    .pwrite              ( pwrite        ),
    .pwdata              ( pwdata        ),
    .psel                ( psel          ),
    .prdata              ( prdata        ),
    .clk                 ( clk           ),
    .rst                 ( rst_clk       ),
    .spi_clk             ( pl_spi_clk    ),
    .spi_miso            ( pl_spi_miso   ),
    .spi_mosi            ( pl_spi_mosi   ),
    .spi_csn             ( pl_spi_cs     ),   
    .tx_lo_valid         ( tx_lo_valid   ), // sync
    .tx_lo_state         ( tx_lo_state   ), // sync
    .tx_lo_finish        ( tx_lo_finish  ),
    .tx_freq_word        ( tx_freq_word       ), // from which domain ?
    .rx_freq_word        ( rx_freq_word       ), // from which domain ?
    .zl_freq_word_valid  ( zl_freq_word_valid ), // from which domain ?
    .zl_freq_level       ( zl_freq_level      ),
    .tx_freq_config         ( tx_freq_config         ),
    .rx_freq_config         ( rx_freq_config         ),
    .rx_freq_switch_to_comm ( rx_freq_switch_to_comm ),
    .freq_change_finish     ( freq_change_finish     ),
    .tx_power_valid      ( tx_power_valid     ), // sync
    .tx_power_atten      ( tx_power_atten     ), // sync
    .tx_power_finish     ( tx_power_finish    ),
    .agc_idx             ( agc_idx       ),
    .agc_idx_valid       ( agc_idx_valid ),
    .arm_valid           ( arm_valid     ),
    .arm_cfg_data        ( arm_cfg_data  ),
    .spi_read_latch      ( spi_read_data )
);

assign AD9361_TXNRX   = o_ad_txnrx    ;
assign AD9361_ENABLE  = o_ad_enable   ;
assign AD9361_EN_AGC  = o_ad_enagc    ;
assign AD9361_RST     = o_ad_rst      ;

assign pl_spi_miso    = AD9361_SPI_DO ;
assign AD9361_SPI_CLK = pl_spi_clk    ;
assign AD9361_SPI_DI  = pl_spi_mosi   ;
assign AD9361_SPI_ENB = pl_spi_cs     ;


generate
if (MODE_LVDS == 0) begin
//===========================================
// ad9361 data interface : cmos ddr
//===========================================
assign i_ad_rx_data  = {RX_D5_P, RX_D5_N, RX_D4_P, RX_D4_N, RX_D3_P, RX_D3_N, RX_D2_P, RX_D2_N, RX_D1_P, RX_D1_N, RX_D0_P, RX_D0_N};

assign TX_D0_N = o_ad_tx_data[0]  ; 
assign TX_D0_P = o_ad_tx_data[1]  ; 
assign TX_D1_N = o_ad_tx_data[2]  ; 
assign TX_D1_P = o_ad_tx_data[3]  ; 
assign TX_D2_N = o_ad_tx_data[4]  ; 
assign TX_D2_P = o_ad_tx_data[5]  ; 
assign TX_D3_N = o_ad_tx_data[6]  ; 
assign TX_D3_P = o_ad_tx_data[7]  ; 
assign TX_D4_N = o_ad_tx_data[8]  ; 
assign TX_D4_P = o_ad_tx_data[9]  ; 
assign TX_D5_N = o_ad_tx_data[10] ; 
assign TX_D5_P = o_ad_tx_data[11] ;

end else begin
//===========================================
// ad9361 data interface : lvds
//===========================================
assign rx_data_in_p = {RX_D5_P, RX_D4_P, RX_D3_P, RX_D2_P, RX_D1_P, RX_D0_P}; 
assign rx_data_in_n = {RX_D5_N, RX_D4_N, RX_D3_N, RX_D2_N, RX_D1_N, RX_D0_N};

assign TX_D0_N = tx_data_out_n[0]  ; 
assign TX_D0_P = tx_data_out_p[0]  ; 
assign TX_D1_N = tx_data_out_n[1]  ; 
assign TX_D1_P = tx_data_out_p[1]  ; 
assign TX_D2_N = tx_data_out_n[2]  ; 
assign TX_D2_P = tx_data_out_p[2]  ; 
assign TX_D3_N = tx_data_out_n[3]  ; 
assign TX_D3_P = tx_data_out_p[3]  ; 
assign TX_D4_N = tx_data_out_n[4]  ; 
assign TX_D4_P = tx_data_out_p[4]  ; 
assign TX_D5_N = tx_data_out_n[5] ; 
assign TX_D5_P = tx_data_out_p[5] ;

wire           rx_clk_in    ;
wire           rx_frame_in  ;
wire   [11:0]  rx_data_in   ;
wire           tx_clk_out   ;
wire           tx_frame_out ;
wire   [11:0]  tx_data_out  ;

assign rx_clk_in   = 'd0;
assign rx_frame_in = 'd0;
assign rx_data_in  = 12'd0;

axi_ad9361 #(
  .ID (0),
  .MODE_1R1T (0),
  .FPGA_TECHNOLOGY (1),
  .CMOS_OR_LVDS_N (0),
  .TDD_DISABLE (1),
  .PPS_RECEIVER_ENABLE (0),
  .DAC_IODELAY_ENABLE (0),
  .DAC_DDS_DISABLE (1),
  .DAC_IQCORRECTION_DISABLE (1),
  .ADC_DATAFORMAT_DISABLE (1),
  .ADC_DCFILTER_DISABLE (1),
  .ADC_IQCORRECTION_DISABLE (1),
  .USE_SSI_CLK (1),
  .MIMO_ENABLE (0),
  .DELAY_REFCLK_FREQUENCY (200)
) u_axi_ad9361 (
  .rx_clk_in_p        ( DATA_CLK_P      ),      // input wire rx_clk_in_p
  .rx_clk_in_n        ( DATA_CLK_N      ),      // input wire rx_clk_in_n
  .rx_frame_in_p      ( RX_FRAME_P      ),      // input wire rx_frame_in_p
  .rx_frame_in_n      ( RX_FRAME_N      ),      // input wire rx_frame_in_n
  .rx_data_in_p       ( rx_data_in_p    ),      // input wire [5 : 0] rx_data_in_p
  .rx_data_in_n       ( rx_data_in_n    ),      // input wire [5 : 0] rx_data_in_n
  .rx_clk_in          ( rx_clk_in       ),
  .rx_frame_in        ( rx_frame_in     ),
  .rx_data_in         ( rx_data_in      ),
  .tx_clk_out_p       ( FB_CLK_P        ),      // output wire tx_clk_out_p
  .tx_clk_out_n       ( FB_CLK_N        ),      // output wire tx_clk_out_n
  .tx_frame_out_p     ( TX_FRAME_P      ),      // output wire tx_frame_out_p
  .tx_frame_out_n     ( TX_FRAME_N      ),      // output wire tx_frame_out_n
  .tx_data_out_p      ( tx_data_out_p   ),      // output wire [5 : 0] tx_data_out_p
  .tx_data_out_n      ( tx_data_out_n   ),      // output wire [5 : 0] tx_data_out_n
  .tx_clk_out         ( tx_clk_out      ),
  .tx_frame_out       ( tx_frame_out    ),
  .tx_data_out        ( tx_data_out     ),
  .enable             ( enable          ),      // output wire enable
  .txnrx              ( txnrx           ),      // output wire txnrx
  .dac_sync_in        ( dac_sync_in     ),      // input wire dac_sync_in
  .dac_sync_out       ( dac_sync_out    ),      // output wire dac_sync_out
  .tdd_sync           ( tdd_sync        ),      // input wire tdd_sync
  .tdd_sync_cntr      ( tdd_sync_cntr   ),      // output wire tdd_sync_cntr
  .gps_pps            ( gps_pps         ),      // input wire gps_pps
  .gps_pps_irq        ( gps_pps_irq     ),      // output wire gps_pps_irq
  .delay_clk          ( delay_clk       ),      // input wire delay_clk
  .l_clk              ( l_clk           ),      // output wire l_clk
  .clk                ( l_clk           ),      // input wire clk
  .rst                ( rst             ),      // output wire rst
  .adc_enable_i0      ( adc_enable_i0   ),      // output wire adc_enable_i0
  .adc_valid_i0       ( adc_valid_i0    ),      // output wire adc_valid_i0
  .adc_data_i0        ( adc_data_i0     ),      // output wire [15:00] adc_data_i0
  .adc_enable_q0      ( adc_enable_q0   ),      // output wire adc_enable_q0
  .adc_valid_q0       ( adc_valid_q0    ),      // output wire adc_valid_q0
  .adc_data_q0        ( adc_data_q0     ),      // output wire [15:00] adc_data_q0
  .adc_enable_i1      ( adc_enable_i1   ),      // output wire adc_enable_i1
  .adc_valid_i1       ( adc_valid_i1    ),      // output wire adc_valid_i1
  .adc_data_i1        ( adc_data_i1     ),      // output wire [15:00] adc_data_i1
  .adc_enable_q1      ( adc_enable_q1   ),      // output wire adc_enable_q1
  .adc_valid_q1       ( adc_valid_q1    ),      // output wire adc_valid_q1
  .adc_data_q1        ( adc_data_q1     ),      // output wire [15:00] adc_data_q1
  .adc_dovf           ( adc_dovf        ),      // input wire adc_dovf
  .adc_r1_mode        ( adc_r1_mode     ),      // output wire adc_r1_mode
  .dac_enable_i0      ( dac_enable_i0   ),      // output wire dac_enable_i0
  .dac_valid_i0       ( dac_valid_i0    ),      // output wire dac_valid_i0
  .dac_data_i0        ( dac_data_i0     ),      // input wire [15:00] dac_data_i0
  .dac_enable_q0      ( dac_enable_q0   ),      // output wire dac_enable_q0
  .dac_valid_q0       ( dac_valid_q0    ),      // output wire dac_valid_q0
  .dac_data_q0        ( dac_data_q0     ),      // input wire [15:00] dac_data_q0
  .dac_enable_i1      ( dac_enable_i1   ),      // output wire dac_enable_i1
  .dac_valid_i1       ( dac_valid_i1    ),      // output wire dac_valid_i1
  .dac_data_i1        ( dac_data_i1     ),      // input wire [15:00] dac_data_i1
  .dac_enable_q1      ( dac_enable_q1   ),      // output wire dac_enable_q1
  .dac_valid_q1       ( dac_valid_q1    ),      // output wire dac_valid_q1
  .dac_data_q1        ( dac_data_q1     ),      // input wire [15:00] dac_data_q1
  .dac_dunf           ( dac_dunf        ),      // input wire dac_dunf
  .dac_r1_mode        ( dac_r1_mode     ),      // output wire dac_r1_mode
  .s_axi_aclk         ( s_axi_aclk      ),      // input wire s_axi_aclk
  .s_axi_aresetn      ( s_axi_aresetn   ),      // input wire s_axi_aresetn
  .s_axi_awvalid      ( s_axi_awvalid   ),      // input wire s_axi_awvalid
  .s_axi_awaddr       ( s_axi_awaddr    ),      // input wire [15:00] s_axi_awaddr
  .s_axi_awprot       ( s_axi_awprot    ),      // input wire [2 : 0] s_axi_awprot
  .s_axi_awready      ( s_axi_awready   ),      // output wire s_axi_awready
  .s_axi_wvalid       ( s_axi_wvalid    ),      // input wire s_axi_wvalid
  .s_axi_wdata        ( s_axi_wdata     ),      // input wire [31 : 0] s_axi_wdata
  .s_axi_wstrb        ( s_axi_wstrb     ),      // input wire [3 : 0] s_axi_wstrb
  .s_axi_wready       ( s_axi_wready    ),      // output wire s_axi_wready
  .s_axi_bvalid       ( s_axi_bvalid    ),      // output wire s_axi_bvalid
  .s_axi_bresp        ( s_axi_bresp     ),      // output wire [1 : 0] s_axi_bresp
  .s_axi_bready       ( s_axi_bready    ),      // input wire s_axi_bready
  .s_axi_arvalid      ( s_axi_arvalid   ),      // input wire s_axi_arvalid
  .s_axi_araddr       ( s_axi_araddr    ),      // input wire [15:00] s_axi_araddr
  .s_axi_arprot       ( s_axi_arprot    ),      // input wire [2 : 0] s_axi_arprot
  .s_axi_arready      ( s_axi_arready   ),      // output wire s_axi_arready
  .s_axi_rvalid       ( s_axi_rvalid    ),      // output wire s_axi_rvalid
  .s_axi_rdata        ( s_axi_rdata     ),      // output wire [31 : 0] s_axi_rdata
  .s_axi_rresp        ( s_axi_rresp     ),      // output wire [1 : 0] s_axi_rresp
  .s_axi_rready       ( s_axi_rready    ),      // input wire s_axi_rready
  .up_enable          ( up_enable       ),      // input wire up_enable
  .up_txnrx           ( up_txnrx        ),      // input wire up_txnrx
  .up_dac_gpio_in     ( up_dac_gpio_in  ),      // input wire [31 : 0] up_dac_gpio_in
  .up_dac_gpio_out    ( up_dac_gpio_out ),      // output wire [31 : 0] up_dac_gpio_out
  .up_adc_gpio_in     ( up_adc_gpio_in  ),      // input wire [31 : 0] up_adc_gpio_in
  .up_adc_gpio_out    ( up_adc_gpio_out )       // output wire [31 : 0] up_adc_gpio_out
);

end
endgenerate



//===================================
// fpga debug
//===================================
(* MARK_DEBUG="true" *)reg  [11:00]     d_s_rx_i0;
(* MARK_DEBUG="true" *)reg  [11:00]     d_s_rx_q0;
(* MARK_DEBUG="true" *)reg  [11:00]     d_s_rx_i1;
(* MARK_DEBUG="true" *)reg  [11:00]     d_s_rx_q1;

(* MARK_DEBUG="true" *)reg  [11:00]     d_s_tx_i0;


(* MARK_DEBUG="true" *)reg           d_adc_valid_i0    ;
(* MARK_DEBUG="true" *)reg [15:00]   d_adc_data_i0     ;
(* MARK_DEBUG="true" *)reg           d_adc_valid_q0    ;
(* MARK_DEBUG="true" *)reg [15:00]   d_adc_data_q0     ;
(* MARK_DEBUG="true" *)reg           d_adc_valid_i1    ;
(* MARK_DEBUG="true" *)reg [15:00]   d_adc_data_i1     ;
(* MARK_DEBUG="true" *)reg           d_adc_valid_q1    ;
(* MARK_DEBUG="true" *)reg [15:00]   d_adc_data_q1     ;

always @(posedge clk_rx_samp ) begin
d_s_rx_i0 <= s_rx_i0;
d_s_rx_q0 <= s_rx_q0;
d_s_rx_i1 <= s_rx_i1;
d_s_rx_q1 <= s_rx_q1;
end

always @(posedge l_clk ) begin
d_adc_valid_i0 <= adc_valid_i0 ;
d_adc_data_i0  <= adc_data_i0  ;
d_adc_valid_q0 <= adc_valid_q0 ;
d_adc_data_q0  <= adc_data_q0  ;
d_adc_valid_i1 <= adc_valid_i1 ;
d_adc_data_i1  <= adc_data_i1  ;
d_adc_valid_q1 <= adc_valid_q1 ;
d_adc_data_q1  <= adc_data_q1  ;
end


always @(posedge clk_tx_samp ) begin
    d_s_tx_i0 <= s_tx_i0 ;
end
    
endmodule