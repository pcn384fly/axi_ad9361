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
// Test: a 12-bit complex tone on dac_data_*[15:4] comes back on
// adc_data_*[11:0]. I = cos, Q = sin, 64 samples per cycle
// (781.25 kHz at 50 MSPS). adc interface status locks, and enable/txnrx
// leave reset.

`timescale 1ns/1ps

module tb_axi_ad9361_lvds_sine;

  reg         rx_clk = 1'b0;
  reg         rstn = 1'b0;
  reg         done = 1'b0;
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

  wire [ 5:0] rx_data_in_p  = iq_fix_p;
  wire [ 5:0] rx_data_in_n  = ~rx_data_in_p;
  wire        rx_frame_in_p = iq_fix_frame;
  wire        rx_frame_in_n = ~rx_frame_in_p;

  // One cycle of a complex tone. Both TX channels carry the same sample.
  localparam integer SINE_LEN = 64;
  localparam integer SINE_AMP = 1800;

  reg signed [11:0] sine_i [0:SINE_LEN-1];
  reg signed [11:0] sine_q [0:SINE_LEN-1];
  integer sine_phase = 0;
  integer sine_sent = 0;

  reg [11:0] cap_i0 [0:SINE_LEN-1];
  reg [11:0] cap_q0 [0:SINE_LEN-1];
  reg [11:0] cap_i1 [0:SINE_LEN-1];
  reg [11:0] cap_q1 [0:SINE_LEN-1];

  wire        adc_valid_i0, adc_valid_q0, adc_valid_i1, adc_valid_q1;
  wire [15:0] adc_data_i0, adc_data_q0, adc_data_i1, adc_data_q1;
  wire        dac_valid_i0;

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
    .adc_valid_i0 (adc_valid_i0),
    .adc_data_i0 (adc_data_i0),
    .adc_enable_q0 (),
    .adc_valid_q0 (adc_valid_q0),
    .adc_data_q0 (adc_data_q0),
    .adc_enable_i1 (),
    .adc_valid_i1 (adc_valid_i1),
    .adc_data_i1 (adc_data_i1),
    .adc_enable_q1 (),
    .adc_valid_q1 (adc_valid_q1),
    .adc_data_q1 (adc_data_q1),
    .adc_dovf (1'b0),
    .adc_r1_mode (),
    .dac_enable_i0 (),
    .dac_valid_i0 (dac_valid_i0),
    .dac_data_i0 ({sine_i[sine_phase], 4'h0}),
    .dac_enable_q0 (),
    .dac_valid_q0 (),
    .dac_data_q0 ({sine_q[sine_phase], 4'h0}),
    .dac_enable_i1 (),
    .dac_valid_i1 (),
    .dac_data_i1 ({sine_i[sine_phase], 4'h0}),
    .dac_enable_q1 (),
    .dac_valid_q1 (),
    .dac_data_q1 ({sine_q[sine_phase], 4'h0}),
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

  // 64-point complex tone. fs = 50 MSPS, so the tone is 781.25 kHz.
  initial begin : gen_sine
    integer si;
    real ang;
    real vi;
    real vq;
    for (si = 0; si < SINE_LEN; si = si + 1) begin
      ang = 2.0 * 3.141592653589793 * si / SINE_LEN;
      vi = SINE_AMP * $cos(ang);
      vq = SINE_AMP * $sin(ang);
      sine_i[si] = $rtoi(vi >= 0.0 ? vi + 0.5 : vi - 0.5);
      sine_q[si] = $rtoi(vq >= 0.0 ? vq + 0.5 : vq - 0.5);
    end
  end

  // The core samples dac_data on the l_clk before dac_valid_i0. Advance on
  // dac_valid_i0 so the value just sampled stays on the bus for that beat,
  // and the next table entry is held across the following four l_clk.
  always @(posedge l_clk) begin
    if (dac_valid_i0 == 1'b1) begin
      if (sine_phase == SINE_LEN-1)
        sine_phase <= 0;
      else
        sine_phase <= sine_phase + 1;
      sine_sent <= sine_sent + 1;
    end
  end

  task expect_sine;
    integer k;
    integer phase;
    integer idx;
    integer guard;
    integer n;
    integer matched;
    reg [11:0] exp_i;
    reg [11:0] exp_q;
    reg ok;
    begin
      n = 0;
      guard = 0;
      while ((sine_sent < (SINE_LEN * 2)) && (guard < 40000)) begin
        @(posedge rx_clk); #1;
        guard = guard + 1;
      end
      if (sine_sent < (SINE_LEN * 2)) begin
        $display("[%0t] LVDS FAIL  sine source did not advance", $time);
        errors = errors + 1;
        disable expect_sine;
      end

      n = 0;
      guard = 0;
      while ((n < SINE_LEN) && (guard < 40000)) begin
        @(posedge rx_clk); #1;
        guard = guard + 1;
        if (adc_valid_i0) begin
          cap_i0[n] = adc_data_i0[11:0];
          cap_q0[n] = adc_data_q0[11:0];
          cap_i1[n] = adc_data_i1[11:0];
          cap_q1[n] = adc_data_q1[11:0];
          n = n + 1;
        end
      end
      if (n < SINE_LEN) begin
        $display("[%0t] LVDS FAIL  only %0d sine samples captured", $time, n);
        errors = errors + 1;
        disable expect_sine;
      end

      matched = 0;
      for (phase = 0; phase < SINE_LEN; phase = phase + 1) begin
        ok = 1'b1;
        for (k = 0; k < SINE_LEN; k = k + 1) begin
          idx = phase + k;
          if (idx >= SINE_LEN)
            idx = idx - SINE_LEN;
          exp_i = sine_i[idx];
          exp_q = sine_q[idx];
          if ((cap_i0[k] !== exp_i) || (cap_q0[k] !== exp_q) ||
              (cap_i1[k] !== exp_i) || (cap_q1[k] !== exp_q))
            ok = 1'b0;
        end
        if (ok)
          matched = phase + 1;
      end

      if (matched == 0) begin
        $display("[%0t] LVDS FAIL  sine not found on RX", $time);
        $display("[%0t] LVDS cap0 %h %h %h %h", $time,
                 cap_i0[0], cap_q0[0], cap_i1[0], cap_q1[0]);
        $display("[%0t] LVDS cap1 %h %h %h %h", $time,
                 cap_i0[1], cap_q0[1], cap_i1[1], cap_q1[1]);
        $display("[%0t] LVDS cap2 %h %h %h %h", $time,
                 cap_i0[2], cap_q0[2], cap_i1[2], cap_q1[2]);
        errors = errors + 1;
      end else begin
        $display("[%0t] LVDS PASS  sine I=cos Q=sin amp=%0d n=%0d phase=%0d",
                 $time, SINE_AMP, SINE_LEN, matched-1);
      end
    end
  endtask

  initial begin
    $dumpfile("tb_axi_ad9361_lvds_sine.vcd");
    $dumpvars(0, tb_axi_ad9361_lvds_sine);
  end

`ifdef FSDB
  initial begin
    $fsdbDumpfile("tb_axi_ad9361_lvds_sine.fsdb");
    $fsdbDumpvars(0, tb_axi_ad9361_lvds_sine);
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

    $display("[%0t] program DMA IQ source", $time);
    for (ch = 0; ch < 4; ch = ch + 1) begin
      axi_write(dac_reg(ch, 5), 32'h0000_0000);
      axi_write(dac_reg(ch, 6), 32'h0000_0002);
    end
    wait_clks(256);

    for (ch = 0; ch < 4; ch = ch + 1) begin
      axi_read(dac_reg(ch, 6), rdata);
      $display("[%0t] DAC ch%0d data_sel=%h (expect 2)", $time, ch, rdata[3:0]);
      if (rdata[3:0] != 4'h2)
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

    $display("[%0t] send complex sine, %0d samples/cycle amp=%0d",
             $time, SINE_LEN, SINE_AMP);
    expect_sine;

    wait_clks(256);
    axi_read(16'h005c, rdata);
    $display("[%0t] ADC common status %h (bit0 interface lock)", $time, rdata);
    if (rdata[0] !== 1'b1) begin
      $display("[%0t] LVDS FAIL  RX frame status is not locked", $time);
      errors = errors + 1;
    end else begin
      $display("[%0t] LVDS PASS  RX frame status locked", $time);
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
