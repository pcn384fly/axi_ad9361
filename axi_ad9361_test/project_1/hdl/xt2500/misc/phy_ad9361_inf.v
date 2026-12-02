`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/25/2025 08:31:47 PM
// Design Name: 
// Module Name: phy_ad9361_inf
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module phy_ad9361_inf(
       input                 clk_phy           , // 80Mhz
       input                 clk_inf    ,        // 40Mhz
       input                 rst_clk_phy    ,
       input                 rst_clk_inf    ,
       input                 rx_path_swap  ,
       // phy inf
       input [11:00]         phy_tx_data_i0      ,
       input [11:00]         phy_tx_data_q0,
       input                 phy_tx_data_valid0,
       input [11:00]         phy_tx_data_i1      ,
       input [11:00]         phy_tx_data_q1,
       input                 phy_tx_data_valid1,             
       output reg [11:00]    phy_rx_data_i0    ,
       output reg [11:00]    phy_rx_data_q0    ,
       output reg            phy_rx_data_valid0,
       output reg [11:00]    phy_rx_data_i1,
       output reg [11:00]    phy_rx_data_q1,
       output reg            phy_rx_data_valid1 ,      
       // ad9361 inf
       output reg [11:00]    inf_tx_data_i0     ,
       output reg [11:00]    inf_tx_data_q0     ,
       output reg            inf_tx_data_valid0 ,    
       output reg [11:00]    inf_tx_data_i1     ,
       output reg [11:00]    inf_tx_data_q1     ,
       output reg            inf_tx_data_valid1 ,                      
       input  [11:00]        inf_rx_data_i0,
       input  [11:00]        inf_rx_data_q0,
       input  [11:00]        inf_rx_data_i1,
       input  [11:00]        inf_rx_data_q1      
    );
//======================================
// wires & regs
//=======================================    
reg [1:0]           rx_cnt;
reg [1:0]           tx_cnt_0;
reg [1:0]           tx_cnt_1;
reg [11:00]         phy_tx_data_i_latch0      ;
reg [11:00]         phy_tx_data_q_latch0      ;
reg                 phy_tx_data_valid_latch0  ;
reg [11:00]         phy_tx_data_i_latch1      ;
reg [11:00]         phy_tx_data_q_latch1      ;
reg                 phy_tx_data_valid_latch1  ;   

//======================================
// funcation des
//======================================
//===============================================
// rx domain
//===============================================

always @(posedge clk_phy)
    if (rst_clk_phy)
        tx_cnt_0  <= 2'd0;
    else if (phy_tx_data_valid0)
        tx_cnt_0  <= 2'd1;
    else if (tx_cnt_0 != 2'd0)
        tx_cnt_0  <= tx_cnt_0 + 'd1;
    else
        tx_cnt_0  <= tx_cnt_0;
                   
always @(posedge clk_phy)       
    if (rst_clk_phy)    
        begin
           phy_tx_data_i_latch0     <= 'd0;
           phy_tx_data_q_latch0     <= 'd0;
           phy_tx_data_valid_latch0 <= 'd0;        
        end   
    else if (phy_tx_data_valid0)
        begin
           phy_tx_data_i_latch0  <= phy_tx_data_i0;
           phy_tx_data_q_latch0  <= phy_tx_data_q0;
           phy_tx_data_valid_latch0 <= 1'b1;
        end   
    else if (tx_cnt_0[1])
        begin
           phy_tx_data_i_latch0  <= 'd0;
           phy_tx_data_q_latch0  <= 'd0;
           phy_tx_data_valid_latch0 <= 'd0;          
        end       
    else
        begin
           phy_tx_data_i_latch0     <= phy_tx_data_i_latch0    ;
           phy_tx_data_q_latch0     <= phy_tx_data_q_latch0    ;
           phy_tx_data_valid_latch0 <= phy_tx_data_valid_latch0;    
        end       

always @(posedge clk_inf)
    if (rst_clk_inf)
        begin
           inf_tx_data_i0  <= 'd0; 
           inf_tx_data_q0  <= 'd0; 
           inf_tx_data_valid0 <= 'd0;
        end
    else if (phy_tx_data_valid_latch0)
        begin
           inf_tx_data_i0  <= phy_tx_data_i_latch0; 
           inf_tx_data_q0  <= phy_tx_data_q_latch0; 
           inf_tx_data_valid0 <= 1'b1;      
        end
    else
        begin
           inf_tx_data_i0  <= 'd0;  
           inf_tx_data_q0  <= 'd0;
           inf_tx_data_valid0 <= 1'b0;       
        end


always @(posedge clk_phy)
    if (rst_clk_phy)
        tx_cnt_1  <= 2'd0;
    else if (phy_tx_data_valid1)
        tx_cnt_1  <= 2'd1;
    else if (tx_cnt_1 != 2'd0)
        tx_cnt_1  <= tx_cnt_1 + 'd1;
    else
        tx_cnt_1  <= tx_cnt_1;     

always @(posedge clk_phy)       
    if (rst_clk_phy)    
        begin
           phy_tx_data_i_latch1     <= 'd0;
           phy_tx_data_q_latch1     <= 'd0;
           phy_tx_data_valid_latch1 <= 'd0;        
        end   
    else if (phy_tx_data_valid1)
        begin
           phy_tx_data_i_latch1  <= phy_tx_data_i1;
           phy_tx_data_q_latch1  <= phy_tx_data_q1;
           phy_tx_data_valid_latch1 <= 1'b1;
        end   
    else if (tx_cnt_1[1])
        begin
           phy_tx_data_i_latch1  <= 'd0;
           phy_tx_data_q_latch1  <= 'd0;
           phy_tx_data_valid_latch1 <= 'd0;          
        end       
    else
        begin
           phy_tx_data_i_latch1     <= phy_tx_data_i_latch1    ;
           phy_tx_data_q_latch1     <= phy_tx_data_q_latch1    ;
           phy_tx_data_valid_latch1 <= phy_tx_data_valid_latch1;    
        end       

always @(posedge clk_inf)
    if (rst_clk_inf)
        begin
           inf_tx_data_i1  <= 'd0; 
           inf_tx_data_q1  <= 'd0; 
           inf_tx_data_valid1 <= 'd0;
        end
    else if (phy_tx_data_valid_latch1)
        begin
           inf_tx_data_i1  <= phy_tx_data_i_latch1; 
           inf_tx_data_q1  <= phy_tx_data_q_latch1; 
           inf_tx_data_valid1 <= 1'b1;      
        end
    else
        begin
           inf_tx_data_i1  <= 'd0;  
           inf_tx_data_q1  <= 'd0;
           inf_tx_data_valid1 <= 1'b0;       
        end


//===============================================
// rx domain
//===============================================
always @(posedge clk_phy)
    if (rst_clk_phy)
        rx_cnt  <= 'd0;
    else 
        rx_cnt  <= rx_cnt == 'd1 ? 'd0 : rx_cnt + 'd1;
always @(posedge clk_phy)
    if (rst_clk_phy)
        begin
           phy_rx_data_i0       <=  'd0;
           phy_rx_data_q0       <=  'd0;
           phy_rx_data_valid0   <=  'd0;
           phy_rx_data_i1       <=  'd0;
           phy_rx_data_q1       <=  'd0;
           phy_rx_data_valid1   <=  'd0;           
        end
    else 
        begin
           phy_rx_data_i0       <= rx_cnt == 'd0 ? (rx_path_swap ? inf_rx_data_i1 : inf_rx_data_i0) : 'd0;
           phy_rx_data_q0       <= rx_cnt == 'd0 ? (rx_path_swap ? inf_rx_data_q1 : inf_rx_data_q0) : 'd0;
           phy_rx_data_valid0   <= rx_cnt == 'd0 ? 1'b1  : 'b0;
           phy_rx_data_i1       <= rx_cnt == 'd0 ? (rx_path_swap ? inf_rx_data_i0 : inf_rx_data_i1) : 'd0;
           phy_rx_data_q1       <= rx_cnt == 'd0 ? (rx_path_swap ? inf_rx_data_q0 : inf_rx_data_q1) : 'd0;
           phy_rx_data_valid1   <= rx_cnt == 'd0 ? 1'b1  : 'b0;           
        end

endmodule  // phy_ad9361_inf.v
