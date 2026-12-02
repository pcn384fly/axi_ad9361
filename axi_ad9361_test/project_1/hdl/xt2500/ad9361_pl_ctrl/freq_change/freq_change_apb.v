module freq_change_apb (
    input   wire          pclk             ,
    input   wire          prst             ,
    input   wire          penable          ,
    input   wire [31:0]   paddr            ,
    input   wire          pwrite           ,
    input   wire [31:0]   pwdata           ,
    input   wire          psel             ,
    output  wire [31:0]   prdata           ,
    // app
    output  wire [07:0]   tx_reg004            ,
    output  wire [31:0]   tx_data_0            ,
    output  wire [31:0]   tx_data_1            ,
    output  wire [31:0]   tx_data_2            ,
    output  wire [31:0]   tx_data_3            ,
    output  wire [07:0]   rx_reg004            ,
    output  wire [31:0]   rx_data_0            ,
    output  wire [31:0]   rx_data_1            ,
    output  wire [31:0]   rx_data_2            ,
    output  wire [31:0]   rx_data_3            ,
    output  wire [07:0]   rx_sense_reg004      ,
    output  wire [31:0]   rx_sense_data_0      ,
    output  wire [31:0]   rx_sense_data_1      ,
    output  wire [31:0]   rx_sense_data_2      ,
    output  wire [31:0]   rx_sense_data_3      
);
// 0x43c20f00-0x43c20fff
//==========================================
//   wires & regs
//==========================================
wire      [07:0]        addr             ;
reg       [31:0]        rdata            ;

reg       [31:0]        reg_tx_data_0        ;
reg       [31:0]        reg_tx_data_1        ;
reg       [31:0]        reg_tx_data_2        ;
reg       [31:0]        reg_tx_data_3        ;
reg       [31:0]        reg_rx_data_0        ;
reg       [31:0]        reg_rx_data_1        ;
reg       [31:0]        reg_rx_data_2        ;
reg       [31:0]        reg_rx_data_3        ;
reg       [31:0]        reg_rx_sense_data_0  ;
reg       [31:0]        reg_rx_sense_data_1  ;
reg       [31:0]        reg_rx_sense_data_2  ;
reg       [31:0]        reg_rx_sense_data_3  ;
reg       [07:0]        reg_tx_reg004       ;
reg       [07:0]        reg_rx_reg004       ;
reg       [07:0]        reg_rx_sense_reg004 ;


assign prdata  = {32{psel}} & rdata;
assign addr    = paddr[07:00];

always @(posedge pclk)
begin
    if (prst)
        begin
            reg_tx_data_0        <= 'd0;
            reg_tx_data_1        <= 'd0;
            reg_tx_data_2        <= 'd0;
            reg_tx_data_3        <= 'd0;
            reg_rx_data_0        <= 'd0;
            reg_rx_data_1        <= 'd0;
            reg_rx_data_2        <= 'd0;
            reg_rx_data_3        <= 'd0;
            reg_rx_sense_data_0  <= 'd0;
            reg_rx_sense_data_1  <= 'd0;
            reg_rx_sense_data_2  <= 'd0;
            reg_rx_sense_data_3  <= 'd0;
            reg_tx_reg004        <= 'd0;
            reg_rx_reg004        <= 'd0;
            reg_rx_sense_reg004  <= 'd0;
        end
    else if (pwrite & penable & psel)
        begin
           case(addr)
           'h00 : reg_tx_data_0        <= pwdata[31:0];
           'h04 : reg_tx_data_1        <= pwdata[31:0];
           'h08 : reg_tx_data_2        <= pwdata[31:0];
           'h0c : reg_tx_data_3        <= pwdata[31:0];
           'h10 : reg_rx_data_0        <= pwdata[31:0];
           'h14 : reg_rx_data_1        <= pwdata[31:0];
           'h18 : reg_rx_data_2        <= pwdata[31:0];
           'h1c : reg_rx_data_3        <= pwdata[31:0];
           'h20 : reg_rx_sense_data_0  <= pwdata[31:0];
           'h24 : reg_rx_sense_data_1  <= pwdata[31:0];
           'h28 : reg_rx_sense_data_2  <= pwdata[31:0];
           'h2c : reg_rx_sense_data_3  <= pwdata[31:0];
           'h30 : reg_tx_reg004        <= pwdata[07:0];
           'h34 : reg_rx_reg004        <= pwdata[07:0];
           'h38 : reg_rx_sense_reg004  <= pwdata[07:0];
           endcase
        end
    else
        begin
            reg_tx_data_0        <= reg_tx_data_0        ;
            reg_tx_data_1        <= reg_tx_data_1        ;
            reg_tx_data_2        <= reg_tx_data_2        ;
            reg_tx_data_3        <= reg_tx_data_3        ;
            reg_rx_data_0        <= reg_rx_data_0        ;
            reg_rx_data_1        <= reg_rx_data_1        ;
            reg_rx_data_2        <= reg_rx_data_2        ;
            reg_rx_data_3        <= reg_rx_data_3        ;
            reg_rx_sense_data_0  <= reg_rx_sense_data_0  ;
            reg_rx_sense_data_1  <= reg_rx_sense_data_1  ;
            reg_rx_sense_data_2  <= reg_rx_sense_data_2  ;
            reg_rx_sense_data_3  <= reg_rx_sense_data_3  ;
            reg_tx_reg004        <= reg_tx_reg004        ;
            reg_rx_reg004        <= reg_rx_reg004        ;
            reg_rx_sense_reg004  <= reg_rx_sense_reg004  ;
        end
end

always @( * )
begin
    rdata = 32'd0;
    if (~pwrite & psel & penable)
      case(addr)
      'h00 : rdata = {reg_tx_data_0       };      
      'h04 : rdata = {reg_tx_data_1       };
      'h08 : rdata = {reg_tx_data_2       };
      'h0c : rdata = {reg_tx_data_3       };
      'h10 : rdata = {reg_rx_data_0       };
      'h14 : rdata = {reg_rx_data_1       };
      'h18 : rdata = {reg_rx_data_2       };
      'h1c : rdata = {reg_rx_data_3       };
      'h20 : rdata = {reg_rx_sense_data_0 };
      'h24 : rdata = {reg_rx_sense_data_1 };
      'h28 : rdata = {reg_rx_sense_data_2 };
      'h2c : rdata = {reg_rx_sense_data_3 };
      'h30 : rdata = {reg_tx_reg004       };
      'h34 : rdata = {reg_rx_reg004       };
      'h38 : rdata = {reg_rx_sense_reg004 };
      endcase      	
    else
     rdata = 32'd0;      
end 

assign tx_data_0        = reg_tx_data_0        ;
assign tx_data_1        = reg_tx_data_1        ;
assign tx_data_2        = reg_tx_data_2        ;
assign tx_data_3        = reg_tx_data_3        ;
assign rx_data_0        = reg_rx_data_0        ;
assign rx_data_1        = reg_rx_data_1        ;
assign rx_data_2        = reg_rx_data_2        ;
assign rx_data_3        = reg_rx_data_3        ;
assign rx_sense_data_0  = reg_rx_sense_data_0  ;
assign rx_sense_data_1  = reg_rx_sense_data_1  ;
assign rx_sense_data_2  = reg_rx_sense_data_2  ;
assign rx_sense_data_3  = reg_rx_sense_data_3  ;
assign tx_reg004        = reg_tx_reg004       ;
assign rx_reg004        = reg_rx_reg004       ;
assign rx_sense_reg004  = reg_rx_sense_reg004 ;


//===========================================
// FPGA DEBUG
//===========================================


endmodule
