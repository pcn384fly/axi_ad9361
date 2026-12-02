module PRBS_gen (
    input               clk               ,
    input               rst_clk           ,
    input               bist_enable       ,
    output  reg         bist_data_vld     ,
    output  reg [11:00] bist_i_data       ,
    output  reg [11:00] bist_q_data       
);

reg  [15:00] prbs_data;
wire [15:00] prbs_data_rev;
wire         bist_enable_sync;

sync_block u_sync_block_0
(
  .clk      ( clk ),     
  .data_in  ( bist_enable ), 
  .data_out ( bist_enable_sync ) 
);

always @(posedge clk ) begin
    if( rst_clk )
        prbs_data <= 16'h0A54;/*this is the seed value */
    else if( bist_enable_sync == 1'b0 )
        prbs_data <= 16'h0A54;/*this is the seed value */
    else
        prbs_data <= { (prbs_data[0] ^prbs_data[1] ^ prbs_data[2] ^ prbs_data[3] ^
        prbs_data[4] ^ prbs_data[5] ^ prbs_data[6] ^ prbs_data[7] ^
        prbs_data[8] ^ prbs_data[9] ^ prbs_data[10] ^ prbs_data[11] ^
        prbs_data[13] ^ prbs_data[14] ), prbs_data[15:1]};   
end

 
assign prbs_data_rev = {
prbs_data[0],prbs_data[1],prbs_data[2],prbs_data[3],
prbs_data[4],prbs_data[5],prbs_data[6],prbs_data[7],
prbs_data[8],prbs_data[9],prbs_data[10],prbs_data[11],
prbs_data[12],prbs_data[13],prbs_data[14],prbs_data[15]};

always @(posedge clk ) begin
bist_i_data <= prbs_data[11:00];
bist_q_data <= prbs_data_rev[11:00];
end

always @(posedge clk ) begin
    if(rst_clk)
        bist_data_vld <= 1'b0;
    else
        bist_data_vld <= bist_enable_sync;
end



    
endmodule
