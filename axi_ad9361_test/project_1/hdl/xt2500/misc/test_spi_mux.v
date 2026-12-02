module test_spi_mux (
    input    clk          ,
    input    rst          ,
    input    apb_hold     ,
    output   tx_lo_valid  ,
    output   tx_lo_state  
);

reg [2:0]   tx_lo_valid_dly ;
reg         tx_lo_state_reg ;
reg [15:00] timer_cnt       ;

assign tx_lo_state = apb_hold ? tx_lo_state_reg  : 1'b0 ;
assign tx_lo_valid = apb_hold ? |tx_lo_valid_dly : 1'b0 ;

always @(posedge clk ) begin
    if(rst)
        timer_cnt <= 'd0;
    else if(timer_cnt == 16'd2500)
        timer_cnt <= 'd0;
    else
        timer_cnt <= timer_cnt + 1;
end

always @(posedge clk ) begin
    if(rst)
        tx_lo_state_reg <= 1'b0;
    else if(timer_cnt == 16'd2500)
        tx_lo_state_reg <= ~tx_lo_state_reg;
    else
        tx_lo_state_reg <= tx_lo_state_reg;
end

always @(posedge clk ) begin
    if(rst)
        tx_lo_valid_dly <= 3'b000;
    else if(timer_cnt == 16'd2500)
        tx_lo_valid_dly <= {tx_lo_valid_dly[1:0], 1'b1};
    else
        tx_lo_valid_dly <= {tx_lo_valid_dly[1:0], 1'b0};
end

//===========================================
// FPGA DEBUG
//===========================================
(* MARK_DEBUG="true" *)reg            tx_lo_valid_d ;
(* MARK_DEBUG="true" *)reg            tx_lo_state_d ;
(* MARK_DEBUG="true" *)reg  [15:00]     timer_cnt_d ;

always @(posedge clk ) begin
tx_lo_valid_d <= tx_lo_valid ;
tx_lo_state_d <= tx_lo_state ;
  timer_cnt_d <=   timer_cnt ;
end


    
endmodule

