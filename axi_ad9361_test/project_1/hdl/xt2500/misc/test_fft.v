module test_fft (
    input                               clk , // 25m
    input                               rst ,
    input   wire  [11:00]            i_data ,
    input   wire  [11:00]            q_data ,
    // uio inform arm read info
    input   wire                  fft_start ,
    output  reg                   fft_valid ,
    output  reg   [15:00]         fft_tdata   
);

localparam [1:0]    INIT       = 'd0;
localparam [1:0]    IDLE       = 'd1;
localparam [1:0]    TONE       = 'd2;
localparam [1:0]    TAIL       = 'd3;

reg [1:0]         cs = IDLE ;
reg [1:0]         ns = IDLE ;

reg [2:0]         fft_start_dly = 3'b000;
wire              fft_start_pulse ;

// fft_512
reg [08:00]    tone_cnt      ;
reg [31:00]    s_data_in     ;
reg            s_data_tvalid ;
reg            s_data_tlast  ;
wire           s_data_tready          ;
wire           s_axis_config_tready   ;
wire  [15:00]  fft_out_im    ;
wire  [15:00]  fft_out_re    ;
wire           m_data_tvalid ;
wire           m_data_tready ;
wire           m_data_tlast  ;

// asb_est
wire [15:00]  data_amp        ;
wire          data_amp_valid  ;
wire          data_amp_last   ;
wire [15:00]  max_value       ;
wire [08:00]  max_idx         ;

assign m_data_tready = 1'b1;

always @(posedge clk ) begin
    fft_start_dly <= {fft_start_dly[1:0], fft_start};
end

edge_detector #(
    .WIDTH(1)
) u_edge_1 (
    .clk               ( clk ),
    .signal_in         ( fft_start_dly[2]),
    .edge_detect_pulse ( fft_start_pulse )
);

always @(posedge clk) begin
    if(rst)
        cs <= INIT;
    else
        cs <= ns;
end

always @(*) begin
    if(rst) begin
        ns = INIT;
    end
    else begin
        ns = cs;
        case (cs)
        INIT:
            begin
            if(s_axis_config_tready)
                ns = IDLE;
            end
        IDLE:
            begin
            if(fft_start_pulse)
                ns = TONE;
            end
        TONE:
            begin
            if(tone_cnt == 9'd511)
                ns = TAIL;
            end
        TAIL:    
            begin
            if(fft_valid)
                ns = IDLE;
            end
        default: ns = IDLE;
        endcase
    end
end

always @(posedge clk ) begin
    if(cs == IDLE)
        tone_cnt <= 0;
    else if(cs == TONE)
        tone_cnt <= tone_cnt + 1;
    else
        tone_cnt <= tone_cnt;
end

always @(posedge clk ) begin
    if(rst) begin
        s_data_tvalid  <= 'b0;
        s_data_in      <= 'd0;
    end
    else if(cs == TONE) begin
        s_data_tvalid  <= 1'b1;
        s_data_in      <= {{{4{q_data[11]}} , q_data[11:0]}, {{4{i_data[11]}} , i_data[11:0]}};
    end
    else begin
        s_data_tvalid  <= 'b0;
        s_data_in      <= 'd0;          
    end

end

always @(posedge clk ) begin
    if(rst)
        s_data_tlast <= 'b0;
    else if(tone_cnt == 9'd511)
        s_data_tlast <= 'b1;
    else
        s_data_tlast <= 'b0;
end

fft_512point u_fft_512point (
    .clk                   ( clk                  ),
    .aresetn               ( ~rst                 ),
    .s_axis_config_tready  ( s_axis_config_tready ),
    .s_data_in             ( s_data_in            ),
    .s_data_tvalid         ( s_data_tvalid        ),
    .s_data_tready         ( s_data_tready        ),
    .s_data_tlast          ( s_data_tlast         ),
    .fft_out_im            ( fft_out_im           ),
    .fft_out_re            ( fft_out_re           ),
    .m_data_tuser          (          ),
    .m_data_tvalid         ( m_data_tvalid        ),
    .m_data_tready         ( m_data_tready        ),
    .m_data_tlast          ( m_data_tlast         )
);

abs_est #(
    .DATA_WIDTH(16),
    .DATA_LENGTH(512)
) u_abs_est (
    .clk             ( clk           ) ,                  
    .rst             ( rst           ) ,                  
    .data_in_valid   ( m_data_tvalid ) ,        
    .data_in_last    ( m_data_tlast  ) ,        
    .data_i          ( fft_out_re    ) ,              
    .data_q          ( fft_out_im    ) ,             
    .data_amp        ( data_amp      ) ,
    .data_amp_valid  ( data_amp_valid) ,             
    .data_amp_last   ( data_amp_last ) ,
    .max_idx         ( max_idx       ) ,
    .max_value       ( max_value     ) 
);

always @(posedge clk ) begin
    if(data_amp_last & data_amp_valid)
        fft_tdata <= max_value;
    else
        fft_tdata <= fft_tdata;
end

always @(posedge clk ) begin
    if(rst)
        fft_valid <= 1'b0;
    else if(cs == TONE)
        fft_valid <= 1'b0;
    else if(data_amp_last & data_amp_valid)
        fft_valid <= 1'b1;
    else
        fft_valid <= fft_valid;
end

//===================================
// fpga debug
//===================================
(* MARK_DEBUG="true" *)reg  [01:00]            cs_d  ;
(* MARK_DEBUG="true" *)reg  [08:00]      tone_cnt_d  ;
(* MARK_DEBUG="true" *)reg  [15:00]    fft_out_re_d  ;
(* MARK_DEBUG="true" *)reg  [15:00]    fft_out_im_d  ;
(* MARK_DEBUG="true" *)reg          s_data_tvalid_d  ;
(* MARK_DEBUG="true" *)reg           s_data_tlast_d  ;
(* MARK_DEBUG="true" *)reg          s_data_tready_d  ;

(* MARK_DEBUG="true" *)reg           m_data_tvalid_d ;
(* MARK_DEBUG="true" *)reg           m_data_tready_d ;
(* MARK_DEBUG="true" *)reg            m_data_tlast_d ;

(* MARK_DEBUG="true" *)reg           fft_start_pulse_d  ;
(* MARK_DEBUG="true" *)reg                 fft_valid_d  ;
(* MARK_DEBUG="true" *)reg  [15:00]        fft_tdata_d  ;

(* MARK_DEBUG="true" *)reg [15:00]        data_amp_d  ;
(* MARK_DEBUG="true" *)reg          data_amp_valid_d  ;
(* MARK_DEBUG="true" *)reg           data_amp_last_d  ;

always @(posedge clk ) begin
           cs_d <=            cs ;
     tone_cnt_d <=      tone_cnt ;
   fft_out_re_d <=    fft_out_re ;
   fft_out_im_d <=    fft_out_im ;
s_data_tvalid_d <= s_data_tvalid ;
 s_data_tlast_d <=  s_data_tlast ;
s_data_tready_d <= s_data_tready ;
m_data_tvalid_d <= m_data_tvalid ;
m_data_tready_d <= m_data_tready ;
 m_data_tlast_d <=  m_data_tlast ;
end

always @(posedge clk ) begin
fft_start_pulse_d <= fft_start_pulse ;
      fft_valid_d <=       fft_valid ;
      fft_tdata_d <=       fft_tdata ;
       data_amp_d <=       data_amp  ;
 data_amp_valid_d <= data_amp_valid  ;
  data_amp_last_d <=  data_amp_last  ;
end

endmodule