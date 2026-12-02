// DUT is axi_ad9361, LVDS mode (CMOS_OR_LVDS_N = 0), 2R2T.
//
// This bench models the AD9361 BIST generator, not the FPGA TX PN.
// SPI register 0x3F4 is the chip register (not an AXI address):
//   [3:2] = 2'b10  inject at the RX data port
//   [1]   = 0      PRBS, not the BIST tone
//   [0]   = 1      enable
// Writing 0x09 makes the model drive that PRBS continuously on
// DATA_CLK / RX_FRAME / RX_D[5:0]. The FPGA TX pins are left open.
//
// The PRBS is the 16-stage generator from the AD9361 BIST FAQ, seed
// 16'h0A54. I is the bit-reverse of P[11:0], Q is P[15:4]. That is the
// packing axi_ad9361_rx_pnmon rebuilds into bitreverse(P) and steps with
// pn0fn. Both RX channels carry the same sample. The ADC monitors are
// set to the device sequence (pn_type = 1), not the FPGA PN9/PN11 path.

`timescale 1ns/1ps

module tb_axi_ad9361_lvds_bist;

  reg         rx_clk = 1'b0;
  reg         rstn = 1'b0;
  reg         done = 1'b0;
  integer     errors = 0;

  // 200 MHz. 2R2T at 50 MSPS: DATA_CLK = 4 * fs.
  always #2.5 rx_clk = ~rx_clk;

  wire        rx_clk_in_p = rx_clk;
  wire        rx_clk_in_n = ~rx_clk;

  // AD9361 SPI register 0x3F4. Stays 0 until the test writes 0x09.
  reg  [ 7:0] ad9361_reg_3f4 = 8'h00;
  wire        bist_rx_prbs = (ad9361_reg_3f4[3:2] == 2'b10) &&
                             (ad9361_reg_3f4[1] == 1'b0) &&
                             ad9361_reg_3f4[0];

  reg  [15:0] prbs = 16'h0A54;
  reg  [ 1:0] beat = 2'd3;
  reg  [11:0] i_hold = 12'd0;
  reg  [11:0] q_hold = 12'd0;
  reg  [ 5:0] fall_hold = 6'd0;
  reg         frame_hold = 1'b0;
  reg  [ 5:0] rx_data_p_r = 6'd0;
  reg         rx_frame_p_r = 1'b0;

  function [15:0] ad9361_prbs_step;
    input [15:0] din;
    reg          feedback;
    begin
      // Taps are every stage except bits 15 and 12. New bit enters at [15].
      feedback = din[ 0] ^ din[ 1] ^ din[ 2] ^ din[ 3] ^
                 din[ 4] ^ din[ 5] ^ din[ 6] ^ din[ 7] ^
                 din[ 8] ^ din[ 9] ^ din[10] ^ din[11] ^
                 din[13] ^ din[14];
      ad9361_prbs_step = {feedback, din[15:1]};
    end
  endfunction

  wire [ 1:0] beat_launch = beat + 2'd1;
  wire [15:0] prbs_cur = bist_rx_prbs ? prbs : 16'h0000;
  wire [11:0] i_now = {prbs_cur[0], prbs_cur[1], prbs_cur[2], prbs_cur[3],
                       prbs_cur[4], prbs_cur[5], prbs_cur[6], prbs_cur[7],
                       prbs_cur[8], prbs_cur[9], prbs_cur[10], prbs_cur[11]};
  wire [11:0] q_now = prbs_cur[15:4];
  wire [11:0] i_use = (beat_launch == 2'd0) ? i_now : i_hold;
  wire [11:0] q_use = (beat_launch == 2'd0) ? q_now : q_hold;

  // RX framer: rising edge lands in [23:12] (Q), falling edge in [11:0] (I).
  // Two DATA_CLK of frame=1 are channel 0, two of frame=0 are channel 1.
  // The first clock of a pair is [11:6], the second is [5:0].
  function [5:0] lane6;
    input [1:0]  sel;
    input [11:0] ch0;
    input [11:0] ch1;
    begin
      case (sel)
        2'd0: lane6 = ch0[11:6];
        2'd1: lane6 = ch0[5:0];
        2'd2: lane6 = ch1[11:6];
        default: lane6 = ch1[5:0];
      endcase
    end
  endfunction

  always @(posedge rx_clk) begin
    rx_data_p_r  <= #1 lane6(beat_launch, q_use, q_use);
    rx_frame_p_r <= #1 (beat_launch < 2'd2);
    fall_hold    <= lane6(beat_launch, i_use, i_use);
    frame_hold   <= (beat_launch < 2'd2);
    if (beat_launch == 2'd0) begin
      i_hold <= i_now;
      q_hold <= q_now;
      if (bist_rx_prbs)
        prbs <= ad9361_prbs_step(prbs);
      else
        prbs <= 16'h0A54;
    end
    beat <= beat_launch;
  end

  always @(negedge rx_clk) begin
    rx_data_p_r  <= #1 fall_hold;
    rx_frame_p_r <= #1 frame_hold;
  end

  wire [ 5:0] rx_data_in_p  = rx_data_p_r;
  wire [ 5:0] rx_data_in_n  = ~rx_data_in_p;
  wire        rx_frame_in_p = rx_frame_p_r;
  wire        rx_frame_in_n = ~rx_frame_in_p;

  wire        l_clk;
  wire        rst;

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
    .tx_clk_out_p (),
    .tx_clk_out_n (),
    .tx_frame_out_p (),
    .tx_frame_out_n (),
    .tx_data_out_p (),
    .tx_data_out_n (),
    .tx_clk_out (),
    .tx_frame_out (),
    .tx_data_out (),
    .enable (),
    .txnrx (),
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
        $display("[%0t] BIST ch%0d status=%h err=%b oos=%b",
                 $time, ch, rdata, rdata[2], rdata[1]);
        if (rdata[2:1] != 2'b00)
          unlocked = 1'b1;
      end
    end
  endtask

  initial begin
    $dumpfile("tb_axi_ad9361_lvds_bist.vcd");
    $dumpvars(0, tb_axi_ad9361_lvds_bist);
  end

`ifdef FSDB
  initial begin
    $fsdbDumpfile("tb_axi_ad9361_lvds_bist.fsdb");
    $fsdbDumpvars(0, tb_axi_ad9361_lvds_bist);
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

    // ADC out of reset. DAC common is left in reset: TX is not part of this test.
    axi_write(16'h0040, 32'h0000_0003);

    // pn_type=1, enable=1 selects the AD9361 device PN (pnseq_sel = 4'h1).
    $display("[%0t] program ADC device PN monitors", $time);
    for (ch = 0; ch < 4; ch = ch + 1)
      axi_write(adc_reg(ch, 0), 32'h0000_0003);

    // Chip SPI, not the FPGA register map.
    ad9361_reg_3f4 = 8'h09;
    $display("[%0t] AD9361 SPI 0x3F4 = %h (RX data port, PRBS, enable)",
             $time, ad9361_reg_3f4);

    wait_clks(256);
    axi_read(16'h005c, rdata);
    $display("[%0t] ADC common status %h (bit0 interface lock)", $time, rdata);
    if (rdata[0] !== 1'b1) begin
      $display("[%0t] BIST FAIL  RX frame status is not locked", $time);
      errors = errors + 1;
    end else begin
      $display("[%0t] BIST PASS  RX frame status locked", $time);
    end

    // Let the monitors lock onto the continuous BIST stream, then sample status.
    wait_clks(512);
    clear_pn_status;
    wait_clks(256);
    pn_unlocked(unlocked);

    if (unlocked) begin
      $display("[%0t] BIST FAIL  pn_err/pn_oos still set", $time);
      errors = errors + 1;
    end else begin
      $display("[%0t] BIST PASS", $time);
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

