module misc_ctrl_top(
    input                      clk                   ,
    input                      rst                   ,
    input        [07:00]       spi_read_data         ,
    input                      spi_finish            ,
    output  reg                misc_cfg_valid        ,
    output  reg  [23:00]       misc_cfg_data         ,
    output  reg  [15:00]       agc_idx               ,
    output  wire               agc_idx_valid         ,
    output  reg                tx_lo_finish          ,     
    input                      tx_lo_valid           , // sync
    input                      tx_lo_state             // sync tx_lo_power_down
);

localparam  IDLE       = 2'd0;
localparam  TRANSFER   = 2'd1;
localparam  WAIT       = 2'd2;
localparam  FINISH     = 2'd3;

//==========================================
//   wires & regs
//==========================================
reg [02:00]  idx_cnt          ;

reg [23:00]  agc_0            ; // 24'h8109xx
reg [23:00]  agc_1            ; // 24'h810cxx
reg [04:00]  agc_idx_valid_dly;

reg [01:00]  cs               ;
reg [01:00]  ns               ;

reg         tx_lo_state_latch ;

wire [23:00]  ctrl_data_0      ; // TX -> RX
wire [23:00]  ctrl_data_1      ; // RX -> TX
wire          tx_lo_state_sync  ;
wire          tx_lo_valid_sync  ;
wire          pluse_0           ;
wire          finish            ;

//========================================================================
//  funcation des
//========================================================================
assign finish = tx_lo_state_latch ? (idx_cnt == 'd4 ? 1'b1 : 1'b0) : (idx_cnt == 'd5 ? 1'b1 : 1'b0 );
assign agc_idx_valid = |agc_idx_valid_dly;

always @(posedge clk) begin
    if(rst)
        cs <= IDLE;
    else
        cs <= ns;
end

always @(*) begin
    if(rst) begin
        ns = IDLE;
    end
    else begin
        ns = cs;
        case (cs)
        IDLE     : ns = pluse_0 ? TRANSFER : IDLE; 
        TRANSFER : ns = WAIT;
        WAIT     : ns = spi_finish ? (finish ? FINISH : TRANSFER) : WAIT;
        FINISH   : ns = IDLE;
        default  : ns = IDLE;
        endcase
    end
end

always @(posedge clk ) begin
    if(rst)
        tx_lo_finish <= 1'b1;
    else
        tx_lo_finish <= cs == FINISH   ? 1'b1 :
                        cs == TRANSFER ? 1'b0 :
                                         tx_lo_finish ;  
end

sync_block u_sync_block_0
(
  .clk        ( clk              ),         // clock to be sync'ed to
  .data_in    ( tx_lo_state      ),         // Data to be 'synced'
  .data_out   ( tx_lo_state_sync )          // synced data
);

sync_block u_sync_block_1
(
  .clk        ( clk               ),         // clock to be sync'ed to
  .data_in    ( tx_lo_valid       ),         // Data to be 'synced'
  .data_out   ( tx_lo_valid_sync  )          // synced data
);

edge_detector u_edge_0(
    .clk               ( clk              ),
    .signal_in         ( tx_lo_valid_sync ),
    .edge_detect_pulse ( pluse_0          )
);

always @(posedge clk ) begin
    if(rst)
        tx_lo_state_latch <= 1'b0;
    else if(pluse_0)
        tx_lo_state_latch <= tx_lo_state_sync ;
    else
        tx_lo_state_latch <= cs == FINISH ? 1'b0 : tx_lo_state_latch;
end

always @(posedge clk ) begin
    if(rst)
        idx_cnt <= 'd0;
    else if(cs == FINISH)
        idx_cnt <= 'd0;
    else
        idx_cnt <= spi_finish ? idx_cnt + 1 : idx_cnt;
end

always @(posedge clk ) begin
    if(rst)
        misc_cfg_valid <= 1'b0;
    else
        misc_cfg_valid <= cs == TRANSFER ? 1'b1 : 1'b0;
end

always @(posedge clk ) begin
    if(rst)
        misc_cfg_data <= 24'd0;
    else
        // misc_cfg_data <= ~tx_lo_state_latch ? ctrl_data_1 :
        //                      idx_cnt == 'd2 ? agc_0       : 
        //                      idx_cnt == 'd3 ? agc_1       :
        //                                       ctrl_data_0 ;
        misc_cfg_data <= {24{~tx_lo_state_latch}}                  & ctrl_data_1 |
                         {24{ tx_lo_state_latch & idx_cnt == 'd0}} & ctrl_data_0 |
                         {24{ tx_lo_state_latch & idx_cnt == 'd1}} & ctrl_data_0 |
                         {24{ tx_lo_state_latch & idx_cnt == 'd2}} & agc_0       |
                         {24{ tx_lo_state_latch & idx_cnt == 'd3}} & agc_1       |
                         {24{ tx_lo_state_latch & idx_cnt == 'd4}} & ctrl_data_0 ;  
end 

// read 
always @(posedge clk ) begin
    if(rst)
        agc_0 <= 24'h81094c;
    else
        agc_0 <= ~tx_lo_state_latch & idx_cnt == 'd1 & spi_finish ? {16'h8109, spi_read_data} : agc_0 ;
end

always @(posedge clk ) begin
    if(rst)
        agc_1 <= 24'h810c4c;
    else
        agc_1 <= ~tx_lo_state_latch & idx_cnt == 'd2 & spi_finish ? {16'h810c, spi_read_data} : agc_1 ;
end

always @(posedge clk ) begin
    if(rst)
        agc_idx <= 16'h0000;
    else
        agc_idx <= ~tx_lo_state_latch & idx_cnt == 'd2 & spi_finish ? {agc_0[07:00], spi_read_data} : agc_idx ;
end

always @(posedge clk ) begin
    if(rst)
        agc_idx_valid_dly <= 5'b00000;
    else
        agc_idx_valid_dly <= {agc_idx_valid_dly[3:0], ~tx_lo_state_latch & idx_cnt == 'd2 & spi_finish};
end

// TX -> RX + write 2 agc 
assign ctrl_data_0 = {24{idx_cnt == 3'd0}} & 24'h805110 |
                     {24{idx_cnt == 3'd1}} & 24'h80fb08 |
                     {24{idx_cnt == 3'd2}} & 24'h000000 | // write agc_0
                     {24{idx_cnt == 3'd3}} & 24'h000000 | // write agc_1
                     {24{idx_cnt == 3'd4}} & 24'h80fb0b ; 

// RX -> TX + plus read 2 channel agc
assign ctrl_data_1 = {24{idx_cnt == 3'd0}} & 24'h805100 |
                     {24{idx_cnt == 3'd1}} & 24'h010900 | // read
                     {24{idx_cnt == 3'd2}} & 24'h010c00 | // read
                     {24{idx_cnt == 3'd3}} & 24'h80fb08 |
                     {24{idx_cnt == 3'd4}} & 24'h810900 | // write
                     {24{idx_cnt == 3'd5}} & 24'h810c00 ; // write
// assign ctrl_data_1 = 24'h02b300;

//===========================================
// FPGA DEBUG
//===========================================
// (* MARK_DEBUG="true" *) reg  [02:0]   d_idx_cnt           ;
// (* MARK_DEBUG="true" *) reg  [01:0]   d_cs                ;
// (* MARK_DEBUG="true" *) reg           d_spi_finish        ;
// (* MARK_DEBUG="true" *) reg           d_finish            ;
// (* MARK_DEBUG="true" *) reg           d_misc_cfg_valid    ;
// (* MARK_DEBUG="true" *) reg  [23:00]  d_misc_cfg_data     ;
// (* MARK_DEBUG="true" *) reg  [07:00]  d_spi_read_data     ;
// (* MARK_DEBUG="true" *) reg           d_tx_lo_state_latch ;
// (* MARK_DEBUG="true" *) reg           d_tx_lo_state_sync  ;
// (* MARK_DEBUG="true" *) reg           d_tx_lo_valid_sync  ;
// (* MARK_DEBUG="true" *) reg           d_pluse_0           ;

// always @(posedge clk ) begin
// d_idx_cnt           <= idx_cnt           ;
// d_cs                <= cs                ;
// d_spi_finish        <= spi_finish        ;
// d_finish            <= finish            ;
// d_misc_cfg_valid    <= misc_cfg_valid    ;
// d_misc_cfg_data     <= misc_cfg_data     ;
// d_spi_read_data     <= spi_read_data     ;
// d_tx_lo_state_latch <= tx_lo_state_latch ;
// d_tx_lo_state_sync  <= tx_lo_state_sync  ;
// d_tx_lo_valid_sync  <= tx_lo_valid_sync  ;
// d_pluse_0           <= pluse_0           ;
// end

endmodule