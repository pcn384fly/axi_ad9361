`timescale 1ns / 1ps

module gpio_conv #
(
    parameter DATA_WIDTH = 20 
)
(
    output  [DATA_WIDTH-1:0]  o_zynq_gpio   ,
    input   [DATA_WIDTH-1:0]  i_zynq_gpio   ,
    input   [DATA_WIDTH-1:0]  i_zynq_gpio_t ,
    inout   [DATA_WIDTH-1:0]  io_dev_gpio   
);

generate
    genvar k;
    for (k=0; k<= DATA_WIDTH-1; k=k+1)
    begin
        IOBUF u_gpio_iobuf (.I(i_zynq_gpio[k]), .IO(io_dev_gpio[k]), .O(o_zynq_gpio[k]), .T(i_zynq_gpio_t[k]));
    end
endgenerate
    
endmodule

