module power_ctrl_top(
    input                      clk                   ,
    input                      rst                   ,
    input                      spi_finish            ,
    output  reg                power_cfg_valid       ,
    output  reg  [23:00]       power_cfg_data        ,
    output  reg                tx_power_finish       ,   
    input                      tx_power_valid        , // sync
    input        [08:00]       tx_power_atten          // sync
);

localparam  IDLE       = 2'd0;
localparam  TRANSFER   = 2'd1;
localparam  WAIT       = 2'd2;
localparam  FINISH     = 2'd3;

//==========================================
//   wires & regs
//==========================================
reg [02:00]  idx_cnt          ;

reg [01:00]  cs               ;
reg [01:00]  ns               ;

reg  [08:00]  tx_power_atten_latch ;

wire [23:00]  ctrl_data_1      ; // tx1
wire [23:00]  ctrl_data_2      ; // tx2
wire [08:00]  tx_power_atten_sync  ;
wire          tx_power_valid_sync  ;
wire          pluse_0           ;
wire          finish            ;

//========================================================================
//  funcation des
//========================================================================
assign finish = idx_cnt == 'd7 ? 1'b1 : 1'b0 ;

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
        tx_power_finish <= 1'b1;
    else
        tx_power_finish <= cs == FINISH   ? 1'b1 :
                           cs == TRANSFER ? 1'b0 :
                                            tx_power_finish ;
end

generate
    genvar i;
    for (i=0; i<= 8; i=i+1)
    begin
        sync_block u_sync_block_atten
        (
        .clk        ( clk                    ),         // clock to be sync'ed to
        .data_in    ( tx_power_atten[i]      ),         // Data to be 'synced'
        .data_out   ( tx_power_atten_sync[i] )          // synced data
        );
    end
endgenerate

sync_block u_sync_block_1
(
  .clk        ( clk                  ),         // clock to be sync'ed to
  .data_in    ( tx_power_valid       ),         // Data to be 'synced'
  .data_out   ( tx_power_valid_sync  )          // synced data
);

edge_detector u_edge_0(
    .clk               ( clk                 ),
    .signal_in         ( tx_power_valid_sync ),
    .edge_detect_pulse ( pluse_0             )
);

always @(posedge clk ) begin
    if(rst)
        tx_power_atten_latch <= 1'b0;
    else if(pluse_0)
        tx_power_atten_latch <= tx_power_atten_sync ;
    else
        tx_power_atten_latch <= cs == FINISH ? 1'b0 : tx_power_atten_latch;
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
        power_cfg_valid <= 1'b0;
    else
        power_cfg_valid <= cs == TRANSFER ? 1'b1 : 1'b0;
end

always @(posedge clk ) begin
    if(rst)
        power_cfg_data <= 24'd0;
    else
        power_cfg_data <= {24{idx_cnt == 'd0}} & ctrl_data_1 |
                          {24{idx_cnt == 'd1}} & ctrl_data_1 |
                          {24{idx_cnt == 'd2}} & ctrl_data_1 |
                          {24{idx_cnt == 'd3}} & ctrl_data_1 |
                          {24{idx_cnt == 'd4}} & ctrl_data_2 |
                          {24{idx_cnt == 'd5}} & ctrl_data_2 |
                          {24{idx_cnt == 'd6}} & ctrl_data_2 |
                          {24{idx_cnt == 'd7}} & ctrl_data_2 ;  
end 

// Tx1 Atten
assign ctrl_data_1 = {24{idx_cnt == 3'd0}} & 24'h807c00 |
                     {24{idx_cnt == 3'd1}} & {16'h8073, tx_power_atten_latch[7:0]}     |
                     {24{idx_cnt == 3'd2}} & {16'h8074, 7'd0, tx_power_atten_latch[8]} |
                     {24{idx_cnt == 3'd3}} & 24'h807c40 ; 
// Tx2 Atten
assign ctrl_data_2 = {24{idx_cnt == 3'd4}} & 24'h807c00 |
                     {24{idx_cnt == 3'd5}} & {16'h8075, tx_power_atten_latch[7:0]}     |
                     {24{idx_cnt == 3'd6}} & {16'h8076, 7'd0, tx_power_atten_latch[8]} |
                     {24{idx_cnt == 3'd7}} & 24'h807c40 ; 

//===========================================
// FPGA DEBUG
//===========================================



endmodule