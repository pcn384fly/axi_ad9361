module lvds_tune (
    input                  clk_rx         ,
    input                  rst_clk_rx     ,
    input                  clk_tx         ,
    input                  rst_clk_tx     ,
    input                  special_timing , // clk_tx * 2 == clk_rx , other clk_tx == clk_rx
    input                  tune_lvds      ,
    output reg             tune_error     ,
    input  wire  [11:0]    rx_data_i0     ,
    input  wire  [11:0]    rx_data_q0     ,
    input  wire  [11:0]    rx_data_i1     ,
    input  wire  [11:0]    rx_data_q1     ,
    input  wire  [11:0]    debug_tx_data_i,
    input  wire  [11:0]    debug_tx_data_q,
    output reg   [11:0]    tx_data_i      ,
    output reg   [11:0]    tx_data_q      ,
    output reg             tx_data_valid   
);

reg          rx_equal_tx  ;
reg [10:00]  equal_cnt    ;
reg [11:00]  tx_data_i_d0 ;
reg [11:00]  tx_data_i_d1 ;
reg [11:00]  tx_data_i_d2 ;
reg [11:00]  tx_data_i_d3 ; 
reg [11:00]  tx_data_i_d4 ; 
reg [11:00]  tx_data_i_d5 ; 
reg [11:00]  tx_data_i_d6 ; 
reg [11:00]  tx_data_i_d7 ; 
reg [11:00]  tx_data_i_d8 ; 
reg [11:00]  tx_data_i_d9 ;
reg [11:00]  tx_data_q_d0 ; 
reg [11:00]  tx_data_q_d1 ; 
reg [11:00]  tx_data_q_d2 ; 
reg [11:00]  tx_data_q_d3 ; 
reg [11:00]  tx_data_q_d4 ; 
reg [11:00]  tx_data_q_d5 ; 
reg [11:00]  tx_data_q_d6 ; 
reg [11:00]  tx_data_q_d7 ; 
reg [11:00]  tx_data_q_d8 ; 
reg [11:00]  tx_data_q_d9 ; 

wire    [11:0]      bist_i_data ;
wire    [11:0]      bist_q_data ;
wire                bist_data_valid;

PRBS_gen u_PRBS_gen(
    .clk           ( clk_tx      ),
    .rst_clk       ( rst_clk_tx  ),
    .bist_enable   ( tune_lvds   ),
    .bist_data_vld ( bist_data_valid ),
    .bist_i_data   ( bist_i_data),
    .bist_q_data   ( bist_q_data)
);

always @(posedge clk_rx ) begin
    tx_data_i <= bist_i_data;
    tx_data_q <= bist_q_data;
    tx_data_valid <= bist_data_valid;
end

always @(posedge clk_rx ) begin
tx_data_i_d0 <= tx_data_i    ;
tx_data_i_d1 <= tx_data_i_d0 ;
tx_data_i_d2 <= tx_data_i_d1 ;
tx_data_i_d3 <= tx_data_i_d2 ;
tx_data_i_d4 <= tx_data_i_d3 ;
tx_data_i_d5 <= tx_data_i_d4 ;
tx_data_i_d6 <= tx_data_i_d5 ;
tx_data_i_d7 <= tx_data_i_d6 ;
tx_data_i_d8 <= tx_data_i_d7 ;
tx_data_i_d9 <= tx_data_i_d8 ;
end

always @(posedge clk_rx ) begin
tx_data_q_d0 <= tx_data_q    ;
tx_data_q_d1 <= tx_data_q_d0 ;
tx_data_q_d2 <= tx_data_q_d1 ;
tx_data_q_d3 <= tx_data_q_d2 ;
tx_data_q_d4 <= tx_data_q_d3 ;
tx_data_q_d5 <= tx_data_q_d4 ;
tx_data_q_d6 <= tx_data_q_d5 ;
tx_data_q_d7 <= tx_data_q_d6 ;
tx_data_q_d8 <= tx_data_q_d7 ;
tx_data_q_d9 <= tx_data_q_d8 ;
end

wire d9_cmp = rx_data_i0 == tx_data_i_d9 && rx_data_q0 == tx_data_q_d9;
wire d8_cmp = rx_data_i0 == tx_data_i_d8 && rx_data_q0 == tx_data_q_d8;

always @(posedge clk_rx ) begin
    if(rst_clk_rx)
        rx_equal_tx <= 1'b0;
    else
        rx_equal_tx <= d8_cmp | d9_cmp ; 
end


// tune window
always @(posedge clk_rx ) begin
    if(rst_clk_rx)
        equal_cnt <= 'd0;
    else if(~bist_data_valid)
        equal_cnt <= 'd0;
    else if(equal_cnt[10])
        equal_cnt <= equal_cnt;
    else if( bist_data_valid )
        equal_cnt <= equal_cnt + 1;
    else
        equal_cnt <= equal_cnt;
end

// tune window equal_cnt : 256 - 8192
always @(posedge clk_rx ) begin
    if(rst_clk_rx)
        tune_error <= 1'b0;
    else if(~bist_data_valid)
        tune_error <= 1'b0;
    else
        tune_error <= (equal_cnt[10]) & (~rx_equal_tx) ? 1'b1 : tune_error; 
end

//===================================
// fpga debug
//===================================
(* MARK_DEBUG="true" *)reg  [11:0]    rx_data_i0_d    ;
(* MARK_DEBUG="true" *)reg  [11:0]    rx_data_q0_d    ;
(* MARK_DEBUG="true" *)reg  [11:0]    rx_data_i1_d    ;
(* MARK_DEBUG="true" *)reg  [11:0]    rx_data_q1_d    ;


(* MARK_DEBUG="true" *)reg  [11:00]   tx_data_i_d4_d ;
(* MARK_DEBUG="true" *)reg  [11:00]   tx_data_i_d5_d ;
(* MARK_DEBUG="true" *)reg  [11:00]   tx_data_i_d6_d ;
(* MARK_DEBUG="true" *)reg  [11:00]   tx_data_i_d7_d ;
(* MARK_DEBUG="true" *)reg  [11:00]   tx_data_i_d8_d ;


(* MARK_DEBUG="true" *)reg            rx_equal_tx_d  ;
(* MARK_DEBUG="true" *)reg            tune_error_d   ;
(* MARK_DEBUG="true" *)reg  [10:00]   equal_cnt_d    ;

always @(posedge clk_rx ) begin
rx_data_i0_d <= rx_data_i0 ;
rx_data_q0_d <= rx_data_q0 ;
rx_data_i1_d <= rx_data_i1 ;
rx_data_q1_d <= rx_data_q1 ;
tune_error_d   <= tune_error   ;
equal_cnt_d    <= equal_cnt    ;
end

always @(posedge clk_rx ) begin
tx_data_i_d4_d <= tx_data_i_d4 ;
tx_data_i_d5_d <= tx_data_i_d5 ;
tx_data_i_d6_d <= tx_data_i_d6 ;
tx_data_i_d7_d <= tx_data_i_d7 ;
tx_data_i_d8_d <= tx_data_i_d8 ;
rx_equal_tx_d  <= rx_equal_tx  ;
end

//===================================
// fpga debug
//===================================
(* MARK_DEBUG="true" *)reg              d_d9_cmp   ;
(* MARK_DEBUG="true" *)reg              d_d8_cmp   ;

always @(posedge clk_rx ) begin
d_d9_cmp <= d9_cmp ;
d_d8_cmp <= d8_cmp ;
end


endmodule

