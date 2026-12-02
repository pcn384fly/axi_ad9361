// APB master -> apb_to_axi_lite -> up_axi -> a small register file.
// up_axi is the slave inside axi_ad9361, so this checks the handshake the
// bridge has to satisfy. Addresses are the same byte addresses as the core.

`timescale 1ns/1ps

module tb_apb_to_axi_lite;

  reg         pclk = 1'b0;
  reg         presetn = 1'b0;
  integer     errors = 0;

  always #5 pclk = ~pclk;

  reg         psel = 1'b0;
  reg         penable = 1'b0;
  reg         pwrite = 1'b0;
  reg  [15:0] paddr = 16'd0;
  reg  [31:0] pwdata = 32'd0;
  wire [31:0] prdata;
  wire        pready;
  wire        pslverr;

  wire        awvalid, awready, wvalid, wready, bvalid, bready;
  wire        arvalid, arready, rvalid, rready;
  wire [15:0] awaddr, araddr;
  wire [31:0] wdata, rdata;
  wire [ 3:0] wstrb;
  wire [ 2:0] awprot, arprot;
  wire [ 1:0] bresp, rresp;

  wire        up_wreq, up_wack, up_rreq, up_rack;
  wire [13:0] up_waddr, up_raddr;
  wire [31:0] up_wdata, up_rdata;

  apb_to_axi_lite #(.ADDR_WIDTH(16)) i_bridge (
    .pclk (pclk),
    .presetn (presetn),
    .psel (psel),
    .penable (penable),
    .pwrite (pwrite),
    .paddr (paddr),
    .pwdata (pwdata),
    .prdata (prdata),
    .pready (pready),
    .pslverr (pslverr),
    .m_axi_awvalid (awvalid),
    .m_axi_awaddr (awaddr),
    .m_axi_awprot (awprot),
    .m_axi_awready (awready),
    .m_axi_wvalid (wvalid),
    .m_axi_wdata (wdata),
    .m_axi_wstrb (wstrb),
    .m_axi_wready (wready),
    .m_axi_bvalid (bvalid),
    .m_axi_bresp (bresp),
    .m_axi_bready (bready),
    .m_axi_arvalid (arvalid),
    .m_axi_araddr (araddr),
    .m_axi_arprot (arprot),
    .m_axi_arready (arready),
    .m_axi_rvalid (rvalid),
    .m_axi_rdata (rdata),
    .m_axi_rresp (rresp),
    .m_axi_rready (rready)
  );

  up_axi #(.AXI_ADDRESS_WIDTH(16)) i_up_axi (
    .up_rstn (presetn),
    .up_clk (pclk),
    .up_axi_awvalid (awvalid),
    .up_axi_awaddr (awaddr),
    .up_axi_awready (awready),
    .up_axi_wvalid (wvalid),
    .up_axi_wdata (wdata),
    .up_axi_wstrb (wstrb),
    .up_axi_wready (wready),
    .up_axi_bvalid (bvalid),
    .up_axi_bresp (bresp),
    .up_axi_bready (bready),
    .up_axi_arvalid (arvalid),
    .up_axi_araddr (araddr),
    .up_axi_arready (arready),
    .up_axi_rvalid (rvalid),
    .up_axi_rresp (rresp),
    .up_axi_rdata (rdata),
    .up_axi_rready (rready),
    .up_wreq (up_wreq),
    .up_waddr (up_waddr),
    .up_wdata (up_wdata),
    .up_wack (up_wack),
    .up_rreq (up_rreq),
    .up_raddr (up_raddr),
    .up_rdata (up_rdata),
    .up_rack (up_rack)
  );

  reg [31:0] mem [0:1023];
  reg        up_wack_r = 1'b0;
  reg        up_rack_r = 1'b0;
  reg [31:0] up_rdata_r = 32'd0;
  integer    mi;

  assign up_wack  = up_wack_r;
  assign up_rack  = up_rack_r;
  assign up_rdata = up_rdata_r;


  `ifdef FSDB
  initial begin
    $fsdbDumpfile("tb_apb_to_axi_lite.fsdb");
    $fsdbDumpvars(0, tb_apb_to_axi_lite);
  end
`endif

  initial begin
    for (mi = 0; mi < 1024; mi = mi + 1)
      mem[mi] = 32'd0;
  end

  always @(posedge pclk) begin
    if (!presetn) begin
      up_wack_r  <= 1'b0;
      up_rack_r  <= 1'b0;
      up_rdata_r <= 32'd0;
    end else begin
      up_wack_r <= 1'b0;
      up_rack_r <= 1'b0;
      if (up_wreq) begin
        mem[up_waddr[9:0]] <= up_wdata;
        up_wack_r <= 1'b1;
      end
      if (up_rreq) begin
        up_rdata_r <= mem[up_raddr[9:0]];
        up_rack_r <= 1'b1;
      end
    end
  end

  task apb_write;
    input [15:0] addr;
    input [31:0] data;
    integer tmo;
    begin
      @(posedge pclk); #1;
      paddr   = addr;
      pwdata  = data;
      pwrite  = 1'b1;
      psel    = 1'b1;
      penable = 1'b0;
      @(posedge pclk); #1;
      penable = 1'b1;
      tmo = 0;
      while (pready !== 1'b1) begin
        @(posedge pclk); #1;
        tmo = tmo + 1;
        if (tmo > 100) begin
          $display("[%0t] APB write timeout @ %h", $time, addr);
          errors = errors + 1;
          disable apb_write;
        end
      end
      if (pslverr !== 1'b0) begin
        $display("[%0t] APB write error @ %h", $time, addr);
        errors = errors + 1;
      end
      if (wstrb !== 4'hf || awprot !== 3'b000) begin
        $display("[%0t] APB write wstrb/awprot mismatch", $time);
        errors = errors + 1;
      end
      psel    = 1'b0;
      penable = 1'b0;
    end
  endtask

  task apb_read;
    input  [15:0] addr;
    output [31:0] data;
    integer tmo;
    begin
      @(posedge pclk); #1;
      paddr   = addr;
      pwrite  = 1'b0;
      psel    = 1'b1;
      penable = 1'b0;
      @(posedge pclk); #1;
      penable = 1'b1;
      tmo = 0;
      while (pready !== 1'b1) begin
        @(posedge pclk); #1;
        tmo = tmo + 1;
        if (tmo > 100) begin
          $display("[%0t] APB read timeout @ %h", $time, addr);
          errors = errors + 1;
          data = 32'hdeaddead;
          disable apb_read;
        end
      end
      data = prdata;
      if (pslverr !== 1'b0) begin
        $display("[%0t] APB read error @ %h", $time, addr);
        errors = errors + 1;
      end
      psel    = 1'b0;
      penable = 1'b0;
    end
  endtask

  task check_read;
    input [15:0] addr;
    input [31:0] exp_data;
    reg   [31:0] data;
    begin
      apb_read(addr, data);
      $display("[%0t] read %h = %h (expect %h)", $time, addr, data, exp_data);
      if (data !== exp_data)
        errors = errors + 1;
    end
  endtask

  reg [31:0] rdata_chk;

  initial begin
    repeat (4) @(posedge pclk);
    presetn = 1'b1;
    repeat (2) @(posedge pclk); #1;

    apb_write(16'h0040, 32'h0000_0003);
    apb_write(16'h0400, 32'h0000_0003);
    apb_write(16'h0440, 32'h0000_0003);
    apb_write(16'h0404, 32'h0000_0006);

    check_read(16'h0040, 32'h0000_0003);
    check_read(16'h0400, 32'h0000_0003);
    check_read(16'h0440, 32'h0000_0003);
    check_read(16'h0404, 32'h0000_0006);
    check_read(16'h0480, 32'h0000_0000);

    // The byte address lands in up_axi with [1:0] dropped.
    if (mem[14'h0040 >> 2] !== 32'h3) begin
      $display("[%0t] word address map mismatch", $time);
      errors = errors + 1;
    end

    if (errors == 0)
      $display("[%0t] TEST PASSED", $time);
    else
      $display("[%0t] TEST FAILED  errors=%0d", $time, errors);
    $finish(errors == 0 ? 0 : 1);
  end

  initial begin
    #100000;
    $display("[%0t] TIMEOUT", $time);
    $finish(1);
  end

endmodule
