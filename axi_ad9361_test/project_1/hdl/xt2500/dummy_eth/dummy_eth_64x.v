//========================================================================= 
//  file name : dummy_eth_64x.v                                                 
//  project   : XU2410                                                        
//  author    : lvqifu                                                      
//  history   : created by lvqifu  at 2024/08/14                            
//  comments  : dummy eth trans                                           
//  Copyrights @2024,xiling technology,Co,Ltd.All Rights Reserved           
//========================================================================= 

module  dummy_eth_64x (
       input              clk                 ,
       input              rst                 ,
       input  [47:00]     dest_mac_addr       ,
       input  [47:00]     source_mac_addr     ,
       input  [31:00]     dest_ip_addr        ,
       input  [31:00]     source_ip_addr      ,
       input  [10:00]     frame_len           ,
       input  [19:00]     frame_interval_num  ,
       input              dummy_eth_en        ,
       output [63:00]     dummy_eth_tx_tdata  ,
       output [7:0]       dummy_eth_tx_tkeep  ,
       output             dummy_eth_tx_tvalid ,
       output             dummy_eth_tx_tlast  ,
       input              dummy_eth_tx_tready


);

localparam   IDLE              = 0;
localparam   SEND_CC_0         = 1; 
localparam   SEND_CC_1         = 2; 
localparam   SEND_CC_2         = 3; 
localparam   SEND_CC_3         = 4; 
localparam   SEND_CC_4         = 5; 
localparam   SEND_PAYLOAD      = 6;
localparam   INTER_FRAME_GAP   = 7;
//=================================================
// wires & regs
//=================================================
reg [19:0]     cnt = 20'd0;
wire           dummy_eth_en_d2; 
reg            dummy_eth_en_d3 = 1'b0;
reg [2:0]      state_cs;
reg [2:0]      state_ns;
wire           tready_valid;
//=================================================
// funcation des
//=================================================
assign tready_valid = dummy_eth_tx_tready & dummy_eth_tx_tvalid;

//sync_block # ( .INITIALISE ( 1'b0 ) ) u_sync_block(.clk( clk), .data_in ( dummy_eth_en),.data_out( dummy_eth_en_d2));
always @(posedge clk)
begin
   dummy_eth_en_d3  <= dummy_eth_en;
end
 
 always @(posedge clk)
     if (rst)
         state_cs <= IDLE;
     else
         state_cs <= state_ns;
         
 always @( * )
 begin
    state_ns = state_cs;
    case(state_cs)
    IDLE:  begin
                    if (dummy_eth_en_d3)
                        state_ns = SEND_CC_0;
                    else
                        state_ns = IDLE;
   end
   SEND_CC_0 :  state_ns = tready_valid ?  SEND_CC_1       : SEND_CC_0;  
   SEND_CC_1 :  state_ns = tready_valid ?  SEND_CC_2       : SEND_CC_1;  
   SEND_CC_2 :  state_ns = tready_valid ?  SEND_CC_3       : SEND_CC_2;  
   SEND_CC_3 :  state_ns = tready_valid ?  SEND_CC_4       : SEND_CC_3;  
   SEND_CC_4 :  state_ns = tready_valid ?  SEND_PAYLOAD : SEND_CC_4;  
  SEND_PAYLOAD:begin
                     if ( (cnt <= 'd8) & tready_valid)
                         state_ns = INTER_FRAME_GAP;
                     else
                         state_ns = SEND_PAYLOAD;
   end
   INTER_FRAME_GAP : begin
                     if ( cnt >= frame_interval_num)
                         state_ns = IDLE;
                     else
                         state_ns = INTER_FRAME_GAP;  
   end
 endcase
 end                        

 always @(posedge clk)
     if (rst)
         begin
            cnt  <= 'd0;
         end        
     else
         begin
         case (state_cs)
         IDLE : begin
                     cnt  <= dummy_eth_en_d3 ? frame_len - 11'd40 : 'd0;             
         end    
         SEND_PAYLOAD : begin
                     if (tready_valid)
                         cnt  <= cnt <= 'd8 ? 'd0 : cnt - 'd8; 
                     else 
                         cnt  <= cnt;
         end
         INTER_FRAME_GAP : begin
                     cnt  <= cnt == frame_interval_num ? 'd0 : cnt + 'd1;
         end
       endcase
     end   
wire pn_data_in_valid = state_cs == SEND_PAYLOAD;
wire [63:00]  pn_data_out;
wire          pn_data_out_valid;

pn_generate_64x u_pn_generate_64x (
                .clk          (clk         ),            
                .rst          (rst         ),            
                .enable       (dummy_eth_en_d3   ),            
                .init         (7'b1010010  ),            
                .i_data_valid (pn_data_in_valid),   
                .o_data       (pn_data_out        ),  
                .o_data_valid (pn_data_out_valid  )   

);

reg [15:00] ip_len = 16'd0;
always @(posedge clk)
begin
   ip_len  <= frame_len - 'd14; 
end
//wire [63:00] dummy_eth_tx_tdata_tmp =  {64{state_cs == SEND_CC_0}} & {dest_mac_addr,source_mac_addr[47:32]} |
//                             {64{state_cs == SEND_CC_1}} & {source_mac_addr[31:00],32'h08004500} |
//                             {64{state_cs == SEND_CC_2}} & {ip_len,16'habcd,16'h4000,8'h20,8'hfd} |
//                             {64{state_cs == SEND_CC_3}} & {16'h12cc,source_ip_addr,dest_ip_addr[31:16]} |
//                             {64{state_cs == SEND_CC_4}} & {dest_ip_addr[15:00],48'h000000000000} |
//                             {64{state_cs == SEND_PAYLOAD}} & pn_data_out;
// add 2 octs to monitor H-Mac                        
wire [63:00] dummy_eth_tx_tdata_tmp =  {64{state_cs == SEND_CC_0}} & {16'h0,dest_mac_addr} |
                             {64{state_cs == SEND_CC_1}} & {source_mac_addr[31:00],16'h0800} |
                             {64{state_cs == SEND_CC_2}} & {16'h4500,ip_len,16'habcd,16'h4000} |
                             {64{state_cs == SEND_CC_3}} & {8'h20,8'hfd,16'h12cc,source_ip_addr} |
                             {64{state_cs == SEND_CC_4}} & {dest_ip_addr,32'h00000000} |
                             {64{state_cs == SEND_PAYLOAD}} & pn_data_out;                             

assign dummy_eth_tx_tdata =  {dummy_eth_tx_tdata_tmp[07:00],
                              dummy_eth_tx_tdata_tmp[15:08],
                              dummy_eth_tx_tdata_tmp[23:16],
                              dummy_eth_tx_tdata_tmp[31:24],
                              dummy_eth_tx_tdata_tmp[39:32],
                              dummy_eth_tx_tdata_tmp[47:40],
                              dummy_eth_tx_tdata_tmp[55:48],
                              dummy_eth_tx_tdata_tmp[63:56]};
assign dummy_eth_tx_tkeep = (state_cs == SEND_PAYLOAD) & (cnt < 'd8) ?  ({8{cnt == 'd8}} & 8'b11111111 |          
                                                                            {8{cnt == 'd7}} & 8'b01111111 |          
                                                                            {8{cnt == 'd6}} & 8'b00111111 |          
                                                                            {8{cnt == 'd5}} & 8'b00011111 |          
                                                                            {8{cnt == 'd4}} & 8'b00001111 |          
                                                                            {8{cnt == 'd3}} & 8'b00000111 |          
                                                                            {8{cnt == 'd2}} & 8'b00000011 |          
                                                                            {8{cnt == 'd1}} & 8'b00000001) : 8'hff ; 
assign dummy_eth_tx_tvalid = (state_cs == SEND_CC_0) |
                             (state_cs == SEND_CC_1) |
                             (state_cs == SEND_CC_2) |
                             (state_cs == SEND_CC_3) |
                             (state_cs == SEND_CC_4) | 
                             (state_cs == SEND_PAYLOAD);
assign dummy_eth_tx_tlast = (state_cs == SEND_PAYLOAD) & (cnt <= 'd8) ; 
    


endmodule //dummy_eth_64x.v
