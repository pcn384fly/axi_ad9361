`timescale 1ns / 1ps

module rst_gen(
    input     clk_cfg          ,
    input     clk_cfg_50m      ,
    input     locked           ,
    input     clk_main_4x          ,
    input     clk_main_2x         ,
    input     clk_adc          ,
    output    rst_clk_main_4x        ,
    output    rst_clk_main_2x      ,
    output    rst_clk_cfg_50m  ,
    output    rst_clk_cfg    ,
    output    rst_clk_adc    ,
    output    rst_dma_rx_fifo_n,
    input     soft_rst_main_4x  ,      
    input     soft_rst_main_2x          
);

//=============================================    
// wires & regs
//=============================================  
reg [31:00]   rst_clk_adc_array    = 32'hffffffff;
reg [31:00]   rst_clk_main_4x_array    = 32'hffffffff;
reg [31:00]   rst_clk_main_2x_array    = 32'hffffffff;
reg [31:00]   rst_clk_cfg_array  = 32'h00000000; 
reg [31:00]   rst_clk_cfg_50m_array  = 32'h00000000;
reg [31:00]   rst_dma_rx_fifo_array  = 32'h00000000;
    
//=============================================    
// funcation des
//=============================================  
always @(posedge clk_adc)
begin
   rst_clk_adc_array <= {rst_clk_adc_array[30:00],1'b0};
end  

always @(posedge clk_main_4x)
begin
   rst_dma_rx_fifo_array <= {rst_dma_rx_fifo_array[30:00],1'b1};
end
always @(posedge clk_main_2x)
begin
   rst_clk_main_2x_array <= {rst_clk_main_2x_array[30:00],soft_rst_main_2x};
end  

always @(posedge clk_main_4x)
begin
   rst_clk_main_4x_array <= {rst_clk_main_4x_array[30:00],soft_rst_main_4x};
end  

always @(posedge clk_cfg)
begin
   if(locked)
      rst_clk_cfg_array <= {rst_clk_cfg_array[30:00],1'b1};
   else
      rst_clk_cfg_array <= rst_clk_cfg_array;
end 

always @(posedge clk_cfg_50m)
begin
   if(locked)
      rst_clk_cfg_50m_array <= {rst_clk_cfg_50m_array[30:00],1'b1};
   else
      rst_clk_cfg_50m_array <= rst_clk_cfg_50m_array;
end  

assign rst_clk_adc    = rst_clk_adc_array[31];
assign rst_dma_rx_fifo_n = rst_dma_rx_fifo_array[31];
assign rst_clk_main_4x    = rst_clk_main_4x_array[31];
assign rst_clk_main_2x   = rst_clk_main_2x_array[31];
assign rst_clk_cfg  = ~rst_clk_cfg_array[31];
assign rst_clk_cfg_50m = ~rst_clk_cfg_50m_array[31];

   
endmodule
