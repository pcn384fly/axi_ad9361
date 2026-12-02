module ad9361_spi_mux (
    input   wire              pclk                ,
    input   wire              prst                ,
    input   wire              penable             ,
    input   wire [31:00]      paddr               ,
    input   wire              pwrite              ,
    input   wire [31:00]      pwdata              ,
    input   wire              psel                ,
    output  wire [31:00]      prdata              ,
    input                     clk                 ,
    input                     rst                 ,
    output                    spi_clk             ,
    input                     spi_miso            ,
    output                    spi_mosi            ,
    output                    spi_csn             ,   
    input                     tx_lo_valid         , // sync
    input                     tx_lo_state         , // sync
    output  wire              tx_lo_finish        ,
    input   wire [05:00]      tx_freq_word        , // from which domain ?
    input   wire [05:00]      rx_freq_word        , // from which domain ?
    input   wire              zl_freq_word_valid  , // from which domain ?
    output  wire              zl_freq_level       ,
    input   wire              tx_freq_config         ,
    input   wire              rx_freq_config         ,
    input   wire              rx_freq_switch_to_comm ,
    output  wire              freq_change_finish     ,
    input                     tx_power_valid      , // sync
    input        [08:00]      tx_power_atten      , // sync
    output  wire              tx_power_finish     ,
    output  wire [15:00]      agc_idx             ,
    output  wire              agc_idx_valid       , 
    input                     arm_valid           ,
    input   wire [23:00]      arm_cfg_data        ,
    output  reg  [07:00]      spi_read_latch       
);

parameter DEV_STA = 1;

//==========================================
//   wires & regs
//==========================================
wire           finish           ;
wire           cfg_data_valid   ;
wire  [23:00]  cfg_data         ;
wire  [07:00]  spi_read_data    ;

wire           misc_cfg_valid   ;
wire  [23:00]  misc_cfg_data    ;

wire           freq_cfg_valid   ;
wire  [23:00]  freq_cfg_data    ;

wire           power_cfg_valid  ;
wire  [23:00]  power_cfg_data   ;

reg   [23:00]  misc_cfg_data_latch   ;
reg            misc_cfg_valid_latch  ;

reg            freq_cfg_valid_latch ;
reg   [23:00]  freq_cfg_data_latch  ;
reg            freq_ctrl            ;

reg            power_cfg_valid_latch ;
reg   [23:00]  power_cfg_data_latch  ;
reg            power_ctrl            ;

reg            arm_valid_latch    ;
reg   [23:00]  arm_cfg_data_latch ;
reg            arm_ctrl           ;
reg   [02:00]  cfg_valid_dly      ;

wire           arm_valid_sync ;
wire           pluse_0 ;
wire           pluse_1 ;
wire           pluse_2 ;
wire           pluse_3 ;

wire  [03:00]  req  ;
wire  [03:00]  sel  ;

edge_detector u_edge_0(
    .clk               ( clk            ),
    .signal_in         ( misc_cfg_valid ),
    .edge_detect_pulse ( pluse_0        )
);

sync_block u_sync_block_2
(
  .clk        ( clk            ),         // clock to be sync'ed to
  .data_in    ( arm_valid      ),         // Data to be 'synced'
  .data_out   ( arm_valid_sync )          // synced data
);

edge_detector u_edge_3(
    .clk               ( clk            ),
    .signal_in         ( arm_valid_sync ),
    .edge_detect_pulse ( pluse_3        )
);

edge_detector u_edge_2(
    .clk               ( clk             ),
    .signal_in         ( power_cfg_valid ),
    .edge_detect_pulse ( pluse_2         )
);

edge_detector u_edge_1(
    .clk               ( clk            ),
    .signal_in         ( freq_cfg_valid ),
    .edge_detect_pulse ( pluse_1        )
);

always @(posedge clk ) begin
    if(rst)
    begin
        misc_cfg_data_latch  <= 24'd0;
        misc_cfg_valid_latch <= 1'b0;
    end
    else if(sel[0] & finish)
    begin
        misc_cfg_data_latch  <= 24'd0;
        misc_cfg_valid_latch <= 1'b0;
    end
    else if(pluse_0)
    begin
        misc_cfg_data_latch  <= misc_cfg_data;
        misc_cfg_valid_latch <= 1'b1; 
    end
    else
    begin
        misc_cfg_data_latch  <= misc_cfg_data_latch  ;
        misc_cfg_valid_latch <= misc_cfg_valid_latch ;
    end
end

always @(posedge clk ) begin
    if(rst)
    begin
        freq_cfg_data_latch  <= 24'd0;
        freq_cfg_valid_latch <= 1'b0;
    end
    else if(sel[1] & finish)
    begin
        freq_cfg_data_latch  <= 24'd0;
        freq_cfg_valid_latch <= 1'b0;
    end
    else if(pluse_1)
    begin
        freq_cfg_data_latch  <= freq_cfg_data;
        freq_cfg_valid_latch <= 1'b1; 
    end
    else
    begin
        freq_cfg_data_latch  <= freq_cfg_data_latch  ;
        freq_cfg_valid_latch <= freq_cfg_valid_latch ;
    end
end

always @(posedge clk ) begin
    if(rst)
    begin
        power_cfg_data_latch  <= 24'd0;
        power_cfg_valid_latch <= 1'b0;
    end
    else if(sel[2] & finish)
    begin
        power_cfg_data_latch  <= 24'd0;
        power_cfg_valid_latch <= 1'b0;
    end
    else if(pluse_2)
    begin
        power_cfg_data_latch  <= power_cfg_data;
        power_cfg_valid_latch <= 1'b1; 
    end
    else
    begin
        power_cfg_data_latch  <= power_cfg_data_latch  ;
        power_cfg_valid_latch <= power_cfg_valid_latch ;
    end    
end

always @(posedge clk ) begin
    if(rst)
    begin
        arm_valid_latch    <= 1'b0;
        arm_cfg_data_latch <= 24'hffffff;
    end
    else if(sel[3] & finish)
    begin
        arm_valid_latch    <= 1'b0;
        arm_cfg_data_latch <= 24'hffffff;        
    end
    else if(pluse_3)
    begin
        arm_valid_latch    <= 1'b1;
        arm_cfg_data_latch <= arm_cfg_data;
    end
    else
    begin
        arm_valid_latch    <= arm_valid_latch   ; 
        arm_cfg_data_latch <= arm_cfg_data_latch;  
    end   
end

assign req = { arm_valid_latch                                             ,
               power_cfg_valid_latch& ~arm_ctrl                            ,
               freq_cfg_valid_latch & ~arm_ctrl & ~power_ctrl              ,
               misc_cfg_valid_latch & ~arm_ctrl & ~power_ctrl & ~freq_ctrl  
             }; // bit0 high priority
assign sel = req & (~req + 'b1);

always @(posedge clk ) begin
    if(rst)
        arm_ctrl <= 1'b0;
    else if(finish)
        arm_ctrl <= 1'b0;
    else if(sel[3])
        arm_ctrl <= 1'b1;
    else
        arm_ctrl <= arm_ctrl;
end

always @(posedge clk ) begin
    if(rst)
        power_ctrl <= 1'b0;
    else if(finish)
        power_ctrl <= 1'b0;
    else if(sel[2])
        power_ctrl <= 1'b1;
    else
        power_ctrl <= power_ctrl;
end

always @(posedge clk ) begin
    if(rst)
        freq_ctrl <= 1'b0;
    else if(finish)
        freq_ctrl <= 1'b0;
    else if(sel[1])
        freq_ctrl <= 1'b1;
    else
        freq_ctrl <= freq_ctrl;
end

always @(posedge clk ) begin
    if(rst)
        cfg_valid_dly <= 3'd0;
    else if(finish)
        cfg_valid_dly <= 3'd0;
    else
        cfg_valid_dly <= {cfg_valid_dly[1:0],|sel}; 
end

assign cfg_data_valid = ~cfg_valid_dly[2] & cfg_valid_dly[1] ;
assign cfg_data       = sel[3] ? arm_cfg_data_latch  :
                        sel[2] ? power_cfg_data_latch:
                        sel[1] ? freq_cfg_data_latch :
                        sel[0] ? misc_cfg_data_latch :
                                 24'h000000          ;

SPI_9361 u_SPI_9361(
	.reset             (  rst             )     ,
	.clock             (  clk             )     ,
	.enable            (  cfg_data_valid  )     ,
	.data_in           (  cfg_data        )     ,
	.data_out          (  spi_read_data   )     , // read spi data
	.sclk              (  spi_clk         )     ,
	.sdata             (  spi_mosi        )     ,
    .csn               (  spi_csn         )     ,
	.sdata_in          (  spi_miso        )     ,
	.finish            (  finish          )   
);

always @(posedge clk ) begin
    spi_read_latch <= finish & ~arm_cfg_data_latch[23]? spi_read_data : spi_read_latch;
end

misc_ctrl_top u_misc_ctrl_top (
    .clk                   ( clk             ),
    .rst                   ( rst             ),
    .spi_read_data         ( spi_read_data   ),
    .spi_finish            ( sel[0] & finish ),
    .misc_cfg_valid        ( misc_cfg_valid  ),
    .misc_cfg_data         ( misc_cfg_data   ),
    .agc_idx               ( agc_idx         ),
    .agc_idx_valid         ( agc_idx_valid   ),
    .tx_lo_finish          ( tx_lo_finish    ), 
    .tx_lo_valid           ( tx_lo_valid     ), // sync
    .tx_lo_state           ( tx_lo_state     )  // sync
);


generate
if (DEV_STA == 1) begin
freq_change_top u_freq_change_top(
    .pclk                    ( pclk    ),
    .prst                    ( prst    ),
    .penable                 ( penable ),
    .paddr                   ( paddr   ),
    .pwrite                  ( pwrite  ),
    .pwdata                  ( pwdata  ),
    .psel                    ( psel    ),
    .prdata                  ( prdata  ),
    .clk                     ( clk                ),
    .rst                     ( rst                ),
    .spi_finish              ( sel[1] & finish    ),
    .spi_read_data           ( spi_read_data      ),
    .freq_cfg_valid          ( freq_cfg_valid     ),
    .freq_cfg_data           ( freq_cfg_data      ),
    .tx_freq_word            ( tx_freq_word       ), // from which domain
    .rx_freq_word            ( rx_freq_word       ), // from which domain
    .zl_freq_word_valid      ( zl_freq_word_valid ), // from which domain
    .tx_freq_config          ( tx_freq_config         ),
    .rx_freq_config          ( rx_freq_config         ),
    .rx_freq_switch_to_comm  ( rx_freq_switch_to_comm ),
    .freq_change_finish      ( freq_change_finish     ),
    .zl_freq_level           ( zl_freq_level      )
);
end else begin
uav_freq_change_top u_uav_freq_change_top(
    .pclk                    ( pclk    ),
    .prst                    ( prst    ),
    .penable                 ( penable ),
    .paddr                   ( paddr   ),
    .pwrite                  ( pwrite  ),
    .pwdata                  ( pwdata  ),
    .psel                    ( psel    ),
    .prdata                  ( prdata  ),
    .clk                     ( clk                ),
    .rst                     ( rst                ),
    .spi_finish              ( sel[1] & finish    ),
    .spi_read_data           ( spi_read_data      ),
    .freq_cfg_valid          ( freq_cfg_valid     ),
    .freq_cfg_data           ( freq_cfg_data      ),
    .tx_freq_word            ( tx_freq_word       ), // from which domain
    .rx_freq_word            ( rx_freq_word       ), // from which domain
    .zl_freq_word_valid      ( zl_freq_word_valid ), // from which domain
    .tx_freq_config          ( tx_freq_config         ),
    .rx_freq_config          ( rx_freq_config         ),
    .rx_freq_switch_to_comm  ( rx_freq_switch_to_comm ),
    .freq_change_finish      ( freq_change_finish     ),
    .zl_freq_level           ( zl_freq_level      )
);

end
endgenerate

power_ctrl_top u_power_ctrl_top(
    .clk                   ( clk             ),
    .rst                   ( rst             ),
    .spi_finish            ( sel[2] & finish ),
    .power_cfg_valid       ( power_cfg_valid ),
    .power_cfg_data        ( power_cfg_data  ),
    .tx_power_finish       ( tx_power_finish ),   
    .tx_power_valid        ( tx_power_valid  ), // sync
    .tx_power_atten        ( tx_power_atten  )  // sync
);


//===========================================
// FPGA DEBUG
//===========================================
// (* MARK_DEBUG="true" *)reg          cfg_data_valid_d  ;
// (* MARK_DEBUG="true" *)reg  [23:0]        cfg_data_d  ;
// (* MARK_DEBUG="true" *)reg  [07:00]  spi_read_data_d  ;
// (* MARK_DEBUG="true" *)reg  [07:00] spi_read_latch_d  ;
// (* MARK_DEBUG="true" *)reg                  finish_d  ;
// (* MARK_DEBUG="true" *)reg          misc_cfg_valid_latch_d ;
// (* MARK_DEBUG="true" *)reg  [23:00]  misc_cfg_data_latch_d ;
// (* MARK_DEBUG="true" *)reg          freq_cfg_valid_latch_d ;
// (* MARK_DEBUG="true" *)reg  [23:00]  freq_cfg_data_latch_d ;
// (* MARK_DEBUG="true" *)reg              arm_valid_latch_d  ;
// (* MARK_DEBUG="true" *)reg  [23:00]  arm_cfg_data_latch_d  ;
// (* MARK_DEBUG="true" *)reg                     arm_ctrl_d  ;
// (* MARK_DEBUG="true" *)reg  [02:00]       cfg_valid_dly_d  ;
// (* MARK_DEBUG="true" *)reg  [02:00]                 req_d  ;
// (* MARK_DEBUG="true" *)reg  [02:00]                 sel_d  ;
// (* MARK_DEBUG="true" *)reg                      pluse_0_d  ;
// (* MARK_DEBUG="true" *)reg                      pluse_1_d  ;

        
// always @(posedge clk ) begin
// cfg_data_valid_d <= cfg_data_valid ;
//       cfg_data_d <=       cfg_data ;
//  spi_read_data_d <=  spi_read_data ;
// spi_read_latch_d <= spi_read_latch ;
//         finish_d <=         finish ;
// end

// always @(posedge clk ) begin
//  misc_cfg_data_latch_d <= misc_cfg_data_latch  ;
// misc_cfg_valid_latch_d <= misc_cfg_valid_latch ;
// freq_cfg_valid_latch_d <= freq_cfg_valid_latch ;
//  freq_cfg_data_latch_d <=  freq_cfg_data_latch ;
//    arm_valid_latch_d <=    arm_valid_latch ;
// arm_cfg_data_latch_d <= arm_cfg_data_latch ;
//           arm_ctrl_d <=           arm_ctrl ;
//      cfg_valid_dly_d <=      cfg_valid_dly ;
//                req_d <=                req ;
//                sel_d <=                sel ;
//            pluse_0_d <=            pluse_0 ;
//            pluse_1_d <=            pluse_1 ;
// end



endmodule