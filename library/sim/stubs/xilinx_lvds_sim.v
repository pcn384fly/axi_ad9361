// Behavioral stand-ins for the 7-series IO and DSP primitives used by
// axi_ad9361 in LVDS mode. They are not timing-accurate silicon models.
// ODDR/IDDR keep the relationship the RX framer expects after the eye is
// centered: on each recovered beat, Q1 is the rising-edge half (D1) and
// Q2 is the falling-edge half (D2).
//
// Do not compile Xilinx unisims together with this file.

`timescale 1ns/1ps

module IBUFGDS (
  output O,
  input  I,
  input  IB
);
  assign O = I;
endmodule

module IBUFG (
  output O,
  input  I
);
  assign O = I;
endmodule

module BUFG (
  output O,
  input  I
);
  assign O = I;
endmodule

module IBUF (
  output O,
  input  I
);
  assign O = I;
endmodule

module IBUFDS (
  output O,
  input  I,
  input  IB
);
  assign O = I;
endmodule

module OBUF (
  output O,
  input  I
);
  assign O = I;
endmodule

module OBUFDS (
  output O,
  output OB,
  input  I
);
  assign O  = I;
  assign OB = ~I;
endmodule

module IDELAYCTRL #(
  parameter SIM_DEVICE = "7SERIES"
) (
  input  RST,
  input  REFCLK,
  output RDY
);
  assign RDY = ~RST;
endmodule

module IDELAYE2 #(
  parameter CINVCTRL_SEL = "FALSE",
  parameter DELAY_SRC = "IDATAIN",
  parameter HIGH_PERFORMANCE_MODE = "FALSE",
  parameter IDELAY_TYPE = "VAR_LOAD",
  parameter IDELAY_VALUE = 0,
  parameter PIPE_SEL = "FALSE",
  parameter REFCLK_FREQUENCY = 200,
  parameter SIGNAL_PATTERN = "DATA"
) (
  input        CE,
  input        INC,
  input        DATAIN,
  input        LDPIPEEN,
  input        CINVCTRL,
  input        REGRST,
  input        C,
  input        IDATAIN,
  output       DATAOUT,
  input        LD,
  input  [4:0] CNTVALUEIN,
  output [4:0] CNTVALUEOUT
);
  assign DATAOUT = (DELAY_SRC == "DATAIN") ? DATAIN : IDATAIN;
  assign CNTVALUEOUT = CNTVALUEIN;
endmodule

// SAME_EDGE: D1 is driven out during the high half, D2 during the low half.
// Both were sampled on the rising edge. Output updates 1ns after the edge so
// the partner IDDR samples the half that is already stable.
module ODDR #(
  parameter DDR_CLK_EDGE = "SAME_EDGE",
  parameter INIT = 1'b0,
  parameter SRTYPE = "SYNC"
) (
  input  CE,
  input  R,
  input  S,
  input  C,
  input  D1,
  input  D2,
  output reg Q = INIT
);
  reg q2 = INIT;

  always @(posedge C) begin
    if (CE) begin
      q2 <= D2;
      Q  <= #1 D1;
    end
  end

  always @(negedge C) begin
    if (CE)
      Q <= #1 q2;
  end
endmodule

// At the rising edge that ends a DDR period, Q1 is the high-half bit and
// Q2 is the low-half bit of that period.
module IDDR #(
  parameter DDR_CLK_EDGE = "SAME_EDGE",
  parameter INIT_Q1 = 1'b0,
  parameter INIT_Q2 = 1'b0,
  parameter SRTYPE = "SYNC"
) (
  input      CE,
  input      R,
  input      S,
  input      C,
  input      D,
  output reg Q1 = INIT_Q1,
  output reg Q2 = INIT_Q2
);
  reg rise_s = INIT_Q1;

  always @(negedge C) begin
    if (CE)
      rise_s <= D;
  end

  always @(posedge C) begin
    if (CE) begin
      Q1 <= rise_s;
      Q2 <= D;
    end
  end
endmodule

module MULT_MACRO #(
  parameter LATENCY = 3,
  parameter WIDTH_A = 18,
  parameter WIDTH_B = 18
) (
  input                              CE,
  input                              RST,
  input                              CLK,
  input      [WIDTH_A-1:0]           A,
  input      [WIDTH_B-1:0]           B,
  output reg [WIDTH_A+WIDTH_B-1:0]   P = 'd0
);
  always @(posedge CLK) begin
    if (RST)
      P <= 'd0;
    else if (CE)
      P <= 'd0;
  end
endmodule

// Present so ad_dcfilter can elaborate. The simulation disables the filter,
// and the data output of that module does not come from this slice.
module DSP48E1 #(
  parameter ACASCREG = 1,
  parameter ADREG = 1,
  parameter ALUMODEREG = 0,
  parameter AREG = 1,
  parameter AUTORESET_PATDET = "NO_RESET",
  parameter A_INPUT = "DIRECT",
  parameter BCASCREG = 1,
  parameter BREG = 1,
  parameter B_INPUT = "DIRECT",
  parameter CARRYINREG = 0,
  parameter CARRYINSELREG = 0,
  parameter CREG = 1,
  parameter DREG = 0,
  parameter INMODEREG = 0,
  parameter MASK = 48'h3fffffffffff,
  parameter MREG = 1,
  parameter OPMODEREG = 0,
  parameter PATTERN = 48'h0,
  parameter PREG = 1,
  parameter SEL_MASK = "MASK",
  parameter SEL_PATTERN = "PATTERN",
  parameter USE_DPORT = "TRUE",
  parameter USE_MULT = "MULTIPLY",
  parameter USE_PATTERN_DETECT = "NO_PATDET",
  parameter USE_SIMD = "ONE48"
) (
  input         CLK,
  input  [29:0] A,
  input  [17:0] B,
  input  [47:0] C,
  input  [24:0] D,
  input         MULTSIGNIN,
  input         CARRYIN,
  input         CARRYCASCIN,
  input  [29:0] ACIN,
  input  [17:0] BCIN,
  input  [47:0] PCIN,
  output [47:0] P,
  output        MULTSIGNOUT,
  output [3:0]  CARRYOUT,
  output        CARRYCASCOUT,
  output [29:0] ACOUT,
  output [17:0] BCOUT,
  output [47:0] PCOUT,
  input  [3:0]  ALUMODE,
  input  [2:0]  CARRYINSEL,
  input  [4:0]  INMODE,
  input  [6:0]  OPMODE,
  output        PATTERNBDETECT,
  output        PATTERNDETECT,
  output        OVERFLOW,
  output        UNDERFLOW,
  input         CEA1,
  input         CEA2,
  input         CEAD,
  input         CEALUMODE,
  input         CEB1,
  input         CEB2,
  input         CEC,
  input         CECARRYIN,
  input         CECTRL,
  input         CED,
  input         CEINMODE,
  input         CEM,
  input         CEP,
  input         RSTA,
  input         RSTALLCARRYIN,
  input         RSTALUMODE,
  input         RSTB,
  input         RSTC,
  input         RSTCTRL,
  input         RSTD,
  input         RSTINMODE,
  input         RSTM,
  input         RSTP
);
  assign P = 48'd0;
  assign MULTSIGNOUT = 1'b0;
  assign CARRYOUT = 4'd0;
  assign CARRYCASCOUT = 1'b0;
  assign ACOUT = 30'd0;
  assign BCOUT = 18'd0;
  assign PCOUT = 48'd0;
  assign PATTERNBDETECT = 1'b0;
  assign PATTERNDETECT = 1'b0;
  assign OVERFLOW = 1'b0;
  assign UNDERFLOW = 1'b0;
endmodule
