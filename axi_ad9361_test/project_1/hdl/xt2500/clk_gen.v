`timescale 1ns / 1ps

module clk_gen(
    input    ps_clk      , // 100m
    input    ps_rst      ,
    output   delay_clk   ,
    input    clk_adc     ,
    output   locked      ,
    output   clk_cfg_50m ,
    output   clk_cfg     ,
    output   clk_main_4x ,
    output   clk_main_2x   
);
//=============================================    
// wires & regs
//=============================================  

wire locked_adc;
//=============================================    
// funcation des
//=============================================    

clk_wiz_0 u_clk_wiz_0
(
    .clk_out1(clk_cfg),     // 20m
    .clk_out2(clk_cfg_50m), // 50m
    .clk_out3(delay_clk),   // 200m
    .reset(ps_rst),
    .locked(locked),
    .clk_in1(ps_clk) // 100m
);

clk_wiz_1 u_clk_wiz_1
(
  .clk_out1(clk_main_4x),
  .clk_out2(clk_main_2x),
  .locked(locked_adc),
  .clk_in1(clk_adc)
);
//===================================
// fpga debug
//===================================

endmodule

