`timescale 1ns/1ps

module reg_inf
(
  i_clk,
  i_rst,
    
  i_raddr,
  i_re,
  o_rdata,
    
  i_waddr,
  i_wdata,
  i_we,
  
  //reg info
  userreg_0x0010,
  userreg_0x0011,
  userreg_0x0012,
  userreg_0x0013,
  userreg_0x0014,      
  userreg_0x0020,
  userreg_0x0024,
  userreg_0x0025,
  userreg_0x0026,
  
  monitor_0x0080,
  monitor_0x0082,
  monitor_0x0083,
  monitor_0x0090,
  monitor_0x0091
);

  input         i_clk;
  input         i_rst;
  
  input [15:0]  i_raddr;
  input         i_re;
  output[31:0]  o_rdata;
    
  input [15:0]  i_waddr;
  input [31:0]  i_wdata;
  input         i_we;
  
  output[15:0]  userreg_0x0010;
  output[15:0]  userreg_0x0011;
  output[15:0]  userreg_0x0012;
  output[15:0]  userreg_0x0013;
  output[15:0]  userreg_0x0014;
  output[15:0]  userreg_0x0020;
  output[15:0]  userreg_0x0024;
  output[31:0]  userreg_0x0025;
  output[31:0]  userreg_0x0026;

  input [31:0]  monitor_0x0080;
  input [15:0]  monitor_0x0082;
  input [31:0]  monitor_0x0083;
  input [15:0]  monitor_0x0090;
  input [15:0]  monitor_0x0091;

  
  //write op.
  reg   [15:0]  userreg_0x0010 = 16'd0;
  reg   [15:0]  userreg_0x0011 = 16'd0;
  reg   [15:0]  userreg_0x0012 = 16'd0;
  reg   [15:0]  userreg_0x0013 = 16'd0;
  reg   [15:0]  userreg_0x0014 = 16'd0;
  reg   [15:0]  userreg_0x0020 = 16'd0;
  reg   [15:0]  userreg_0x0024 = 16'd0;
  reg   [31:0]  userreg_0x0025 = 32'd0;
  reg   [31:0]  userreg_0x0026 = 32'd0;
  
  always @(posedge i_clk or posedge i_rst)
    if(i_rst == 1'b1)
      begin        
        userreg_0x0010 <= 16'd0;
        userreg_0x0011 <= 16'd0;
        userreg_0x0012 <= 16'd0;
        userreg_0x0013 <= 16'd0;
        userreg_0x0014 <= 16'd0;
        userreg_0x0020 <= 16'd0;
        userreg_0x0024 <= 16'd0;
        userreg_0x0025 <= 32'd0;
        userreg_0x0026 <= 32'd0;
      end        
    else
      if(i_we == 1'b1)
        case(i_waddr)
            16'h0010    :   userreg_0x0010 <= i_wdata[15:0];
            16'h0011    :   userreg_0x0011 <= i_wdata[15:0];
            16'h0012    :   userreg_0x0012 <= i_wdata[15:0];
            16'h0013    :   userreg_0x0013 <= i_wdata[15:0];
            16'h0014    :   userreg_0x0014 <= i_wdata[15:0];
            16'h0020    :   userreg_0x0020 <= i_wdata[15:0];
            16'h0024    :   userreg_0x0024 <= i_wdata[15:0];
            16'h0025    :   userreg_0x0025 <= i_wdata[31:0];
            16'h0026    :   userreg_0x0026 <= i_wdata[31:0];
            
            default     :   
                begin
                    userreg_0x0010 <= userreg_0x0010 ;
                    userreg_0x0011 <= userreg_0x0011 ;
                    userreg_0x0012 <= userreg_0x0012 ;
                    userreg_0x0013 <= userreg_0x0013 ;
                    userreg_0x0014 <= userreg_0x0014 ;
                    userreg_0x0020 <= userreg_0x0020 ;
                    userreg_0x0024 <= userreg_0x0024 ;
                    userreg_0x0025 <= userreg_0x0025 ; 
                    userreg_0x0026 <= userreg_0x0026 ;      
                end        
        endcase  
      else
        begin
          userreg_0x0010 <= userreg_0x0010 ;
          userreg_0x0011 <= userreg_0x0011 ;
          userreg_0x0012 <= userreg_0x0012 ;
          userreg_0x0013 <= userreg_0x0013 ;
          userreg_0x0014 <= userreg_0x0014 ;
          userreg_0x0020 <= userreg_0x0020 ;
          userreg_0x0024 <= userreg_0x0024 ;
          userreg_0x0025 <= userreg_0x0025 ;
          userreg_0x0026 <= userreg_0x0026 ;                       
        end            
  
  //register read
  reg   [31:0]    s_rdata;
  
  always @(posedge i_clk or posedge i_rst)
    if(i_rst == 1'b1)
      s_rdata <= 32'd0;
    else
      if(i_re == 1'b1)
        case(i_raddr)
            16'h0010    :   s_rdata <= {16'h0000,userreg_0x0010};
            16'h0011    :   s_rdata <= {16'h0000,userreg_0x0011};
            16'h0012    :   s_rdata <= {16'h0000,userreg_0x0012};
            16'h0013    :   s_rdata <= {16'h0000,userreg_0x0013};
            16'h0014    :   s_rdata <= {16'h0000,userreg_0x0014};               
            16'h0020    :   s_rdata <= {16'h0000,userreg_0x0020};
            16'h0024    :   s_rdata <= {16'h0000,userreg_0x0024};
            16'h0025    :   s_rdata <= userreg_0x0025;
            16'h0026    :   s_rdata <= userreg_0x0026;
                                                         
            16'h0080    :   s_rdata <= monitor_0x0080;
            16'h0082    :   s_rdata <= {16'h0000,monitor_0x0082};
            16'h0083    :   s_rdata <= monitor_0x0083;
            16'h0090    :   s_rdata <= {16'h0000,monitor_0x0090};
            16'h0091    :   s_rdata <= {16'h0000,monitor_0x0091};
                   
            default     :   s_rdata <= 32'h5a5a5a5a;
        endcase
      else
        s_rdata <= s_rdata;        
    
    assign  o_rdata                     = s_rdata;
  

endmodule
