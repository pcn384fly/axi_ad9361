`timescale 1ns / 1ps

module fft_512point (
    input       clk      ,
    input       aresetn  ,

    output      s_axis_config_tready    , // indicate busy

    input   wire [31:00]  s_data_in     ,
    input   wire          s_data_tvalid ,
    output  wire          s_data_tready ,
    input   wire          s_data_tlast  ,

    output  wire  [15:00] fft_out_im    ,
    output  wire  [15:00] fft_out_re    ,
    output  wire  [23:00] m_data_tuser  ,
    output  wire          m_data_tvalid ,
    input   wire          m_data_tready ,
    output  wire          m_data_tlast  
);

wire [15:00]  s_axis_config_tdata  ;
wire          s_axis_config_tvalid ;
wire [31:00]  m_axis_data_tdata    ;
wire [23:00]  m_axis_data_tuser    ;
wire          m_axis_data_tvalid   ;
wire          m_axis_data_tlast    ;

wire event_frame_started           ;
wire event_tlast_unexpected        ;
wire event_tlast_missing           ;
wire event_fft_overflow            ;
wire event_status_channel_halt     ;
wire event_data_in_channel_halt    ;
wire event_data_out_channel_halt   ;


parameter FWD=1'b1;
parameter SCALE=10'b01_10_10_10_11; // xilinx suggest N = 512 config
parameter PAD=5'b0_0000;

assign s_axis_config_tdata={PAD,SCALE,FWD};
assign s_axis_config_tvalid = 1'b1;

wire [7:0]   m_axis_status_tdata ;
wire        m_axis_status_tvalid ;
wire        m_axis_status_tready ;
assign m_axis_status_tready = 1'b1;

xfft_0 u_xfft_0 (
  .aclk(clk),                                                 // input wire aclk
  .aresetn(aresetn),                                          // input wire aresetn
  .s_axis_config_tdata(s_axis_config_tdata),                  // input wire [15 : 0] s_axis_config_tdata
  .s_axis_config_tvalid(s_axis_config_tvalid),                // input wire s_axis_config_tvalid
  .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready

  .s_axis_data_tdata(s_data_in),                              // input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid(s_data_tvalid),                         // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_data_tready),                         // output wire s_axis_data_tready
  .s_axis_data_tlast(s_data_tlast),                           // input wire s_axis_data_tlast

  .m_axis_data_tdata(m_axis_data_tdata),                      // output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser(m_axis_data_tuser),                      // output wire [23 : 0] m_axis_data_tuser
  .m_axis_data_tvalid(m_axis_data_tvalid),                    // output wire m_axis_data_tvalid
  .m_axis_data_tready(m_data_tready),                         // input wire m_axis_data_tready
  .m_axis_data_tlast(m_axis_data_tlast),                      // output wire m_axis_data_tlast
 
  .m_axis_status_tdata(m_axis_status_tdata),                  // output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid(m_axis_status_tvalid),                // output wire m_axis_status_tvalid
  .m_axis_status_tready(m_axis_status_tready),                // input wire m_axis_status_tready
 
  .event_frame_started(event_frame_started),                  // output wire event_frame_started
  .event_tlast_unexpected(event_tlast_unexpected),            // output wire event_tlast_unexpected
  .event_tlast_missing(event_tlast_missing),                  // output wire event_tlast_missing
  .event_fft_overflow(event_fft_overflow),                    // output wire event_fft_overflow
  .event_status_channel_halt(event_status_channel_halt),      // output wire event_status_channel_halt
  .event_data_in_channel_halt(event_data_in_channel_halt),    // output wire event_data_in_channel_halt
  .event_data_out_channel_halt(event_data_out_channel_halt)   // output wire event_data_out_channel_halt
);


assign fft_out_im    = m_axis_data_tdata[31:16];
assign fft_out_re    = m_axis_data_tdata[15:00];
assign m_data_tuser  = m_axis_data_tuser  ;
assign m_data_tvalid = m_axis_data_tvalid ;
assign m_data_tlast  = m_axis_data_tlast  ;

    
endmodule

