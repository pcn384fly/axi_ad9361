`timescale 1ns / 1ps
module get_dna_port (
    input                 clk     ,
    input                 rst     ,
    output reg [56:00]    dna     ,
    output reg            dna_vld
);

    wire                dna_dout;
    wire                dna_read;
    wire                dna_shift;
    

    reg     [56:0]      dna_reg = 0;
    reg     [6:0]       dna_cnt = 0;


    
   DNA_PORT #(
      .SIM_DNA_VALUE(57'h034C50674704854)  // Specifies a sample 57-bit DNA value for simulation
   )
   DNA_PORT_inst (
      .DOUT(dna_dout),   // 1-bit output: DNA output data.
      .CLK(clk),     // 1-bit input: Clock input.
      .DIN(1'b0),     // 1-bit input: User data input pin.
      .READ(dna_read),   // 1-bit input: Active high load DNA, active low read input.
      .SHIFT(dna_shift)  // 1-bit input: Active high shift enable input.
   );

    always@(posedge clk)
    if(rst)
        dna_cnt <= 0;
    else begin
        if(dna_cnt == 7'd103)
            dna_cnt <= dna_cnt;
        else 
            dna_cnt <= dna_cnt + 1'b1;
    end
    
    
    assign dna_read = dna_cnt == 7'd20;

   // bugfix : 7'd45+7'd57-1, last dna_shift == 1,next_rising_edge_0 dna_dout valid, and next_rising_edge_1 dna_reg sample -- fly_pig
    // assign dna_shift = (dna_cnt >= 7'd45) && (dna_cnt <= (7'd45+7'd57)); //--20250508
    assign dna_shift = (dna_cnt >= 7'd45) && (dna_cnt <= (7'd45+7'd57-1)); 
 
    always @ (posedge clk)
    begin
        if(dna_shift)begin
        dna_reg[56:0] <= {dna_reg[55:0],dna_dout};
        end
    end
    
    always @(posedge clk ) begin
        dna     <= dna_reg;
        dna_vld <= dna_cnt == 7'd103;
    end

//===========================================
// FPGA DEBUG
//===========================================
// `ifdef  FPGA_DEBUG
// (* MARK_DEBUG="true" *)reg   [56:0]       dna_reg_d     ;
// (* MARK_DEBUG="true" *)reg   [6:0]        dna_cnt_d     ;
// (* MARK_DEBUG="true" *)reg                dna_dout_d    ;
// (* MARK_DEBUG="true" *)reg                dna_shift_d   ;

// always @(posedge clk ) begin
//   dna_reg_d   <= dna_reg   ;
//   dna_cnt_d   <= dna_cnt   ;
//   dna_dout_d  <= dna_dout  ;
//   dna_shift_d <= dna_shift ;
// end
// `endif

endmodule