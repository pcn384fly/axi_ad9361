module freq_change_ctrl(
    input                      clk                   ,
    input                      rst                   ,
    input   wire [05:00]       tx_freq_word          , // frome which domain
    input   wire [05:00]       rx_freq_word          ,
    input   wire               zl_freq_word_valid    , // frome which domain
    input   wire               freq_change_complete  ,
    output  reg  [01:00]       freq_change_level     , // [tx:rx]
    output  reg  [05:00]       tx_freq_word_use      ,
    output  reg  [05:00]       rx_freq_word_use               
);

reg [05:00]      rx_freq_word_latch       ;
reg [05:00]      tx_freq_word_latch       ;
reg [5:0]        zl_freq_word_valid_dly   ;
reg              sync_one_cycle_pulse_dly ;
wire             sync_zl_freq_word_valid  ;
wire             sync_one_cycle_pulse     ;
wire             rx_update_valid          ;
wire             tx_update_valid          ;

assign sync_one_cycle_pulse = ~zl_freq_word_valid_dly[5] & zl_freq_word_valid_dly[4];
always @(posedge clk ) begin
    if(rst)
        zl_freq_word_valid_dly <= 6'b000000;
    else
        zl_freq_word_valid_dly <= {zl_freq_word_valid_dly[4:0], sync_zl_freq_word_valid};
end

sync_block u_sync_block
(
  .clk        ( clk                     ) ,         // clock to be sync'ed to
  .data_in    ( zl_freq_word_valid      ) ,         // Data to be 'synced'
  .data_out   ( sync_zl_freq_word_valid )           // synced data
);

always @(posedge clk ) begin
    sync_one_cycle_pulse_dly <= sync_one_cycle_pulse ;
end

assign rx_update_valid = sync_one_cycle_pulse_dly ? (rx_freq_word_use == rx_freq_word_latch ? 0 : 1) : 0; 
assign tx_update_valid = sync_one_cycle_pulse_dly ? (tx_freq_word_use == tx_freq_word_latch ? 0 : 1) : 0; 
always @(posedge clk ) begin
    if(rst)
        tx_freq_word_latch <= 6'd0;
    else
        if(sync_one_cycle_pulse)
            tx_freq_word_latch <= tx_freq_word;
        else
            tx_freq_word_latch <= tx_freq_word_latch;
end

always @(posedge clk ) begin
    if(rst)
        rx_freq_word_latch <= 6'd0;
    else
        if(sync_one_cycle_pulse)
            rx_freq_word_latch <= rx_freq_word ;
        else
            rx_freq_word_latch <= rx_freq_word_latch;
end

always @(posedge clk ) begin
    if(rst)
        tx_freq_word_use <= 6'd0; // default freq
    else
        if(sync_one_cycle_pulse_dly)
            tx_freq_word_use <= tx_freq_word_latch;
        else
            tx_freq_word_use <= tx_freq_word_use;
end

always @(posedge clk ) begin
    if(rst)
        rx_freq_word_use <= 6'd0; // default freq
    else
        if(sync_one_cycle_pulse_dly)
            rx_freq_word_use <= rx_freq_word_latch;
        else
            rx_freq_word_use <= rx_freq_word_use;
end

always @(posedge clk ) begin
    if(rst)
        freq_change_level <= 2'b00;
    else if(rx_update_valid | tx_update_valid)
        freq_change_level <= {2{rx_update_valid}} & 2'b01 |
                             {2{tx_update_valid}} & 2'b10 ;
    else if(freq_change_complete)
        freq_change_level <= 2'b00;
    else
        freq_change_level <= freq_change_level;
end


//===========================================
// FPGA DEBUG
//===========================================
// (* MARK_DEBUG="true" *)reg          freq_change_complete_d    ;
// (* MARK_DEBUG="true" *)reg          sync_one_cycle_pulse_d    ;

// always @(posedge clk ) begin
// freq_change_complete_d <= freq_change_complete ;
// sync_one_cycle_pulse_d <= sync_one_cycle_pulse ;
// end

endmodule