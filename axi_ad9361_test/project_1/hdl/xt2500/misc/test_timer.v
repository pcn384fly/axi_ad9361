module test_timer (
    input   wire           clk             ,
    input   wire           rst             ,
    input   wire           start_timer     ,
    output  reg  [31:00]   timer_cnt       
);

reg [3:0] start_timer_dly;
always @(posedge clk ) begin
    start_timer_dly <= {start_timer_dly[2:0], start_timer};
end

always @(posedge clk ) begin
    if(rst)
        timer_cnt <= 0;
    else if(start_timer_dly[3:2] == 2'b01)
        timer_cnt <= 0;
    else if(start_timer_dly[3:2] == 2'b11)
        timer_cnt <= timer_cnt + 1;
    else
        timer_cnt <= timer_cnt;
end

//===================================
// fpga debug
//===================================
(* MARK_DEBUG="true" *)reg            start_timer_d    ;
(* MARK_DEBUG="true" *)reg  [31:00]   timer_cnt_d      ;

always @(posedge clk ) begin
    start_timer_d <= start_timer  ;
    timer_cnt_d   <= timer_cnt    ;
end
    
endmodule