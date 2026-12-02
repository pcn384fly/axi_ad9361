`timescale 1ns / 1ps

module apb_arbit(
    input pclk,
    input prst,
    input   [31:0]     APB_M_0_paddr       ,
    input              APB_M_0_penable     ,
    output [31:0]      APB_M_0_prdata      ,
    output [0:0]       APB_M_0_pready      ,
    input  [0:0]       APB_M_0_psel        ,
    output [0:0]       APB_M_0_pslverr     ,
    input  [31:0]      APB_M_0_pwdata      ,
    input              APB_M_0_pwrite      ,
    output             psel_xlink          ,
    input  [31:00]     prdata_xlink        ,
    output             psel_ad9361          ,
    input  [31:00]     prdata_ad9361       ,        
    output             soft_rst_zl         ,
    output             soft_rst_ofdm       ,
    output             tr_sw_overide       ,
    output             tr_sw_apb           ,
    output             dummy_eth_en        ,
    output [10:00]     dummy_frame_len     ,   
    output [19:00]     dummy_frame_inter_num ,
    output             tx_lo_overide      ,
    output             tx_lo_apb          ,
    output             tx_1P4G_apb        ,
    output             tx_2P4G_apb        ,
    output             tx_5P8G_apb        ,
    output             rx_1P4G_apb        ,
    output             rx_2P4G_apb        ,
    output             rx_5P8G_apb        ,
    output             freq_sw_override   ,
    output             led_rgb_b_apb      ,
    output             led_rgb_g_apb      ,
    output             led_rgb_r_apb      ,
    output             led_red_apb        ,
    output             led_green_apb      ,
    output             led_blue_apb       ,
    output             led_yellow_apb                 
    );
//=================================================
//  WIRES &   REGS    
//=================================================    
reg  [31:00]      prdata    ;
wire              psel_top  ;
wire              write_en  ;
wire              read_en   ;
wire [7:0]        addr      ;
wire [31:0]       pwdata    ;

reg  [31:0]        top_reg_0         ;
reg  [2:0]         top_reg_1         ;
reg  [31:0]        top_reg_2         ;
reg  [5:0]         top_reg_3         ;
reg  [6:0]         top_reg_4         ;
wire              psel_uplink       ;
wire [31:00]      usr_access_data   ;
wire [31:00]      prdata_uplink     ;
assign   prdata_uplink = 1'b0;
//=================================================
//  FUNCATION DES  
//================================================= 
assign psel_ad9361 = APB_M_0_psel & APB_M_0_paddr[15:00] >= 16'h0f00 & APB_M_0_paddr[15:00] < 16'h1000;
assign psel_xlink = APB_M_0_psel & APB_M_0_paddr[15:00] >= 16'h0100 & APB_M_0_paddr[15:00] < 16'h0f00;
assign psel_top = APB_M_0_psel & APB_M_0_paddr[15:00] >= 16'h0000 &  APB_M_0_paddr[15:00] <= 16'h00fc;
assign write_en = psel_top & APB_M_0_penable & APB_M_0_pwrite;
assign read_en = psel_top & APB_M_0_penable & ~APB_M_0_pwrite;
assign  addr    =  APB_M_0_paddr[07:00];
assign APB_M_0_prdata = {32{psel_top}} & prdata |
                        {32{psel_xlink}} & prdata_xlink |
                        {32{psel_ad9361}} & prdata_ad9361; 
assign pwdata = APB_M_0_pwdata;
assign APB_M_0_pslverr = 1'b0;
assign APB_M_0_pready = 1'b1;

always @(posedge pclk)
    if (prst)
        begin
           top_reg_0  <= 'b0011;
           top_reg_1  <= 'b0;
           top_reg_2          <= 32'h0ffff5d8 ;
           top_reg_3  <= 6'b000001; // default : 1.4G tx
           top_reg_4  <= 'd0;
        end
    else if (write_en)
        begin
           case(addr)
           'h00 : top_reg_0 <= pwdata[31:0];
           'h08 : top_reg_1 <= pwdata[2:0];
           'h0c : top_reg_2 <= pwdata[31:0];
           'h10 : top_reg_3 <= pwdata[5:0];
           'h14 : top_reg_4 <= pwdata[6:0];
           endcase
        end
    else
        begin
           top_reg_0  <= top_reg_0;
           top_reg_1  <= top_reg_1;
           top_reg_2  <= top_reg_2;
           top_reg_3  <= top_reg_3;
           top_reg_4  <= top_reg_4;
        end
           
always @( * )
begin
   prdata = 32'd0;
   if (read_en)
      case(addr)
     'h00 : prdata = top_reg_0;
     'h04 : prdata = usr_access_data;  // code version 1
     'h08 : prdata = {29'd0,top_reg_1};
     'h10 : prdata = top_reg_3;
     'h14 : prdata = top_reg_4;   
     'h3c : prdata = top_reg_2;     
     default :  prdata = 32'd0;
     endcase      	
   else
     prdata = 32'd0;      
end      

USR_ACCESSE2 USR_ACCESSE2_inst (
      .CFGCLK(),       // 1-bit output: Configuration Clock output
      .DATA  (usr_access_data),           // 32-bit output: Configuration Data output
      .DATAVALID()  // 1-bit output: Active high data valid output
   );
assign tx_lo_apb = top_reg_0[8];
assign tx_lo_overide = top_reg_0[7];   
assign dummy_eth_en   = top_reg_0[6];   
assign soft_rst_zl = top_reg_0[2];
assign soft_rst_ofdm = top_reg_0[3];
assign tr_sw_overide  = top_reg_1[0];
assign tr_sw_apb      = top_reg_1[1];
assign dummy_frame_len         = top_reg_2[10:00];
assign dummy_frame_inter_num         = top_reg_2[31:12];

assign tx_1P4G_apb      = top_reg_3[0];
assign tx_2P4G_apb      = top_reg_3[1];
assign tx_5P8G_apb      = top_reg_3[2];
assign rx_1P4G_apb      = top_reg_3[3];
assign rx_2P4G_apb      = top_reg_3[4];
assign rx_5P8G_apb      = top_reg_3[5];
assign freq_sw_override = top_reg_1[2];

assign led_rgb_b_apb    = top_reg_4[0];
assign led_rgb_g_apb    = top_reg_4[1];
assign led_rgb_r_apb    = top_reg_4[2];
assign led_red_apb      = top_reg_4[3];
assign led_green_apb    = top_reg_4[4];
assign led_blue_apb     = top_reg_4[5];
assign led_yellow_apb   = top_reg_4[6];

endmodule
