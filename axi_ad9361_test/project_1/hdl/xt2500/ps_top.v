module ps_top (
    output [31:00]     M06_AXI_0_araddr   ,
    output [02:00]     M06_AXI_0_arprot   ,
    input  [00:00]     M06_AXI_0_arready  ,
    output [00:00]     M06_AXI_0_arvalid  ,
    output [31:00]     M06_AXI_0_awaddr   ,
    output [02:00]     M06_AXI_0_awprot   ,
    input  [00:00]     M06_AXI_0_awready  ,
    output [00:00]     M06_AXI_0_awvalid  ,
    output [00:00]     M06_AXI_0_bready   ,
    input  [01:00]     M06_AXI_0_bresp    ,
    input  [00:00]     M06_AXI_0_bvalid   ,
    input  [31:00]     M06_AXI_0_rdata    ,
    output [00:00]     M06_AXI_0_rready   ,
    input  [01:00]     M06_AXI_0_rresp    ,
    input  [00:00]     M06_AXI_0_rvalid   ,
    output [31:00]     M06_AXI_0_wdata    ,
    input  [00:00]     M06_AXI_0_wready   ,
    output [03:00]     M06_AXI_0_wstrb    ,
    output [00:00]     M06_AXI_0_wvalid   ,
    output [31:00]   APB_M_0_paddr        ,
    output           APB_M_0_penable      ,
    input  [31:00]   APB_M_0_prdata       ,
    input            APB_M_0_pready       ,
    output           APB_M_0_psel         ,
    input            APB_M_0_pslverr      ,
    output [31:00]   APB_M_0_pwdata       ,
    output           APB_M_0_pwrite       ,
    output [12:00]   BRAM_PORTA_0_addr    ,
    output           BRAM_PORTA_0_clk     ,
    output [31:00]   BRAM_PORTA_0_din     ,
    input  [31:00]   BRAM_PORTA_0_dout    ,
    output           BRAM_PORTA_0_en      ,
    output           BRAM_PORTA_0_rst     ,
    output [03:00]   BRAM_PORTA_0_we      ,
    inout  [14:00]   DDR_addr             ,
    inout  [02:00]   DDR_ba               ,
    inout            DDR_cas_n            ,
    inout            DDR_ck_n             ,
    inout            DDR_ck_p             ,
    inout            DDR_cke              ,
    inout            DDR_cs_n             ,
    inout  [03:00]   DDR_dm               ,
    inout  [31:00]   DDR_dq               ,
    inout  [03:00]   DDR_dqs_n            ,
    inout  [03:00]   DDR_dqs_p            ,
    inout            DDR_odt              ,
    inout            DDR_ras_n            ,
    inout            DDR_reset_n          ,
    inout            DDR_we_n             ,
    inout            FIXED_IO_ddr_vrn     ,
    inout            FIXED_IO_ddr_vrp     ,
    inout  [53:00]   FIXED_IO_mio         ,
    inout            FIXED_IO_ps_clk      ,
    inout            FIXED_IO_ps_porb     ,
    inout            FIXED_IO_ps_srstb    ,
    output [63:00]   M_AXIS_MM2S_0_tdata  ,
    output [07:00]   M_AXIS_MM2S_0_tkeep  ,
    output           M_AXIS_MM2S_0_tlast  ,
    input            M_AXIS_MM2S_0_tready ,
    output           M_AXIS_MM2S_0_tvalid ,
    input  [63:00]   S_AXIS_S2MM_0_tdata  ,
    input  [07:00]   S_AXIS_S2MM_0_tkeep  ,
    input            S_AXIS_S2MM_0_tlast  ,
    output           S_AXIS_S2MM_0_tready ,
    input            S_AXIS_S2MM_0_tvalid ,
    output           FCLK_CLK0_0          ,
    output           FCLK_RESET0_N_0      ,
    input            UART_0_rxd           ,
    output           UART_0_txd           ,
    input            UART_1_rxd           ,
    output           UART_1_txd           ,
    // interrupt
    input            uio_int1             ,
    input            uio_int2             ,
    // io
    inout            io_PL_LED              
);

parameter  USE_IO  = 1; // io_emio number
parameter  IDLE_IO = 64 - USE_IO;
// emio
wire [USE_IO-1:00]  zynq_gpio_i ;
wire [USE_IO-1:00]  zynq_gpio_o ;
wire [USE_IO-1:00]  zynq_gpio_t ;
wire [USE_IO-1:00]  ps_emio     ;

wire [63:0] GPIO_0_0_tri_i ;
wire [63:0] GPIO_0_0_tri_o ;
wire [63:0] GPIO_0_0_tri_t ;

assign GPIO_0_0_tri_i = {{IDLE_IO{1'b0}}, zynq_gpio_i} ;
assign zynq_gpio_t    = GPIO_0_0_tri_t[USE_IO-1:00] ;
assign zynq_gpio_o    = GPIO_0_0_tri_o[USE_IO-1:00] ;

assign ps_emio = {
    // io_RF_SW_EN           , // gpio_961 0-valid
    io_PL_LED               // gpio_960 906+54=960
};

gpio_conv #(
    .DATA_WIDTH(USE_IO)
) u_gpio_conv (
    .o_zynq_gpio   ( zynq_gpio_i ),
    .i_zynq_gpio   ( zynq_gpio_o ),
    .i_zynq_gpio_t ( zynq_gpio_t ),
    .io_dev_gpio   ( ps_emio )
);

wire  [01:00]   M06_AXI_0_arburst    ;
wire  [03:00]   M06_AXI_0_arcache    ;
wire  [11:00]   M06_AXI_0_arid       ;
wire  [07:00]   M06_AXI_0_arlen      ;
wire  [00:00]   M06_AXI_0_arlock     ;
wire  [03:00]   M06_AXI_0_arqos      ;
wire  [03:00]   M06_AXI_0_arregion   ;
wire  [02:00]   M06_AXI_0_arsize     ;
wire  [01:00]   M06_AXI_0_awburst    ;
wire  [03:00]   M06_AXI_0_awcache    ;
wire  [11:00]   M06_AXI_0_awid       ;
wire  [07:00]   M06_AXI_0_awlen      ;
wire  [00:00]   M06_AXI_0_awlock     ;
wire  [03:00]   M06_AXI_0_awqos      ;
wire  [03:00]   M06_AXI_0_awregion   ;
wire  [02:00]   M06_AXI_0_awsize     ;
wire  [11:00]   M06_AXI_0_bid        ;
wire  [11:00]   M06_AXI_0_rid        ;
wire  [00:00]   M06_AXI_0_rlast      ;
wire  [00:00]   M06_AXI_0_wlast      ;

assign M06_AXI_0_bid   = 12'd0 ;
assign M06_AXI_0_rid   = 12'd0 ;
assign M06_AXI_0_rlast = 1'b1  ;
assign M06_AXI_0_wlast = 1'b1  ;

design_1 u_design_1 (
    .APB_M_0_paddr          ( APB_M_0_paddr        ) ,
    .APB_M_0_penable        ( APB_M_0_penable      ) ,
    .APB_M_0_prdata         ( APB_M_0_prdata       ) ,
    .APB_M_0_pready         ( APB_M_0_pready       ) ,
    .APB_M_0_psel           ( APB_M_0_psel         ) ,
    .APB_M_0_pslverr        ( APB_M_0_pslverr      ) ,
    .APB_M_0_pwdata         ( APB_M_0_pwdata       ) ,
    .APB_M_0_pwrite         ( APB_M_0_pwrite       ) ,
    .BRAM_PORTA_0_addr      ( BRAM_PORTA_0_addr    ) ,
    .BRAM_PORTA_0_clk       ( BRAM_PORTA_0_clk     ) ,
    .BRAM_PORTA_0_din       ( BRAM_PORTA_0_din     ) ,
    .BRAM_PORTA_0_dout      ( BRAM_PORTA_0_dout    ) ,
    .BRAM_PORTA_0_en        ( BRAM_PORTA_0_en      ) ,
    .BRAM_PORTA_0_rst       ( BRAM_PORTA_0_rst     ) ,
    .BRAM_PORTA_0_we        ( BRAM_PORTA_0_we      ) ,
    .DDR_0_addr             ( DDR_addr             ) ,
    .DDR_0_ba               ( DDR_ba               ) ,
    .DDR_0_cas_n            ( DDR_cas_n            ) ,
    .DDR_0_ck_n             ( DDR_ck_n             ) ,
    .DDR_0_ck_p             ( DDR_ck_p             ) ,
    .DDR_0_cke              ( DDR_cke              ) ,
    .DDR_0_cs_n             ( DDR_cs_n             ) ,
    .DDR_0_dm               ( DDR_dm               ) ,
    .DDR_0_dq               ( DDR_dq               ) ,
    .DDR_0_dqs_n            ( DDR_dqs_n            ) ,
    .DDR_0_dqs_p            ( DDR_dqs_p            ) ,
    .DDR_0_odt              ( DDR_odt              ) ,
    .DDR_0_ras_n            ( DDR_ras_n            ) ,
    .DDR_0_reset_n          ( DDR_reset_n          ) ,
    .DDR_0_we_n             ( DDR_we_n             ) ,
    .FCLK_CLK0_0            ( FCLK_CLK0_0          ) ,
    .FCLK_RESET0_N_0        ( FCLK_RESET0_N_0      ) ,
    .FIXED_IO_0_ddr_vrn     ( FIXED_IO_ddr_vrn     ) ,
    .FIXED_IO_0_ddr_vrp     ( FIXED_IO_ddr_vrp     ) ,
    .FIXED_IO_0_mio         ( FIXED_IO_mio         ) ,
    .FIXED_IO_0_ps_clk      ( FIXED_IO_ps_clk      ) ,
    .FIXED_IO_0_ps_porb     ( FIXED_IO_ps_porb     ) ,
    .FIXED_IO_0_ps_srstb    ( FIXED_IO_ps_srstb    ) ,
    .GPIO_0_0_tri_i         ( GPIO_0_0_tri_i       ) ,
    .GPIO_0_0_tri_o         ( GPIO_0_0_tri_o       ) ,
    .GPIO_0_0_tri_t         ( GPIO_0_0_tri_t       ) ,
    .M06_AXI_0_araddr       ( M06_AXI_0_araddr     ) ,
    .M06_AXI_0_arburst      ( M06_AXI_0_arburst    ) ,
    .M06_AXI_0_arcache      ( M06_AXI_0_arcache    ) ,
    .M06_AXI_0_arid         ( M06_AXI_0_arid       ) ,
    .M06_AXI_0_arlen        ( M06_AXI_0_arlen      ) ,
    .M06_AXI_0_arlock       ( M06_AXI_0_arlock     ) ,
    .M06_AXI_0_arprot       ( M06_AXI_0_arprot     ) ,
    .M06_AXI_0_arqos        ( M06_AXI_0_arqos      ) ,
    .M06_AXI_0_arready      ( M06_AXI_0_arready    ) ,
    .M06_AXI_0_arregion     ( M06_AXI_0_arregion   ) ,
    .M06_AXI_0_arsize       ( M06_AXI_0_arsize     ) ,
    .M06_AXI_0_arvalid      ( M06_AXI_0_arvalid    ) ,
    .M06_AXI_0_awaddr       ( M06_AXI_0_awaddr     ) ,
    .M06_AXI_0_awburst      ( M06_AXI_0_awburst    ) ,
    .M06_AXI_0_awcache      ( M06_AXI_0_awcache    ) ,
    .M06_AXI_0_awid         ( M06_AXI_0_awid       ) ,
    .M06_AXI_0_awlen        ( M06_AXI_0_awlen      ) ,
    .M06_AXI_0_awlock       ( M06_AXI_0_awlock     ) ,
    .M06_AXI_0_awprot       ( M06_AXI_0_awprot     ) ,
    .M06_AXI_0_awqos        ( M06_AXI_0_awqos      ) ,
    .M06_AXI_0_awready      ( M06_AXI_0_awready    ) ,
    .M06_AXI_0_awregion     ( M06_AXI_0_awregion   ) ,
    .M06_AXI_0_awsize       ( M06_AXI_0_awsize     ) ,
    .M06_AXI_0_awvalid      ( M06_AXI_0_awvalid    ) ,
    .M06_AXI_0_bid          ( M06_AXI_0_bid        ) ,
    .M06_AXI_0_bready       ( M06_AXI_0_bready     ) ,
    .M06_AXI_0_bresp        ( M06_AXI_0_bresp      ) ,
    .M06_AXI_0_bvalid       ( M06_AXI_0_bvalid     ) ,
    .M06_AXI_0_rdata        ( M06_AXI_0_rdata      ) ,
    .M06_AXI_0_rid          ( M06_AXI_0_rid        ) ,
    .M06_AXI_0_rlast        ( M06_AXI_0_rlast      ) ,
    .M06_AXI_0_rready       ( M06_AXI_0_rready     ) ,
    .M06_AXI_0_rresp        ( M06_AXI_0_rresp      ) ,
    .M06_AXI_0_rvalid       ( M06_AXI_0_rvalid     ) ,
    .M06_AXI_0_wdata        ( M06_AXI_0_wdata      ) ,
    .M06_AXI_0_wlast        ( M06_AXI_0_wlast      ) ,
    .M06_AXI_0_wready       ( M06_AXI_0_wready     ) ,
    .M06_AXI_0_wstrb        ( M06_AXI_0_wstrb      ) ,
    .M06_AXI_0_wvalid       ( M06_AXI_0_wvalid     ) ,
    .M_AXIS_MM2S_0_tdata    ( M_AXIS_MM2S_0_tdata  ) ,
    .M_AXIS_MM2S_0_tkeep    ( M_AXIS_MM2S_0_tkeep  ) ,
    .M_AXIS_MM2S_0_tlast    ( M_AXIS_MM2S_0_tlast  ) ,
    .M_AXIS_MM2S_0_tready   ( M_AXIS_MM2S_0_tready ) ,
    .M_AXIS_MM2S_0_tvalid   ( M_AXIS_MM2S_0_tvalid ) ,
    .S_AXIS_S2MM_0_tdata    ( S_AXIS_S2MM_0_tdata  ) ,
    .S_AXIS_S2MM_0_tkeep    ( S_AXIS_S2MM_0_tkeep  ) ,
    .S_AXIS_S2MM_0_tlast    ( S_AXIS_S2MM_0_tlast  ) ,
    .S_AXIS_S2MM_0_tready   ( S_AXIS_S2MM_0_tready ) ,
    .S_AXIS_S2MM_0_tvalid   ( S_AXIS_S2MM_0_tvalid ) ,
    .UART_0_rxd             ( UART_0_rxd           ) ,
    .UART_0_txd             ( UART_0_txd           ) ,
    .UART_1_rxd             ( UART_1_rxd           ) ,
    .UART_1_txd             ( UART_1_txd           ) ,
    .uio_int1               ( uio_int1             ) ,
    .uio_int2               ( uio_int2             )
);
    
endmodule