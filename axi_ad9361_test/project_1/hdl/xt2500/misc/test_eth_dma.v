`timescale 1ns / 1ps
module test_eth_dma(
    // dma
    input           pl_clk                 ,
    input           pl_resetn              ,
    input  [63:00]  S_AXIS_MM2S_tdata      ,
    input  [07:00]  S_AXIS_MM2S_tkeep      ,
    input           S_AXIS_MM2S_tlast      ,
    output          S_AXIS_MM2S_tready     ,
    input           S_AXIS_MM2S_tvalid     ,

    output [63:00]  M_AXIS_S2MM_tdata      ,
    output [07:00]  M_AXIS_S2MM_tkeep      ,
    output          M_AXIS_S2MM_tlast      ,
    input           M_AXIS_S2MM_tready     ,
    output          M_AXIS_S2MM_tvalid     ,
    // apb
    output [10:00]  apb_dma_rx_cnt         ,
    output [07:00]  apb_last_tkeep                   
    );
//=============================================    
// wires & regs
//=============================================  
reg  [10:00]    eth_rx_data_cnt      ;
reg  [10:00]    apb_dma_rx_cnt_latch ;
reg  [07:00]    apb_last_S2MM_tkeep_latch  ;

//=============================================    
// funcation des
//=============================================   

assign apb_dma_rx_cnt    = apb_dma_rx_cnt_latch;
assign apb_last_tkeep    = apb_last_S2MM_tkeep_latch;

axis_data_fifo_dma u_axis_data_fifo_dma (
  .s_axis_aresetn(pl_resetn),    
  .s_axis_aclk   (pl_clk),        
  .s_axis_tvalid (S_AXIS_MM2S_tvalid),   
  .s_axis_tready (S_AXIS_MM2S_tready),   
  .s_axis_tdata  (S_AXIS_MM2S_tdata),    
  .s_axis_tkeep  (S_AXIS_MM2S_tkeep),    
  .s_axis_tlast  (S_AXIS_MM2S_tlast), 
  .m_axis_tvalid (M_AXIS_S2MM_tvalid), 
  .m_axis_tready (M_AXIS_S2MM_tready), 
  .m_axis_tdata  (M_AXIS_S2MM_tdata),  
  .m_axis_tkeep  (M_AXIS_S2MM_tkeep),  
  .m_axis_tlast  (M_AXIS_S2MM_tlast)   
);

always @(posedge pl_clk ) begin
    if(~pl_resetn)
        eth_rx_data_cnt <= 11'd0;
    else if(M_AXIS_S2MM_tvalid & M_AXIS_S2MM_tready & M_AXIS_S2MM_tlast)
        eth_rx_data_cnt <= 11'd0;
    else if(M_AXIS_S2MM_tvalid & M_AXIS_S2MM_tready)
        begin
          case (M_AXIS_S2MM_tkeep)
            'h01   :  eth_rx_data_cnt <= eth_rx_data_cnt + 1;
            'h03   :  eth_rx_data_cnt <= eth_rx_data_cnt + 2;
            'h07   :  eth_rx_data_cnt <= eth_rx_data_cnt + 3;
            'h0f   :  eth_rx_data_cnt <= eth_rx_data_cnt + 4;
            'h1f   :  eth_rx_data_cnt <= eth_rx_data_cnt + 5;
            'h3f   :  eth_rx_data_cnt <= eth_rx_data_cnt + 6;
            'h7f   :  eth_rx_data_cnt <= eth_rx_data_cnt + 7;
            'hff   :  eth_rx_data_cnt <= eth_rx_data_cnt + 8;
            default:  eth_rx_data_cnt <= eth_rx_data_cnt;
          endcase
        end
    else
        eth_rx_data_cnt <= eth_rx_data_cnt;
end

always @(posedge pl_clk ) begin
    if(M_AXIS_S2MM_tvalid & M_AXIS_S2MM_tready & M_AXIS_S2MM_tlast)
      begin
        apb_dma_rx_cnt_latch      <= eth_rx_data_cnt;
        apb_last_S2MM_tkeep_latch <= M_AXIS_S2MM_tkeep;
      end
    else
      begin
        apb_dma_rx_cnt_latch      <= apb_dma_rx_cnt_latch;
        apb_last_S2MM_tkeep_latch <= apb_last_S2MM_tkeep_latch;
      end
end


//===============================================================
// fpga debug
//===============================================================

  
endmodule

//connect_debug_port dbg_hub/clk [get_nets pl_clk]