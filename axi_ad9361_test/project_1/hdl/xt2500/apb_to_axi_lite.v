// APB to AXI4-Lite bridge for the axi_ad9361 register port.
//
// axi_ad9361.s_axi is AXI4-Lite: 16-bit byte address, 32-bit data, no burst.
// up_axi starts a write only when AWVALID and WVALID are both high, so this
// bridge presents them together and keeps each one high until that channel
// accepts it. PREADY stays low until BVALID (write) or RVALID (read).
//
// pclk is s_axi_aclk and presetn is s_axi_aresetn. PADDR is a byte address
// with [1:0] = 0, the same addresses used by the LVDS testbenches (0x0040,
// 0x0400, ...). WSTRB is 4'hF. AWPROT and ARPROT are 0.
// IQ samples stay on adc_data_* / dac_data_*. They do not go through APB.

`timescale 1ns/100ps

module apb_to_axi_lite #(
  parameter ADDR_WIDTH = 16
) (
  input                       pclk,
  input                       presetn,

  input                       psel,
  input                       penable,
  input                       pwrite,
  input      [ADDR_WIDTH-1:0] paddr,
  input      [31:0]           pwdata,
  output     [31:0]           prdata,
  output                      pready,
  output                      pslverr,

  output                      m_axi_awvalid,
  output     [ADDR_WIDTH-1:0] m_axi_awaddr,
  output     [2:0]            m_axi_awprot,
  input                       m_axi_awready,
  output                      m_axi_wvalid,
  output     [31:0]           m_axi_wdata,
  output     [3:0]            m_axi_wstrb,
  input                       m_axi_wready,
  input                       m_axi_bvalid,
  input      [1:0]            m_axi_bresp,
  output                      m_axi_bready,
  output                      m_axi_arvalid,
  output     [ADDR_WIDTH-1:0] m_axi_araddr,
  output     [2:0]            m_axi_arprot,
  input                       m_axi_arready,
  input                       m_axi_rvalid,
  input      [31:0]           m_axi_rdata,
  input      [1:0]            m_axi_rresp,
  output                      m_axi_rready
);

  localparam ST_IDLE       = 3'd0;
  localparam ST_WRITE      = 3'd1;
  localparam ST_WRITE_RESP = 3'd2;
  localparam ST_READ       = 3'd3;
  localparam ST_READ_DATA  = 3'd4;
  localparam ST_DONE       = 3'd5;

  reg [2:0]            state   = ST_IDLE;
  reg                  aw_done = 1'b0;
  reg                  w_done  = 1'b0;
  reg [ADDR_WIDTH-1:0] addr_q  = {ADDR_WIDTH{1'b0}};
  reg [31:0]           data_q  = 32'd0;
  reg [31:0]           rdata_q = 32'd0;
  reg [1:0]            resp_q  = 2'b00;

  wire write_go = (state == ST_IDLE) && psel && penable && pwrite;
  wire read_go  = (state == ST_IDLE) && psel && penable && !pwrite;

  assign m_axi_awvalid = (state == ST_WRITE) && !aw_done;
  assign m_axi_wvalid  = (state == ST_WRITE) && !w_done;
  assign m_axi_awaddr  = addr_q;
  assign m_axi_wdata   = data_q;
  assign m_axi_wstrb   = 4'hf;
  assign m_axi_awprot  = 3'b000;
  assign m_axi_bready  = (state == ST_WRITE_RESP);

  assign m_axi_arvalid = (state == ST_READ);
  assign m_axi_araddr  = addr_q;
  assign m_axi_arprot  = 3'b000;
  assign m_axi_rready  = (state == ST_READ_DATA);

  // PREADY is held through ST_DONE so the master samples it on the
  // following clock. Read data is latched because RVALID falls once accepted.
  assign prdata  = rdata_q;
  assign pready  = (state == ST_DONE);
  assign pslverr = pready && resp_q[1];

  always @(posedge pclk) begin
    if (presetn == 1'b0) begin
      state   <= ST_IDLE;
      aw_done <= 1'b0;
      w_done  <= 1'b0;
      addr_q  <= {ADDR_WIDTH{1'b0}};
      data_q  <= 32'd0;
      rdata_q <= 32'd0;
      resp_q  <= 2'b00;
    end else begin
      case (state)
        ST_IDLE: begin
          aw_done <= 1'b0;
          w_done  <= 1'b0;
          if (write_go || read_go) begin
            addr_q <= paddr;
            data_q <= pwdata;
            state  <= write_go ? ST_WRITE : ST_READ;
          end
        end
        ST_WRITE: begin
          if (m_axi_awready)
            aw_done <= 1'b1;
          if (m_axi_wready)
            w_done <= 1'b1;
          if ((aw_done || m_axi_awready) && (w_done || m_axi_wready))
            state <= ST_WRITE_RESP;
        end
        ST_WRITE_RESP: begin
          if (m_axi_bvalid) begin
            resp_q <= m_axi_bresp;
            state  <= ST_DONE;
          end
        end
        ST_READ: begin
          if (m_axi_arready)
            state <= ST_READ_DATA;
        end
        ST_READ_DATA: begin
          if (m_axi_rvalid) begin
            rdata_q <= m_axi_rdata;
            resp_q  <= m_axi_rresp;
            state   <= ST_DONE;
          end
        end
        ST_DONE: begin
          // Access phase has finished. A new setup drives PENABLE low.
          if (!penable)
            state <= ST_IDLE;
        end
        default: begin
          state <= ST_IDLE;
        end
      endcase
    end
  end

endmodule
