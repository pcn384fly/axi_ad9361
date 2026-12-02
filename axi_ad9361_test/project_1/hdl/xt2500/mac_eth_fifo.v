//------------------------------------------------------------------------------
// Title      : 10/100/1G Ethernet FIFO
// Version    : 1.2
// Project    : Tri-Mode Ethernet MAC
//------------------------------------------------------------------------------
// File       : tri_mode_mac_ten_100_1g_eth_fifo.v
// Author     : Xilinx Inc.
// -----------------------------------------------------------------------------
// (c) Copyright 2004-2008 Xilinx, Inc. All rights reserved.
//
// This file contains confidential and proprietary information
// of Xilinx, Inc. and is protected under U.S. and
// international copyright and other intellectual property
// laws.
//
// DISCLAIMER
// This disclaimer is not a license and does not grant any
// rights to the materials distributed herewith. Except as
// otherwise provided in a valid license issued to you by
// Xilinx, and to the maximum extent permitted by applicable
// law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
// WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
// AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
// BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
// INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
// (2) Xilinx shall not be liable (whether in contract or tort,
// including negligence, or under any other theory of
// liability) for any loss or damage of any kind or nature
// related to, arising under or in connection with these
// materials, including for any direct, or any indirect,
// special, incidental, or consequential loss or damage
// (including loss of data, profits, goodwill, or any type of
// loss or damage suffered as a result of any action brought
// by a third party) even if such damage or loss was
// reasonably foreseeable or Xilinx had been advised of the
// possibility of the same.
//
// CRITICAL APPLICATIONS
// Xilinx products are not designed or intended to be fail-
// safe, or for use in any application requiring fail-safe
// performance, such as life-support or safety devices or
// systems, Class III medical devices, nuclear facilities,
// applications related to the deployment of airbags, or any
// other applications that could lead to death, personal
// injury, or severe property or environmental damage
// (individually and collectively, "Critical
// Applications"). Customer assumes the sole risk and
// liability of any use of Xilinx products in Critical
// Applications, subject only to applicable laws and
// regulations governing limitations on product liability.
//
// THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
// PART OF THIS FILE AT ALL TIMES. 
// -----------------------------------------------------------------------------
// Description: This is the top level wrapper for the 10/100/1G Ethernet FIFO.
//              The top level wrapper consists of individual FIFOs on the
//              transmitter path and on the receiver path.
//
//              Each path consists of an 8 bit local link to 8 bit client
//              interface FIFO.
//------------------------------------------------------------------------------


`timescale 1ps / 1ps


//------------------------------------------------------------------------------
// The module declaration for the FIFO
//------------------------------------------------------------------------------

module mac_eth_fifo 
  (
   // user domain
   input             clk_mac_tx          ,   
   input             clk_mac_rx          ,   
   input             rst_n_mac_tx        ,
   input             rst_n_mac_rx        ,
   input             rst_dma_rx_fifo_n   ,
   input             clk_dma             ,          
   input             rst_n_dma           ,  
   // apb
   input             dummy_eth_en        ,
   input [10:00]     dummy_frame_len     ,      
   input [19:00]     dummy_frame_inter_num,                
   // dma tx AXI-Stream interface
   input    [63:0]   tx_axis_dma_tdata  ,
   input    [07:0]   tx_axis_dma_tkeep  ,
   input             tx_axis_dma_tvalid ,
   input             tx_axis_dma_tlast  ,
   output            tx_axis_dma_tready ,
   // mac tx AXI-Stream interface
   output   [7:0]    tx_axis_mac_tdata   ,
   output            tx_axis_mac_tvalid  ,
   output            tx_axis_mac_tlast   ,
   input             tx_axis_mac_tready  ,
   // mac rx fifo AXI-Stream interface
   input   [7:0]     rx_axis_mac_tdata  ,
   input             rx_axis_mac_tvalid ,
   input             rx_axis_mac_tlast  ,
   output            rx_axis_mac_tready ,
   // dma rx AXI-Stream interface
   output    [63:0]   rx_axis_dma_tdata   ,
   output    [7:0]    rx_axis_dma_tkeep   ,
   output             rx_axis_dma_tvalid  ,
   output             rx_axis_dma_tlast   ,
   input              rx_axis_dma_tready  

   // fifo status
//   output            tx_fifo_full        ,
//   output            rx_fifo_full        ,
//   output  [3:0]     tx_fifo_status      ,
//   output  [3:0]     rx_fifo_status      
//(* MARK_DEBUG="true" *)   output reg [31:00]  rx_fifo_wr_cnt = 'b0,
//(* MARK_DEBUG="true" *)   output reg [31:00]  tx_fifo_rd_cnt = 'b0
  );
//=========================================================  

//-------------------------------------------------------------------------
//  dma_tx -> mac_tx
//-------------------------------------------------------------------------
wire           tx_axis_fifo_tvalid ;
wire           tx_axis_fifo_tready ;
wire           tx_axis_fifo_tready_fix ;
wire   [63:0]  tx_axis_fifo_tdata  ;
wire   [7:0]   tx_axis_fifo_tkeep  ;
wire           tx_axis_fifo_tlast  ;


wire  [63:0]   dummy_eth_axis_tdata  ;
wire  [07:0]   dummy_eth_axis_tkeep  ;
wire           dummy_eth_axis_tvalid ;
wire           dummy_eth_axis_tlast  ;
wire           dummy_eth_axis_tready ;

wire   [63:0]   mux_tx_axis_dma_tdata  ;
wire   [07:0]   mux_tx_axis_dma_tkeep  ;
wire            mux_tx_axis_dma_tvalid ;
wire            mux_tx_axis_dma_tlast  ;
wire            mux_tx_axis_dma_tready ;

dummy_eth_64x   u_dummy_eth_uav(
       .clk                  ( clk_dma                 ),
       .rst                  ( ~rst_n_dma              ),
       .dest_mac_addr        ( 48'h6c1ff70ac7e4       ),
       .source_mac_addr      ( 48'h0                  ),
       .dest_ip_addr         ( 32'hc0a80a2c           ),
       .source_ip_addr       ( 32'hc0a80a21           ),
       .frame_len            ( dummy_frame_len        ),
       .frame_interval_num   ( dummy_frame_inter_num  ),   
       .dummy_eth_en         ( dummy_eth_en           ),
       .dummy_eth_tx_tdata   ( dummy_eth_axis_tdata  ),
       .dummy_eth_tx_tkeep   ( dummy_eth_axis_tkeep  ),
       .dummy_eth_tx_tvalid  ( dummy_eth_axis_tvalid  ),
       .dummy_eth_tx_tlast   ( dummy_eth_axis_tlast   ),
       .dummy_eth_tx_tready  ( dummy_eth_axis_tready  )
);

assign mux_tx_axis_dma_tvalid = dummy_eth_en ? dummy_eth_axis_tvalid  :  tx_axis_dma_tvalid;
assign mux_tx_axis_dma_tdata  = dummy_eth_en ? dummy_eth_axis_tdata  :  tx_axis_dma_tdata ;
assign mux_tx_axis_dma_tkeep  = dummy_eth_en ? dummy_eth_axis_tkeep :  tx_axis_dma_tkeep ;
assign mux_tx_axis_dma_tlast  = dummy_eth_en ? dummy_eth_axis_tlast :  tx_axis_dma_tlast ;

assign dummy_eth_axis_tready = dummy_eth_en ? mux_tx_axis_dma_tready : 1'b1;
assign tx_axis_dma_tready =  dummy_eth_en ?  1'b1 :  mux_tx_axis_dma_tready;


axis_data_fifo_dma_tx u_tx_fifo (
  .s_axis_aresetn    ( rst_n_dma               ),   
  .s_axis_aclk       ( clk_dma                 ),   
  .s_axis_tvalid     ( mux_tx_axis_dma_tvalid      ),   
  .s_axis_tready     ( mux_tx_axis_dma_tready      ),   
  .s_axis_tdata      ( mux_tx_axis_dma_tdata       ),  
  .s_axis_tkeep      ( mux_tx_axis_dma_tkeep       ), 
  .s_axis_tlast      ( mux_tx_axis_dma_tlast       ),   
  .m_axis_aclk       ( clk_mac_tx                 ),   
  .m_axis_tvalid     ( tx_axis_fifo_tvalid      ),   
  .m_axis_tready     ( tx_axis_fifo_tready_fix      ),   
  .m_axis_tdata      ( tx_axis_fifo_tdata       ),   
  .m_axis_tkeep      ( tx_axis_fifo_tkeep       ),   
  .m_axis_tlast      ( tx_axis_fifo_tlast       )    
);

assign tx_axis_fifo_tready_fix = rst_n_mac_tx ? tx_axis_fifo_tready : 1'b1;


axis_dwidth_converter_64to8 u_axis_dwidth_converter_64to8 (
  .aclk         (  clk_mac_tx              ),                    // input wire aclk
  .aresetn      (  rst_n_mac_tx            ),              // input wire aresetn
  .s_axis_tvalid(  tx_axis_fifo_tvalid   ),  // input wire s_axis_tvalid
  .s_axis_tready(  tx_axis_fifo_tready   ),  // output wire s_axis_tready
  .s_axis_tdata (  tx_axis_fifo_tdata    ),    // input wire [63 : 0] s_axis_tdata
  .s_axis_tkeep (  tx_axis_fifo_tkeep    ),    // input wire [7 : 0] s_axis_tkeep
  .s_axis_tlast (  tx_axis_fifo_tlast    ),    // input wire s_axis_tlast
  .m_axis_tvalid(  tx_axis_mac_tvalid  ),  // output wire m_axis_tvalid
  .m_axis_tready(  tx_axis_mac_tready  ),  // input wire m_axis_tready
  .m_axis_tdata (  tx_axis_mac_tdata   ),    // output wire [7 : 0] m_axis_tdata
  .m_axis_tkeep (                        ),    // output wire [0 : 0] m_axis_tkeep
  .m_axis_tlast (  tx_axis_mac_tlast   )    // output wire m_axis_tlast
);



//--------------------------------------------------
// mac_rx -> dma_rx
//--------------------------------------------------
wire             rx_axis_conv64_tvalid  ;
wire             rx_axis_conv64_tvalid_fix  ;
wire             rx_axis_conv64_tready  ;
wire  [63:00]    rx_axis_conv64_tdata   ;
wire  [07:00]    rx_axis_conv64_tkeep   ;
wire  [07:00]    rx_axis_conv64_tkeep_fix   ;
wire             rx_axis_conv64_tlast   ;
wire             rx_axis_conv64_tlast_fix   ;


axis_dwidth_converter_8to64 u_axis_dwidth_converter_8to64 (
  .aclk         (  clk_mac_rx          ),                    // input wire aclk
  .aresetn      (  rst_n_mac_rx        ),              // input wire aresetn
  .s_axis_tvalid(  rx_axis_mac_tvalid  ),  // input wire s_axis_tvalid
  .s_axis_tready(  rx_axis_mac_tready  ),  // output wire s_axis_tready
  .s_axis_tdata (  rx_axis_mac_tdata   ),    // input wire [7 : 0] s_axis_tdata
  .s_axis_tlast (  rx_axis_mac_tlast   ),    // input wire s_axis_tlast
  .m_axis_tvalid(  rx_axis_conv64_tvalid  ),  // output wire m_axis_tvalid
  .m_axis_tready(  rx_axis_conv64_tready  ),  // input wire m_axis_tready
  .m_axis_tdata (  rx_axis_conv64_tdata   ),    // output wire [63 : 0] m_axis_tdata
  .m_axis_tkeep (  rx_axis_conv64_tkeep   ),    // output wire [7 : 0] m_axis_tkeep
  .m_axis_tlast (  rx_axis_conv64_tlast   )    // output wire m_axis_tlast
);

reg          s_axis_dma_transing = 'b0;

always @(posedge clk_mac_rx)
begin
  s_axis_dma_transing <= rx_axis_conv64_tready & rx_axis_conv64_tvalid_fix ? ~rx_axis_conv64_tlast_fix : s_axis_dma_transing;
end

assign rx_axis_conv64_tvalid_fix = ~rst_n_mac_rx & s_axis_dma_transing ? 1'b1 : rx_axis_conv64_tvalid;
assign rx_axis_conv64_tlast_fix = ~rst_n_mac_rx & s_axis_dma_transing ? 1'b1 : rx_axis_conv64_tlast;
assign rx_axis_conv64_tkeep_fix = ~rst_n_mac_rx & s_axis_dma_transing ? 8'hff : rx_axis_conv64_tkeep;


axis_data_fifo_dma u_rx_fifo  (
//  .s_axis_aresetn    ( rst_n_mac_rx              ),    
  .s_axis_aresetn    ( rst_dma_rx_fifo_n         ),    
  .s_axis_aclk       ( clk_mac_rx                ),    
  .s_axis_tvalid     ( rx_axis_conv64_tvalid_fix     ),    
  .s_axis_tready     ( rx_axis_conv64_tready     ),    
  .s_axis_tdata      ( rx_axis_conv64_tdata      ),    
  .s_axis_tkeep      ( rx_axis_conv64_tkeep_fix      ),    
  .s_axis_tlast      ( rx_axis_conv64_tlast_fix      ), 
  .m_axis_aclk       ( clk_dma                ),   
  .m_axis_tvalid     ( rx_axis_dma_tvalid     ),    
  .m_axis_tready     ( rx_axis_dma_tready     ),    
  .m_axis_tdata      ( rx_axis_dma_tdata      ),    
  .m_axis_tkeep      ( rx_axis_dma_tkeep      ),    
  .m_axis_tlast      ( rx_axis_dma_tlast      )     
);



//=======================================================
//  FPGA DEBUG
//=======================================================
//`ifdef FPGA_DEBUG
//(* MARK_DEBUG="true" *)reg [31:00] dma_test_cnt;
//reg [15:0]             seq_id_rx;
//reg [15:0]             seq_id_tx;
//reg [7:0]              dma_trans_cnt;
(* MARK_DEBUG="true" *)reg  rx_axis_conv64_tready_d;
(* MARK_DEBUG="true" *)reg  rx_axis_mac_tready_d;
//always @(posedge clk_dma)
//    if (rst_n_dma)
//        dma_trans_cnt  <= 'd0;

always @(posedge clk_mac_rx)
begin
   rx_axis_conv64_tready_d  <= rx_axis_conv64_tready;
   rx_axis_mac_tready_d  <= rx_axis_mac_tready;
end   



//`endif

endmodule
