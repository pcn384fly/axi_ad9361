// DUT is axi_ad9361, LVDS mode (CMOS_OR_LVDS_N = 0), 2R2T.
//
// DATA_CLK is generated here and driven into rx_clk_in_*. That is the same
// role the AD9361 plays on the board. l_clk comes from that pin. TX data and
// frame are looped back to RX. The core drives I on the rising edge and Q
// on the falling edge, but the RX framer files those edges the other way,
// so the loopback below exchanges the two edges and delays frame by one
// DATA_CLK. tx_clk_out is FB_CLK and is only observed.
//
// 2R2T LVDS sends one 48-bit sample as four DDR beats, so dac_datarate is 3
// and dac_valid is high for one l_clk every four.
//
// Test: AXI selects the internal PN source on all four DAC channels and
// the matching RX monitors (adc_pnseq_sel = 4'h9). After lock, pn_err and
// pn_oos read 0. If the sample phase is off by one, the loopback is
// delayed by one sample and the check is repeated.

`timescale 1ns/1ps

module tb_axi_ad9361_lvds_prbs;

  reg         rx_clk = 1'b0;
  reg         rstn = 1'b0;
  reg         done = 1'b0;
  reg         slip = 1'b0;
  integer     errors = 0;

  // 200 MHz. 2R2T at 50 MSPS: DATA_CLK = 4 * fs.
  always #2.5 rx_clk = ~rx_clk;

  wire        rx_clk_in_p = rx_clk;
  wire        rx_clk_in_n = ~rx_clk;

  wire        l_clk;
  wire        rst;
  wire        enable;
  wire        txnrx;
  wire        tx_clk_out_p, tx_clk_out_n;
  wire        tx_frame_out_p, tx_frame_out_n;
  wire [ 5:0] tx_data_out_p, tx_data_out_n;

  // Replay one DATA_CLK later: rising edge carries the previous falling
  // edge (Q), falling edge carries the previous rising edge (I).
  reg [ 5:0] iq_fix_d1 = 6'd0;
  reg [ 5:0] iq_fix_p  = 6'd0;
  reg        iq_fix_frame = 1'b0;

  always @(negedge rx_clk) begin
    iq_fix_d1 <= tx_data_out_p;
    iq_fix_p  <= #1 iq_fix_d1;
  end

  always @(posedge rx_clk) begin
    iq_fix_p     <= #1 tx_data_out_p;
    iq_fix_frame <= tx_frame_out_p;
  end

  reg  [ 5:0] rxd_p_d = 6'd0;
  reg         rxf_p_d = 1'b0;

  // One 48-bit sample is four DATA_CLK cycles, 20 ns at 200 MHz.
  always @(iq_fix_p)     rxd_p_d <= #20 iq_fix_p;
  always @(iq_fix_frame) rxf_p_d <= #20 iq_fix_frame;

  wire [ 5:0] rx_data_in_p  = slip ? rxd_p_d : iq_fix_p;
  wire [ 5:0] rx_data_in_n  = ~rx_data_in_p;
  wire        rx_frame_in_p = slip ? rxf_p_d : iq_fix_frame;
  wire        rx_frame_in_n = ~rx_frame_in_p;

  reg         s_axi_awvalid = 1'b0;
  reg  [15:0] s_axi_awaddr  = 16'd0;
  reg         s_axi_wvalid  = 1'b0;
  reg  [31:0] s_axi_wdata   = 32'd0;
  reg  [ 3:0] s_axi_wstrb   = 4'hf;
  wire        s_axi_awready;
  wire        s_axi_wready;
  wire        s_axi_bvalid;
  reg         s_axi_bready  = 1'b0;
  reg         s_axi_arvalid = 1'b0;
  reg  [15:0] s_axi_araddr  = 16'd0;
  wire        s_axi_arready;
  wire        s_axi_rvalid;
  wire [31:0] s_axi_rdata;
  reg         s_axi_rready  = 1'b0;

  axi_ad9361 #(
    .ID (0),
    .MODE_1R1T (0),
    .FPGA_TECHNOLOGY (1),
    .CMOS_OR_LVDS_N (0),
    .TDD_DISABLE (1),
    .PPS_RECEIVER_ENABLE (0),
    .DAC_IODELAY_ENABLE (0),
    .DAC_DDS_DISABLE (1),
    .DAC_IQCORRECTION_DISABLE (1),
    .ADC_DATAFORMAT_DISABLE (1),
    .ADC_DCFILTER_DISABLE (1),
    .ADC_IQCORRECTION_DISABLE (1),
    .USE_SSI_CLK (1),
    .MIMO_ENABLE (0),
    .DELAY_REFCLK_FREQUENCY (200)
  ) i_axi_ad9361 (
    .rx_clk_in_p (rx_clk_in_p),
    .rx_clk_in_n (rx_clk_in_n),
    .rx_frame_in_p (rx_frame_in_p),
    .rx_frame_in_n (rx_frame_in_n),
    .rx_data_in_p (rx_data_in_p),
    .rx_data_in_n (rx_data_in_n),
    .rx_clk_in (1'b0),
    .rx_frame_in (1'b0),
    .rx_data_in (12'd0),
    .tx_clk_out_p (tx_clk_out_p),
    .tx_clk_out_n (tx_clk_out_n),
    .tx_frame_out_p (tx_frame_out_p),
    .tx_frame_out_n (tx_frame_out_n),
    .tx_data_out_p (tx_data_out_p),
    .tx_data_out_n (tx_data_out_n),
    .tx_clk_out (),
    .tx_frame_out (),
    .tx_data_out (),
    .enable (enable),
    .txnrx (txnrx),
    .dac_sync_in (1'b0),
    .dac_sync_out (),
    .tdd_sync (1'b0),
    .tdd_sync_cntr (),
    .gps_pps (1'b0),
    .gps_pps_irq (),
    .delay_clk (rx_clk),
    .l_clk (l_clk),
    .clk (l_clk),
    .rst (rst),
    .adc_enable_i0 (),
    .adc_valid_i0 (),
    .adc_data_i0 (),
    .adc_enable_q0 (),
    .adc_valid_q0 (),
    .adc_data_q0 (),
    .adc_enable_i1 (),
    .adc_valid_i1 (),
    .adc_data_i1 (),
    .adc_enable_q1 (),
    .adc_valid_q1 (),
    .adc_data_q1 (),
    .adc_dovf (1'b0),
    .adc_r1_mode (),
    .dac_enable_i0 (),
    .dac_valid_i0 (),
    .dac_data_i0 (16'd0),
    .dac_enable_q0 (),
    .dac_valid_q0 (),
    .dac_data_q0 (16'd0),
    .dac_enable_i1 (),
    .dac_valid_i1 (),
    .dac_data_i1 (16'd0),
    .dac_enable_q1 (),
    .dac_valid_q1 (),
    .dac_data_q1 (16'd0),
    .dac_dunf (1'b0),
    .dac_r1_mode (),
    .s_axi_aclk (rx_clk),
    .s_axi_aresetn (rstn),
    .s_axi_awvalid (s_axi_awvalid),
    .s_axi_awaddr (s_axi_awaddr),
    .s_axi_awprot (3'b000),
    .s_axi_awready (s_axi_awready),
    .s_axi_wvalid (s_axi_wvalid),
    .s_axi_wdata (s_axi_wdata),
    .s_axi_wstrb (s_axi_wstrb),
    .s_axi_wready (s_axi_wready),
    .s_axi_bvalid (s_axi_bvalid),
    .s_axi_bresp (),
    .s_axi_bready (s_axi_bready),
    .s_axi_arvalid (s_axi_arvalid),
    .s_axi_araddr (s_axi_araddr),
    .s_axi_arprot (3'b000),
    .s_axi_arready (s_axi_arready),
    .s_axi_rvalid (s_axi_rvalid),
    .s_axi_rdata (s_axi_rdata),
    .s_axi_rresp (),
    .s_axi_rready (s_axi_rready),
    .up_enable (1'b1),
    .up_txnrx (1'b1),
    .up_dac_gpio_in (32'd0),
    .up_dac_gpio_out (),
    .up_adc_gpio_in (32'd0),
    .up_adc_gpio_out ()
  );

  function [15:0] adc_reg;
    input integer ch;
    input integer idx;
    begin
      adc_reg = 16'h0400 + (ch * 16'h40) + (idx * 16'h4);
    end
  endfunction

  function [15:0] dac_reg;
    input integer ch;
    input integer idx;
    begin
      dac_reg = 16'h4400 + (ch * 16'h40) + (idx * 16'h4);
    end
  endfunction

  task axi_write;
    input [15:0] addr;
    input [31:0] data;
    integer tmo;
    begin
      @(posedge rx_clk); #1;
      s_axi_awaddr  = addr;
      s_axi_wdata   = data;
      s_axi_wstrb   = 4'hf;
      s_axi_awvalid = 1'b1;
      s_axi_wvalid  = 1'b1;
      s_axi_bready  = 1'b1;
      tmo = 0;
      while (!(s_axi_awready && s_axi_wready)) begin
        @(posedge rx_clk); #1;
        tmo = tmo + 1;
        if (tmo > 200) begin
          $display("[%0t] AXI write timeout @ %h", $time, addr);
          errors = errors + 1;
          disable axi_write;
        end
      end
      s_axi_awvalid = 1'b0;
      s_axi_wvalid  = 1'b0;
      tmo = 0;
      while (!s_axi_bvalid) begin
        @(posedge rx_clk); #1;
        tmo = tmo + 1;
        if (tmo > 200) begin
          $display("[%0t] AXI write response timeout @ %h", $time, addr);
          errors = errors + 1;
          disable axi_write;
        end
      end
      s_axi_bready = 1'b0;
    end
  endtask

  task axi_read;
    input  [15:0] addr;
    output [31:0] data;
    integer tmo;
    begin
      @(posedge rx_clk); #1;
      s_axi_araddr  = addr;
      s_axi_arvalid = 1'b1;
      s_axi_rready  = 1'b1;
      tmo = 0;
      while (!s_axi_arready) begin
        @(posedge rx_clk); #1;
        tmo = tmo + 1;
        if (tmo > 200) begin
          $display("[%0t] AXI read timeout @ %h", $time, addr);
          errors = errors + 1;
          data = 32'hdeaddead;
          disable axi_read;
        end
      end
      s_axi_arvalid = 1'b0;
      tmo = 0;
      while (!s_axi_rvalid) begin
        @(posedge rx_clk); #1;
        tmo = tmo + 1;
        if (tmo > 200) begin
          $display("[%0t] AXI read data timeout @ %h", $time, addr);
          errors = errors + 1;
          data = 32'hdeaddead;
          disable axi_read;
        end
      end
      data = s_axi_rdata;
      s_axi_rready = 1'b0;
    end
  endtask

  task wait_clks;
    input integer n;
    integer k;
    begin
      for (k = 0; k < n; k = k + 1)
        @(posedge rx_clk);
      #1;
    end
  endtask

  task clear_pn_status;
    integer ch;
    begin
      for (ch = 0; ch < 4; ch = ch + 1)
        axi_write(adc_reg(ch, 1), 32'h0000_0006);
    end
  endtask

  task pn_unlocked;
    output unlocked;
    integer ch;
    reg [31:0] rdata;
    begin
      unlocked = 1'b0;
      for (ch = 0; ch < 4; ch = ch + 1) begin
        axi_read(adc_reg(ch, 1), rdata);
        $display("[%0t] PRBS ch%0d status=%h err=%b oos=%b",
                 $time, ch, rdata, rdata[2], rdata[1]);
        if (rdata[2:1] != 2'b00)
          unlocked = 1'b1;
      end
    end
  endtask

  initial begin
    $dumpfile("tb_axi_ad9361_lvds_prbs.vcd");
    $dumpvars(0, tb_axi_ad9361_lvds_prbs);
  end

`ifdef FSDB
  initial begin
    $fsdbDumpfile("tb_axi_ad9361_lvds_prbs.fsdb");
    $fsdbDumpvars(0, tb_axi_ad9361_lvds_prbs);
  end
`endif

  initial begin
    #500000;
    if (!done) begin
      $display("[%0t] TIMEOUT", $time);
      $finish(1);
    end
  end

  integer ch;
  integer edges;
  reg     frame_d;
  reg [31:0] rdata;
  reg     unlocked;

  initial begin
    $display("[%0t] reset", $time);
    wait_clks(20);
    rstn = 1'b1;
    wait_clks(20);

    axi_read(16'h0000, rdata);
    $display("[%0t] ADC version %h", $time, rdata);
    if (rdata == 32'hdeaddead) begin
      $display("[%0t] AXI read of ADC version failed", $time);
      errors = errors + 1;
    end

    // Release core reset, then one valid every four l_clk (2R2T frame).
    axi_write(16'h0040, 32'h0000_0003);
    axi_write(16'h4040, 32'h0000_0003);
    axi_write(16'h404c, 32'h0000_0003);

    // pn_enb selects the per-channel PN generator (data_sel reads back as 9).
    // pn_sel on the ADC monitor selects the matching 24-bit sequence.
    $display("[%0t] program PRBS", $time);
    for (ch = 0; ch < 4; ch = ch + 1) begin
      axi_write(dac_reg(ch, 5), 32'h0000_0001);
      axi_write(adc_reg(ch, 0), 32'h0000_0401);
    end
    wait_clks(256);

    for (ch = 0; ch < 4; ch = ch + 1) begin
      axi_read(dac_reg(ch, 6), rdata);
      $display("[%0t] DAC ch%0d data_sel=%h (expect 9)", $time, ch, rdata[3:0]);
      if (rdata[3:0] != 4'h9)
        errors = errors + 1;
    end

    // LVDS TX is alive: frame must change, enable/txnrx must come out of the ODDR.
    frame_d = tx_frame_out_p;
    edges = 0;
    begin : count_frame
      integer k;
      for (k = 0; k < 64; k = k + 1) begin
        @(posedge rx_clk); #1;
        if (tx_frame_out_p !== frame_d)
          edges = edges + 1;
        frame_d = tx_frame_out_p;
      end
    end
    $display("[%0t] LVDS tx_frame edges=%0d enable=%b txnrx=%b rst=%b",
             $time, edges, enable, txnrx, rst);
    if (edges < 2) begin
      $display("[%0t] LVDS FAIL  TX frame is not moving", $time);
      errors = errors + 1;
    end
    if (enable !== 1'b1 || txnrx !== 1'b1) begin
      $display("[%0t] LVDS FAIL  enable/txnrx stayed low", $time);
      errors = errors + 1;
    end

    wait_clks(256);
    axi_read(16'h005c, rdata);
    $display("[%0t] ADC common status %h (bit0 interface lock)", $time, rdata);
    if (rdata[0] !== 1'b1) begin
      $display("[%0t] LVDS FAIL  RX frame status is not locked", $time);
      errors = errors + 1;
    end else begin
      $display("[%0t] LVDS PASS  RX frame status locked", $time);
    end

    // Restart the PN generators together, then let the monitors lock.
    axi_write(16'h4044, 32'h0000_0001);
    wait_clks(256);
    wait_clks(512);
    wait_clks(256);
    clear_pn_status;
    wait_clks(256);
    pn_unlocked(unlocked);

    if (unlocked) begin
      $display("[%0t] PRBS phase off by one sample, delay the loopback and retry", $time);
      slip = 1'b1;
      wait_clks(512);
      wait_clks(256);
      clear_pn_status;
      wait_clks(256);
      pn_unlocked(unlocked);
    end

    if (unlocked) begin
      $display("[%0t] PRBS FAIL  pn_err/pn_oos still set", $time);
      errors = errors + 1;
    end else begin
      $display("[%0t] PRBS PASS", $time);
    end

    if (errors == 0)
      $display("[%0t] TEST PASSED", $time);
    else
      $display("[%0t] TEST FAILED  errors=%0d", $time, errors);

    done = 1'b1;
    wait_clks(20);
    $finish(errors == 0 ? 0 : 1);
  end

endmodule
