module dds_gen (
    input     clk  ,
    input     rst  ,
    input     enable ,
    output  reg  [11:00]   o_tx_i_data     ,
    output  reg  [11:00]   o_tx_q_data     ,
    output  reg            o_data_valid     
);
    
// ===================================
// dds gen chirp
// ===================================
reg              s_axis_phase_tvalid     ;
reg   [31:00]    s_axis_phase_tdata      ;
wire             m_axis_data_tvalid      ;
wire  [31:00]    m_axis_data_tdata       ;
wire             m_axis_phase_tvalid     ;
wire  [15:00]    m_axis_phase_tdata      ;

reg   [03:00]    enable_dly    ;
reg              phase_valid   ;

always @(posedge clk ) begin
    enable_dly <= {enable_dly[2:0], enable};
end

always @(posedge clk ) begin
    if(rst)
        phase_valid <= 1'b0;
    else if((~enable_dly[3]) & (enable_dly[2]))
        phase_valid <= 1'b1;
    else if((enable_dly[3]) & (~enable_dly[2]))
        phase_valid <= 1'b0;
    else
        phase_valid <= phase_valid;
end

dds_compiler_0 u_dds_compiler_0 (
  .aclk(clk),                                // input wire aclk
  .aresetn(~rst),              // input wire aresetn
  .s_axis_phase_tvalid(s_axis_phase_tvalid),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata(s_axis_phase_tdata),    // input wire [31 : 0] s_axis_phase_tdata
  .m_axis_data_tvalid(m_axis_data_tvalid),    // output wire m_axis_data_tvalid
  .m_axis_data_tdata(m_axis_data_tdata),      // output wire [31 : 0] m_axis_data_tdata
  .m_axis_phase_tvalid(m_axis_phase_tvalid),  // output wire m_axis_phase_tvalid
  .m_axis_phase_tdata(m_axis_phase_tdata)    // output wire [15 : 0] m_axis_phase_tdata
);

always @(posedge clk ) begin
    if (rst) begin
        s_axis_phase_tdata  <= 32'd0;
        s_axis_phase_tvalid <= 1'b0;       
    end
    else if (phase_valid) begin
        s_axis_phase_tdata  <= 32'h5F9;
        s_axis_phase_tvalid <= 1'b1;
    end
    else begin
        s_axis_phase_tdata  <= s_axis_phase_tdata;
        s_axis_phase_tvalid <= s_axis_phase_tvalid;
    end
end

always @(posedge clk ) begin
    if(rst)
        o_data_valid <= 1'b0;
    else
        o_data_valid <= m_axis_data_tvalid;
end

always @(posedge clk ) begin
    o_tx_i_data <= m_axis_data_tdata[11:00]; 
    o_tx_q_data <= m_axis_data_tdata[27:16];
end

//===================================
// fpga debug
//===================================
(* MARK_DEBUG="true" *)reg  [11:00]    dds_tx_i_data_d    ;
(* MARK_DEBUG="true" *)reg  [11:00]    dds_tx_q_data_d    ;
(* MARK_DEBUG="true" *)reg            dds_data_valid_d    ;

always @(posedge clk ) begin
 dds_tx_i_data_d <= o_tx_i_data  ;
 dds_tx_q_data_d <= o_tx_q_data  ;
dds_data_valid_d <= o_data_valid ;
end

endmodule