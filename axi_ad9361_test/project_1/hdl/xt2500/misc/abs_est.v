`timescale 1ns / 1ps

module abs_est #(
     parameter DATA_WIDTH  = 16 ,
     parameter DATA_LENGTH = 8192 
) (
   input                                clk            ,                  
   input                                rst            ,                  
   input                                data_in_valid  ,        
   input                                data_in_last   ,        
   input signed [DATA_WIDTH-1:0]        data_i         ,             
   input signed [DATA_WIDTH-1:0]        data_q         ,             
   output reg   [DATA_WIDTH-1:0]        data_amp       ,
   output                               data_amp_valid ,             
   output                               data_amp_last  ,             
   // new max feature
   output reg [$clog2(DATA_LENGTH)-1:0] max_idx        ,
   output reg [DATA_WIDTH-1:0]          max_value 
);
//=========================================
// 
//=========================================
reg [DATA_WIDTH-1:0]         data_abs_i      ;
reg [DATA_WIDTH-1:0]          data_abs_q      ;
reg [DATA_WIDTH-1:0]         data_abs_max    ;
reg [DATA_WIDTH-1:0]         data_abs_min    ;
reg [2:0]         data_in_valid_dly = 3'b000   ;
reg [2:0]         data_in_last_dly  = 3'b000  ;


//=========================================
// logic
//=========================================
always @(posedge clk)
    if (rst)
       begin
          data_in_valid_dly  <= 'd0;
          data_in_last_dly   <= 'd0;
       end
    else
       begin
          data_in_valid_dly  <= {data_in_valid_dly[1:0],data_in_valid};
          data_in_last_dly  <= {data_in_last_dly[1:0],data_in_last};
       end

always @(posedge clk)
begin
	 // stage1
   data_abs_i  <= data_i[DATA_WIDTH-1] ? ~data_i : data_i ; 
   data_abs_q  <= data_q[DATA_WIDTH-1] ? ~data_q : data_q ; 
   // stage2
   data_abs_max <= data_abs_i >= data_abs_q ? data_abs_i : data_abs_q;
   data_abs_min <= data_abs_i >= data_abs_q ? data_abs_q : data_abs_i;
   // stage3
   data_amp    <= data_abs_max-{{3{data_abs_max[DATA_WIDTH-1]}},data_abs_max[DATA_WIDTH-1:3]} + {data_abs_min[DATA_WIDTH-1],data_abs_min[DATA_WIDTH-1:1]};
end

assign data_amp_valid = data_in_valid_dly[2];
assign data_amp_last = data_in_last_dly[2];

// new max feature
reg [$clog2(DATA_LENGTH)-1:0] counter;
always @(posedge clk ) begin
   if(data_in_valid_dly[2])
      counter <= counter + 1;
   else
      counter <= 'd0;
end

always @(posedge clk ) begin
   if(data_in_valid_dly[2])
      max_value <= max_value > data_amp ? max_value : data_amp;
   else
      max_value <= 'd0;
end

always @(posedge clk ) begin
   if(data_in_valid_dly[2])
      max_idx <= max_value > data_amp ? max_idx : counter;
   else
      max_idx <= 'd0;
end

endmodule  // abs_est.v
