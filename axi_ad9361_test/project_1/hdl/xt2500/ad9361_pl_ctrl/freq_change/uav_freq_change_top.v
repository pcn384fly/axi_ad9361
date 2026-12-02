module uav_freq_change_top(
    input   wire               pclk             ,
    input   wire               prst             ,
    input   wire               penable          ,
    input   wire [31:00]       paddr            ,
    input   wire               pwrite           ,
    input   wire [31:00]       pwdata           ,
    input   wire               psel             ,
    output  wire [31:00]       prdata           ,
    input                      clk                   ,
    input                      rst                   ,
    input                      spi_finish            ,
    input        [07:00]       spi_read_data         ,
    output  reg                freq_cfg_valid        ,
    output  reg  [23:00]       freq_cfg_data         ,
    input   wire [05:00]       tx_freq_word          , // from which domain
    input   wire [05:00]       rx_freq_word          ,
    input   wire               zl_freq_word_valid    , // from which domain
    input   wire               tx_freq_config        , // ad9361_clk
    input   wire               rx_freq_config        , // ad9361_clk
    input   wire               rx_freq_switch_to_comm, // ad9361_clk
    output  reg                freq_change_finish    ,
    output  wire               zl_freq_level         
);

localparam  IDLE             = 3'd0;
localparam  CHECK_STAGE      = 3'd1;
localparam  TRANS            = 3'd2;
localparam  WAIT_TRANS       = 3'd3;
localparam  FINISH           = 3'd4;

//==========================================
//   wires & regs
//==========================================
reg [07:00]  tx_data_regs [0:15];
reg [07:00]  rx_data_regs [0:15];
reg [07:00]  rx_sense_data_regs [0:15];

reg [07:00]  tx_reg004_regs            ;
reg [07:00]  rx_reg004_regs            ;
reg [07:00]  rx_sense_reg004_regs      ;

reg [01:00]  stage  ;

reg [02:00]  cs               ;
reg [02:00]  ns               ;
reg [06:00]  idx_cmd_val      ;
reg [06:00]  idx_cmd          ;

wire         pluse_0       ;
wire         pluse_stage_0 ;
wire         pluse_stage_1 ;
wire         pluse_stage_2 ;
wire         sync_tx_freq_config         ;
wire         sync_rx_freq_config         ;
wire         sync_rx_freq_switch_to_comm ;

wire  [01:00]       freq_change_level    ; // [tx:rx]
wire                freq_change_complete ;
wire  [05:00]       tx_freq_word_use     ;
wire  [05:00]       rx_freq_word_use     ;
wire  [23:00]       tx_freq_config_seq   ;
wire  [23:00]       rx_freq_config_seq   ;
wire  [23:00]       stage_2_config_seq   ;
wire  [23:00]       tx_normal_cmd        ;
wire  [23:00]       tx_program_data      ;
wire  [23:00]       rx_normal_cmd        ;
wire  [23:00]       rx_program_data      ;
wire  [23:00]       rx_sense_cmd         ;
wire  [23:00]       sense_prog_data      ;

wire  [07:00]       tx_data              ;
wire  [07:00]       rx_data              ;
wire  [07:00]       sense_data           ;

wire  [31:00]       tx_data_0            ; // tx_val[3] , tx_val[2] , tx_val[1] , tx_val[0]
wire  [31:00]       tx_data_1            ; // tx_val[7] , tx_val[6] , tx_val[5] , tx_val[4]
wire  [31:00]       tx_data_2            ; // tx_val[11], tx_val[10], tx_val[9] , tx_val[8]
wire  [31:00]       tx_data_3            ; // tx_val[15], tx_val[14], tx_val[13], tx_val[12]

wire  [31:00]       rx_data_0            ;
wire  [31:00]       rx_data_1            ;
wire  [31:00]       rx_data_2            ;
wire  [31:00]       rx_data_3            ;

wire  [31:00]       rx_sense_data_0      ;
wire  [31:00]       rx_sense_data_1      ;
wire  [31:00]       rx_sense_data_2      ;
wire  [31:00]       rx_sense_data_3      ;

wire  [07:00]       tx_reg004            ;
wire  [07:00]       rx_reg004            ;
wire  [07:00]       rx_sense_reg004      ;
wire  [23:00]       tx_prog_reg004       ;
wire  [23:00]       rx_prog_reg004       ;
wire  [23:00]       sense_prog_reg004    ;


//========================================================================
//  funcation des
//========================================================================
// assign tx_fast_lock_profie = {16'h829A, tx_freq_word_use[2:0], 5'h1 } ;
// assign rx_fast_lock_profie = {16'h825A, rx_freq_word_use[2:0], 5'h1 } ;
assign zl_freq_level = |freq_change_level;
assign freq_change_complete = cs == FINISH ? 1'b1 : 1'b0;

freq_change_apb u_freq_change_apb (
    .pclk             ( pclk    ),
    .prst             ( prst    ),
    .penable          ( penable ),
    .paddr            ( paddr   ),
    .pwrite           ( pwrite  ),
    .pwdata           ( pwdata  ),
    .psel             ( psel    ),
    .prdata           ( prdata  ),
    .tx_reg004        ( tx_reg004       ),
    .tx_data_0        ( tx_data_0       ),
    .tx_data_1        ( tx_data_1       ),
    .tx_data_2        ( tx_data_2       ),
    .tx_data_3        ( tx_data_3       ),
    .rx_reg004        ( rx_reg004       ),
    .rx_data_0        ( rx_data_0       ),
    .rx_data_1        ( rx_data_1       ),
    .rx_data_2        ( rx_data_2       ),
    .rx_data_3        ( rx_data_3       ),
    .rx_sense_reg004  ( rx_sense_reg004 ),
    .rx_sense_data_0  ( rx_sense_data_0 ),
    .rx_sense_data_1  ( rx_sense_data_1 ),
    .rx_sense_data_2  ( rx_sense_data_2 ),
    .rx_sense_data_3  ( rx_sense_data_3 )
);

freq_change_ctrl u_freq_change_ctrl (
    .clk                   ( clk                ),
    .rst                   ( rst                ),
    .tx_freq_word          ( tx_freq_word       ), // from which domain
    .rx_freq_word          ( rx_freq_word       ),
    .zl_freq_word_valid    ( zl_freq_word_valid ), // from which domain
    .freq_change_complete  ( freq_change_complete ),
    .freq_change_level     ( freq_change_level    ),
    .tx_freq_word_use      ( tx_freq_word_use     ),
    .rx_freq_word_use      ( rx_freq_word_use     )
);

sync_block u_sync_block_0
(
  .clk        ( clk                 ),
  .data_in    ( tx_freq_config      ),
  .data_out   ( sync_tx_freq_config ) 
);

sync_block u_sync_block_1
(
  .clk        ( clk                 ),
  .data_in    ( rx_freq_config      ),
  .data_out   ( sync_rx_freq_config ) 
);

sync_block u_sync_block_2
(
  .clk        ( clk              ),
  .data_in    ( rx_freq_switch_to_comm      ),
  .data_out   ( sync_rx_freq_switch_to_comm ) 
);

edge_detector u_edge_0(
    .clk               ( clk                 ),
    .signal_in         ( sync_tx_freq_config ),
    .edge_detect_pulse ( pluse_stage_0       )
);

edge_detector u_edge_1(
    .clk               ( clk                 ),
    .signal_in         ( sync_rx_freq_config ),
    .edge_detect_pulse ( pluse_stage_1       )
);

edge_detector u_edge_2(
    .clk               ( clk                         ),
    .signal_in         ( sync_rx_freq_switch_to_comm ),
    .edge_detect_pulse ( pluse_stage_2               )
);

edge_detector u_edge_4(
    .clk               ( clk              ),
    .signal_in         ( |freq_change_level ),
    .edge_detect_pulse ( pluse_0          )
);

always @(posedge clk ) begin
    if(pluse_stage_0)
    begin
        tx_data_regs[0]  <= tx_data_0[07:00];
        tx_data_regs[1]  <= tx_data_0[15:08];
        tx_data_regs[2]  <= tx_data_0[23:16];
        tx_data_regs[3]  <= tx_data_0[31:24];
        tx_data_regs[4]  <= tx_data_1[07:00];
        tx_data_regs[5]  <= tx_data_1[15:08];
        tx_data_regs[6]  <= tx_data_1[23:16];
        tx_data_regs[7]  <= tx_data_1[31:24];
        tx_data_regs[8]  <= tx_data_2[07:00];
        tx_data_regs[9]  <= tx_data_2[15:08];
        tx_data_regs[10] <= tx_data_2[23:16];
        tx_data_regs[11] <= tx_data_2[31:24];
        tx_data_regs[12] <= tx_data_3[07:00];
        tx_data_regs[13] <= tx_data_3[15:08];
        tx_data_regs[14] <= tx_data_3[23:16];
        tx_data_regs[15] <= tx_data_3[31:24];
        tx_reg004_regs   <= tx_reg004       ;
    end
    else
    begin
        tx_data_regs[0]  <= tx_data_regs[0]  ;
        tx_data_regs[1]  <= tx_data_regs[1]  ;
        tx_data_regs[2]  <= tx_data_regs[2]  ;
        tx_data_regs[3]  <= tx_data_regs[3]  ;
        tx_data_regs[4]  <= tx_data_regs[4]  ;
        tx_data_regs[5]  <= tx_data_regs[5]  ;
        tx_data_regs[6]  <= tx_data_regs[6]  ;
        tx_data_regs[7]  <= tx_data_regs[7]  ;
        tx_data_regs[8]  <= tx_data_regs[8]  ;
        tx_data_regs[9]  <= tx_data_regs[9]  ;
        tx_data_regs[10] <= tx_data_regs[10] ;
        tx_data_regs[11] <= tx_data_regs[11] ;
        tx_data_regs[12] <= tx_data_regs[12] ;
        tx_data_regs[13] <= tx_data_regs[13] ;
        tx_data_regs[14] <= tx_data_regs[14] ;
        tx_data_regs[15] <= tx_data_regs[15] ;
        tx_reg004_regs   <= tx_reg004_regs   ;
    end
end

always @(posedge clk ) begin
    if(pluse_stage_1)
    begin
        rx_data_regs[0]  <= rx_data_0[07:00];
        rx_data_regs[1]  <= rx_data_0[15:08];
        rx_data_regs[2]  <= rx_data_0[23:16];
        rx_data_regs[3]  <= rx_data_0[31:24];
        rx_data_regs[4]  <= rx_data_1[07:00];
        rx_data_regs[5]  <= rx_data_1[15:08];
        rx_data_regs[6]  <= rx_data_1[23:16];
        rx_data_regs[7]  <= rx_data_1[31:24];
        rx_data_regs[8]  <= rx_data_2[07:00];
        rx_data_regs[9]  <= rx_data_2[15:08];
        rx_data_regs[10] <= rx_data_2[23:16];
        rx_data_regs[11] <= rx_data_2[31:24];
        rx_data_regs[12] <= rx_data_3[07:00];
        rx_data_regs[13] <= rx_data_3[15:08];
        rx_data_regs[14] <= rx_data_3[23:16];
        rx_data_regs[15] <= rx_data_3[31:24];
        rx_reg004_regs   <= rx_reg004       ;
    end
    else
    begin
        rx_data_regs[0]  <= rx_data_regs[0]  ;
        rx_data_regs[1]  <= rx_data_regs[1]  ;
        rx_data_regs[2]  <= rx_data_regs[2]  ;
        rx_data_regs[3]  <= rx_data_regs[3]  ;
        rx_data_regs[4]  <= rx_data_regs[4]  ;
        rx_data_regs[5]  <= rx_data_regs[5]  ;
        rx_data_regs[6]  <= rx_data_regs[6]  ;
        rx_data_regs[7]  <= rx_data_regs[7]  ;
        rx_data_regs[8]  <= rx_data_regs[8]  ;
        rx_data_regs[9]  <= rx_data_regs[9]  ;
        rx_data_regs[10] <= rx_data_regs[10] ;
        rx_data_regs[11] <= rx_data_regs[11] ;
        rx_data_regs[12] <= rx_data_regs[12] ;
        rx_data_regs[13] <= rx_data_regs[13] ;
        rx_data_regs[14] <= rx_data_regs[14] ;
        rx_data_regs[15] <= rx_data_regs[15] ;
        rx_reg004_regs   <= rx_reg004_regs   ;
    end
end

always @(posedge clk ) begin
    if(pluse_stage_1)
    begin
        rx_sense_data_regs[0]  <= rx_sense_data_0[07:00];
        rx_sense_data_regs[1]  <= rx_sense_data_0[15:08];
        rx_sense_data_regs[2]  <= rx_sense_data_0[23:16];
        rx_sense_data_regs[3]  <= rx_sense_data_0[31:24];
        rx_sense_data_regs[4]  <= rx_sense_data_1[07:00];
        rx_sense_data_regs[5]  <= rx_sense_data_1[15:08];
        rx_sense_data_regs[6]  <= rx_sense_data_1[23:16];
        rx_sense_data_regs[7]  <= rx_sense_data_1[31:24];
        rx_sense_data_regs[8]  <= rx_sense_data_2[07:00];
        rx_sense_data_regs[9]  <= rx_sense_data_2[15:08];
        rx_sense_data_regs[10] <= rx_sense_data_2[23:16];
        rx_sense_data_regs[11] <= rx_sense_data_2[31:24];
        rx_sense_data_regs[12] <= rx_sense_data_3[07:00];
        rx_sense_data_regs[13] <= rx_sense_data_3[15:08];
        rx_sense_data_regs[14] <= rx_sense_data_3[23:16];
        rx_sense_data_regs[15] <= rx_sense_data_3[31:24];
        rx_sense_reg004_regs   <= rx_sense_reg004       ;
    end
    else
    begin
        rx_sense_data_regs[0]  <= rx_sense_data_regs[0]  ;
        rx_sense_data_regs[1]  <= rx_sense_data_regs[1]  ;
        rx_sense_data_regs[2]  <= rx_sense_data_regs[2]  ;
        rx_sense_data_regs[3]  <= rx_sense_data_regs[3]  ;
        rx_sense_data_regs[4]  <= rx_sense_data_regs[4]  ;
        rx_sense_data_regs[5]  <= rx_sense_data_regs[5]  ;
        rx_sense_data_regs[6]  <= rx_sense_data_regs[6]  ;
        rx_sense_data_regs[7]  <= rx_sense_data_regs[7]  ;
        rx_sense_data_regs[8]  <= rx_sense_data_regs[8]  ;
        rx_sense_data_regs[9]  <= rx_sense_data_regs[9]  ;
        rx_sense_data_regs[10] <= rx_sense_data_regs[10] ;
        rx_sense_data_regs[11] <= rx_sense_data_regs[11] ;
        rx_sense_data_regs[12] <= rx_sense_data_regs[12] ;
        rx_sense_data_regs[13] <= rx_sense_data_regs[13] ;
        rx_sense_data_regs[14] <= rx_sense_data_regs[14] ;
        rx_sense_data_regs[15] <= rx_sense_data_regs[15] ;
        rx_sense_reg004_regs   <= rx_sense_reg004_regs   ;
    end
end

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
        IDLE        : ns = pluse_stage_0 | pluse_stage_1 | pluse_stage_2 ? CHECK_STAGE : IDLE ;              
        CHECK_STAGE : ns = TRANS ;
        TRANS       : ns = WAIT_TRANS;
        WAIT_TRANS  : ns = !spi_finish            ? WAIT_TRANS :
                           idx_cmd != idx_cmd_val ? TRANS      :
                                                    FINISH     ;
        FINISH      : ns = IDLE;
        default     : ns = IDLE;
        endcase
    end
end

always @(posedge clk ) begin
    if(rst)
        freq_change_finish <= 1'b1;
    else
        freq_change_finish <= cs == FINISH      ? 1'b1 :
                              cs == CHECK_STAGE ? 1'b0 :
                                                  freq_change_finish;
end

always @(posedge clk ) begin
    if(rst)
        stage <= 'd0;
    else
        stage <= pluse_stage_0 ? 'd0 :
                 pluse_stage_1 ? 'd1 :
                 pluse_stage_2 ? 'd2 : stage;
end

always @(posedge clk ) begin
    if(rst)
        idx_cmd_val <= 'd0;
    else
        idx_cmd_val <= (cs == CHECK_STAGE & stage == 'd0  ) ? 'd52 :
                       (cs == CHECK_STAGE & stage == 'd1  ) ? 'd100 : 
                       (cs == CHECK_STAGE & stage == 'd2  ) ? 'd2  : idx_cmd_val ;
end

always @(posedge clk ) begin
    if(rst)
        idx_cmd <= 'd0;
    else
        begin
            if(cs == TRANS)
                idx_cmd <= idx_cmd + 1;
            else if(cs == FINISH)
                idx_cmd <= 'd0;
            else
                idx_cmd <= idx_cmd; 
        end
end

always @(posedge clk ) begin
    if(rst)
        freq_cfg_valid <= 1'b0;
    else
        freq_cfg_valid <= cs == TRANS ? 1'b1 : 1'b0;
end

always @(posedge clk ) begin
    if(rst)
        freq_cfg_data <= 24'd0;
    else
        freq_cfg_data <= {24{stage == 'd0}} & tx_freq_config_seq | // 52
                         {24{stage == 'd1}} & rx_freq_config_seq | // 100
                         {24{stage == 'd2}} & stage_2_config_seq ; // 2
end 

assign tx_freq_config_seq = {24{idx_cmd == 'd0 }} & 24'h829A00    |  //1  -- 0
                                                    tx_normal_cmd |  //49 -- 1:49
                            {24{idx_cmd == 'd50}} & 24'h829A01    |  //1  -- 50
                            {24{idx_cmd == 'd51}} & tx_prog_reg004;  //1  -- 51

assign rx_freq_config_seq =                         rx_sense_cmd  |  //49 -- 0-48 update rx profile_1
                            {24{idx_cmd == 'd49}} & 24'h825A21    |  //1  -- 49   switch to rx profile_1
                            {24{idx_cmd == 'd50}} & rx_prog_reg004|  //1  -- 50   ad9361_reg004
                                                    rx_normal_cmd ;  //49 -- 51-99

assign stage_2_config_seq = {24{idx_cmd == 'd0 }} & 24'h825A01       |  //1  -- 0
                            {24{idx_cmd == 'd1 }} & sense_prog_reg004;  //1  -- 1

// -------------------------------------------------------------------
assign tx_prog_reg004    = {16'h8004,tx_reg004_regs       } ;
assign rx_prog_reg004    = {16'h8004,rx_reg004_regs       } ;
assign sense_prog_reg004 = {16'h8004,rx_sense_reg004_regs } ;

assign tx_program_data = {16'h829D,tx_data} ;
assign tx_data         = {8{idx_cmd == 'd2 } } & tx_data_regs[0]   |
                         {8{idx_cmd == 'd5 } } & tx_data_regs[1]   |
                         {8{idx_cmd == 'd8 } } & tx_data_regs[2]   |
                         {8{idx_cmd == 'd11} } & tx_data_regs[3]   |
                         {8{idx_cmd == 'd14} } & tx_data_regs[4]   |
                         {8{idx_cmd == 'd17} } & tx_data_regs[5]   |
                         {8{idx_cmd == 'd20} } & tx_data_regs[6]   |
                         {8{idx_cmd == 'd23} } & tx_data_regs[7]   |
                         {8{idx_cmd == 'd26} } & tx_data_regs[8]   |
                         {8{idx_cmd == 'd29} } & tx_data_regs[9]   |
                         {8{idx_cmd == 'd32} } & tx_data_regs[10]  |
                         {8{idx_cmd == 'd35} } & tx_data_regs[11]  |
                         {8{idx_cmd == 'd38} } & tx_data_regs[12]  |
                         {8{idx_cmd == 'd41} } & tx_data_regs[13]  |
                         {8{idx_cmd == 'd44} } & tx_data_regs[14]  |
                         {8{idx_cmd == 'd47} } & tx_data_regs[15]  ;
// update tx profile_0
assign tx_normal_cmd = {24{idx_cmd == 'd1 }} & 24'h829C00       |
                       {24{idx_cmd == 'd2 }} & tx_program_data  |
                       {24{idx_cmd == 'd3 }} & 24'h829F03       |
                       {24{idx_cmd == 'd4 }} & 24'h829C01       |
                       {24{idx_cmd == 'd5 }} & tx_program_data  |
                       {24{idx_cmd == 'd6 }} & 24'h829F03       |
                       {24{idx_cmd == 'd7 }} & 24'h829C02       |
                       {24{idx_cmd == 'd8 }} & tx_program_data  |
                       {24{idx_cmd == 'd9 }} & 24'h829F03       |
                       {24{idx_cmd == 'd10}} & 24'h829C03       |
                       {24{idx_cmd == 'd11}} & tx_program_data  |
                       {24{idx_cmd == 'd12}} & 24'h829F03       |
                       {24{idx_cmd == 'd13}} & 24'h829C04       |
                       {24{idx_cmd == 'd14}} & tx_program_data  |
                       {24{idx_cmd == 'd15}} & 24'h829F03       |
                       {24{idx_cmd == 'd16}} & 24'h829C05       |
                       {24{idx_cmd == 'd17}} & tx_program_data  |
                       {24{idx_cmd == 'd18}} & 24'h829F03       |
                       {24{idx_cmd == 'd19}} & 24'h829C06       |
                       {24{idx_cmd == 'd20}} & tx_program_data  |
                       {24{idx_cmd == 'd21}} & 24'h829F03       |
                       {24{idx_cmd == 'd22}} & 24'h829C07       |
                       {24{idx_cmd == 'd23}} & tx_program_data  |
                       {24{idx_cmd == 'd24}} & 24'h829F03       |
                       {24{idx_cmd == 'd25}} & 24'h829C08       |
                       {24{idx_cmd == 'd26}} & tx_program_data  |
                       {24{idx_cmd == 'd27}} & 24'h829F03       |
                       {24{idx_cmd == 'd28}} & 24'h829C09       |
                       {24{idx_cmd == 'd29}} & tx_program_data  |
                       {24{idx_cmd == 'd30}} & 24'h829F03       |
                       {24{idx_cmd == 'd31}} & 24'h829C0A       |
                       {24{idx_cmd == 'd32}} & tx_program_data  |
                       {24{idx_cmd == 'd33}} & 24'h829F03       |
                       {24{idx_cmd == 'd34}} & 24'h829C0B       |
                       {24{idx_cmd == 'd35}} & tx_program_data  |
                       {24{idx_cmd == 'd36}} & 24'h829F03       |
                       {24{idx_cmd == 'd37}} & 24'h829C0C       |
                       {24{idx_cmd == 'd38}} & tx_program_data  |
                       {24{idx_cmd == 'd39}} & 24'h829F03       |
                       {24{idx_cmd == 'd40}} & 24'h829C0D       |
                       {24{idx_cmd == 'd41}} & tx_program_data  |
                       {24{idx_cmd == 'd42}} & 24'h829F03       |
                       {24{idx_cmd == 'd43}} & 24'h829C0E       |
                       {24{idx_cmd == 'd44}} & tx_program_data  |
                       {24{idx_cmd == 'd45}} & 24'h829F03       |
                       {24{idx_cmd == 'd46}} & 24'h829C0F       |
                       {24{idx_cmd == 'd47}} & tx_program_data  |
                       {24{idx_cmd == 'd48}} & 24'h829F03       |
                       {24{idx_cmd == 'd49}} & 24'h829F00       ; 

// -------------------------------------------------------------------

assign rx_program_data = {16'h825D,rx_data} ;
assign rx_data         = {8{idx_cmd == 'd51} } & rx_data_regs[0]   |
                         {8{idx_cmd == 'd54} } & rx_data_regs[1]   |
                         {8{idx_cmd == 'd57} } & rx_data_regs[2]   |
                         {8{idx_cmd == 'd60} } & rx_data_regs[3]   |
                         {8{idx_cmd == 'd63} } & rx_data_regs[4]   |
                         {8{idx_cmd == 'd66} } & rx_data_regs[5]   |
                         {8{idx_cmd == 'd69} } & rx_data_regs[6]   |
                         {8{idx_cmd == 'd72} } & rx_data_regs[7]   |
                         {8{idx_cmd == 'd75} } & rx_data_regs[8]   |
                         {8{idx_cmd == 'd78} } & rx_data_regs[9]   |
                         {8{idx_cmd == 'd81} } & rx_data_regs[10]  |
                         {8{idx_cmd == 'd84} } & rx_data_regs[11]  |
                         {8{idx_cmd == 'd87} } & rx_data_regs[12]  |
                         {8{idx_cmd == 'd90} } & rx_data_regs[13]  |
                         {8{idx_cmd == 'd93} } & rx_data_regs[14]  |
                         {8{idx_cmd == 'd96} } & rx_data_regs[15]  ;
// update rx profile_0
assign rx_normal_cmd = {24{idx_cmd == 'd51} } & 24'h825C00       |
                       {24{idx_cmd == 'd52} } & rx_program_data  |
                       {24{idx_cmd == 'd53} } & 24'h825F03       |
                       {24{idx_cmd == 'd54} } & 24'h825C01       |
                       {24{idx_cmd == 'd55} } & rx_program_data  |
                       {24{idx_cmd == 'd56} } & 24'h825F03       |
                       {24{idx_cmd == 'd57} } & 24'h825C02       |
                       {24{idx_cmd == 'd58} } & rx_program_data  |
                       {24{idx_cmd == 'd59} } & 24'h825F03       |
                       {24{idx_cmd == 'd60} } & 24'h825C03       |
                       {24{idx_cmd == 'd61}} & rx_program_data  |
                       {24{idx_cmd == 'd62}} & 24'h825F03       |
                       {24{idx_cmd == 'd63}} & 24'h825C04       |
                       {24{idx_cmd == 'd64}} & rx_program_data  |
                       {24{idx_cmd == 'd65}} & 24'h825F03       |
                       {24{idx_cmd == 'd66}} & 24'h825C05       |
                       {24{idx_cmd == 'd67}} & rx_program_data  |
                       {24{idx_cmd == 'd68}} & 24'h825F03       |
                       {24{idx_cmd == 'd69}} & 24'h825C06       |
                       {24{idx_cmd == 'd70}} & rx_program_data  |
                       {24{idx_cmd == 'd71}} & 24'h825F03       |
                       {24{idx_cmd == 'd72}} & 24'h825C07       |
                       {24{idx_cmd == 'd73}} & rx_program_data  |
                       {24{idx_cmd == 'd74}} & 24'h825F03       |
                       {24{idx_cmd == 'd75}} & 24'h825C08       |
                       {24{idx_cmd == 'd76}} & rx_program_data  |
                       {24{idx_cmd == 'd77}} & 24'h825F03       |
                       {24{idx_cmd == 'd78}} & 24'h825C09       |
                       {24{idx_cmd == 'd79}} & rx_program_data  |
                       {24{idx_cmd == 'd80}} & 24'h825F03       |
                       {24{idx_cmd == 'd81}} & 24'h825C0A       |
                       {24{idx_cmd == 'd82}} & rx_program_data  |
                       {24{idx_cmd == 'd83}} & 24'h825F03       |
                       {24{idx_cmd == 'd84}} & 24'h825C0B       |
                       {24{idx_cmd == 'd85}} & rx_program_data  |
                       {24{idx_cmd == 'd86}} & 24'h825F03       |
                       {24{idx_cmd == 'd87}} & 24'h825C0C       |
                       {24{idx_cmd == 'd88}} & rx_program_data  |
                       {24{idx_cmd == 'd89}} & 24'h825F03       |
                       {24{idx_cmd == 'd90}} & 24'h825C0D       |
                       {24{idx_cmd == 'd91}} & rx_program_data  |
                       {24{idx_cmd == 'd92}} & 24'h825F03       |
                       {24{idx_cmd == 'd93}} & 24'h825C0E       |
                       {24{idx_cmd == 'd94}} & rx_program_data  |
                       {24{idx_cmd == 'd95}} & 24'h825F03       |
                       {24{idx_cmd == 'd96}} & 24'h825C0F       |
                       {24{idx_cmd == 'd97}} & rx_program_data  |
                       {24{idx_cmd == 'd98}} & 24'h825F03       |
                       {24{idx_cmd == 'd99}} & 24'h825F00       ;

// -------------------------------------------------------------------

assign sense_prog_data = {16'h825D,sense_data} ;
assign sense_data      = {8{idx_cmd == 'd1}  } & rx_sense_data_regs[0]   |
                         {8{idx_cmd == 'd4}  } & rx_sense_data_regs[1]   |
                         {8{idx_cmd == 'd7}  } & rx_sense_data_regs[2]   |
                         {8{idx_cmd == 'd10} } & rx_sense_data_regs[3]   |
                         {8{idx_cmd == 'd13} } & rx_sense_data_regs[4]   |
                         {8{idx_cmd == 'd16} } & rx_sense_data_regs[5]   |
                         {8{idx_cmd == 'd19} } & rx_sense_data_regs[6]   |
                         {8{idx_cmd == 'd22} } & rx_sense_data_regs[7]   |
                         {8{idx_cmd == 'd25} } & rx_sense_data_regs[8]   |
                         {8{idx_cmd == 'd28} } & rx_sense_data_regs[9]   |
                         {8{idx_cmd == 'd31} } & rx_sense_data_regs[10]  |
                         {8{idx_cmd == 'd34} } & rx_sense_data_regs[11]  |
                         {8{idx_cmd == 'd37} } & rx_sense_data_regs[12]  |
                         {8{idx_cmd == 'd40} } & rx_sense_data_regs[13]  |
                         {8{idx_cmd == 'd43} } & rx_sense_data_regs[14]  |
                         {8{idx_cmd == 'd46} } & rx_sense_data_regs[15]  ;
// update rx profile_1
assign rx_sense_cmd =  {24{idx_cmd == 'd0} } & 24'h825C10       |
                       {24{idx_cmd == 'd1} } & sense_prog_data  |
                       {24{idx_cmd == 'd2} } & 24'h825F03       |
                       {24{idx_cmd == 'd3} } & 24'h825C11       |
                       {24{idx_cmd == 'd4} } & sense_prog_data  |
                       {24{idx_cmd == 'd5} } & 24'h825F03       |
                       {24{idx_cmd == 'd6} } & 24'h825C12       |
                       {24{idx_cmd == 'd7} } & sense_prog_data  |
                       {24{idx_cmd == 'd8} } & 24'h825F03       |
                       {24{idx_cmd == 'd9} } & 24'h825C13       |
                       {24{idx_cmd == 'd10}} & sense_prog_data  |
                       {24{idx_cmd == 'd11}} & 24'h825F03       |
                       {24{idx_cmd == 'd12}} & 24'h825C14       |
                       {24{idx_cmd == 'd13}} & sense_prog_data  |
                       {24{idx_cmd == 'd14}} & 24'h825F03       |
                       {24{idx_cmd == 'd15}} & 24'h825C15       |
                       {24{idx_cmd == 'd16}} & sense_prog_data  |
                       {24{idx_cmd == 'd17}} & 24'h825F03       |
                       {24{idx_cmd == 'd18}} & 24'h825C16       |
                       {24{idx_cmd == 'd19}} & sense_prog_data  |
                       {24{idx_cmd == 'd20}} & 24'h825F03       |
                       {24{idx_cmd == 'd21}} & 24'h825C17       |
                       {24{idx_cmd == 'd22}} & sense_prog_data  |
                       {24{idx_cmd == 'd23}} & 24'h825F03       |
                       {24{idx_cmd == 'd24}} & 24'h825C18       |
                       {24{idx_cmd == 'd25}} & sense_prog_data  |
                       {24{idx_cmd == 'd26}} & 24'h825F03       |
                       {24{idx_cmd == 'd27}} & 24'h825C19       |
                       {24{idx_cmd == 'd28}} & sense_prog_data  |
                       {24{idx_cmd == 'd29}} & 24'h825F03       |
                       {24{idx_cmd == 'd30}} & 24'h825C1A       |
                       {24{idx_cmd == 'd31}} & sense_prog_data  |
                       {24{idx_cmd == 'd32}} & 24'h825F03       |
                       {24{idx_cmd == 'd33}} & 24'h825C1B       |
                       {24{idx_cmd == 'd34}} & sense_prog_data  |
                       {24{idx_cmd == 'd35}} & 24'h825F03       |
                       {24{idx_cmd == 'd36}} & 24'h825C1C       |
                       {24{idx_cmd == 'd37}} & sense_prog_data  |
                       {24{idx_cmd == 'd38}} & 24'h825F03       |
                       {24{idx_cmd == 'd39}} & 24'h825C1D       |
                       {24{idx_cmd == 'd40}} & sense_prog_data  |
                       {24{idx_cmd == 'd41}} & 24'h825F03       |
                       {24{idx_cmd == 'd42}} & 24'h825C1E       |
                       {24{idx_cmd == 'd43}} & sense_prog_data  |
                       {24{idx_cmd == 'd44}} & 24'h825F03       |
                       {24{idx_cmd == 'd45}} & 24'h825C1F       |
                       {24{idx_cmd == 'd46}} & sense_prog_data  |
                       {24{idx_cmd == 'd47}} & 24'h825F03       |
                       {24{idx_cmd == 'd48}} & 24'h825F00       ;


//===========================================
// FPGA DEBUG
//===========================================
(* MARK_DEBUG="true" *)reg [02:00]  d_cs                 ;
(* MARK_DEBUG="true" *)reg [01:00]  d_stage              ;
(* MARK_DEBUG="true" *)reg          d_freq_cfg_valid     ;
(* MARK_DEBUG="true" *)reg [23:00]  d_freq_cfg_data      ;

always @(posedge clk ) begin
    d_cs              <= cs             ; 
    d_stage           <= stage          ; 
    d_freq_cfg_valid  <= freq_cfg_valid ; 
    d_freq_cfg_data   <= freq_cfg_data  ; 
end

endmodule