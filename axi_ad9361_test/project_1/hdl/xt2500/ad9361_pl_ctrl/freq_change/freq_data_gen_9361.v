`timescale 1ns / 1ps
module freq_data_gen_9361 #(
        parameter           DATA_WIDTH  =   24
        )
        (
        input                         rst ,
        input                         cfg_clk,
        input                         freq_change_level ,
        input       [7:0]             freq_code ,
        input                         spi_finish,
        input       [7:0]             spi_read_data,
        output reg                    init_complete,
        output reg                    init_cfg_valid,
        output reg  [DATA_WIDTH-1:0]  init_cfg_data
        );

        localparam            P_WAIT     = 4'd0;
        localparam        P_READ_ROM     = 4'd1;
        localparam          P_DELAY1     = 4'd2;
        localparam          P_DELAY2     = 4'd3;
        localparam           P_CHECK     = 4'd4;  // start spi transfer
        localparam   P_WAIT_SPI_READ     = 4'd5;
        localparam          P_DELAY3     = 4'd6;
        localparam          P_FINISH     = 4'd7;
        
        localparam             DELAY_TIME  = 12'd60; // 6us ok

        reg         [3:0]   c_state;
        
        reg                 rom_en;
        reg         [7:0]   freq_code_latch;
        reg         [9:0]   sel_freq ;
        
        reg                 freq_change_level_dly ;
        reg         [23:0]  cnt_delay;
        reg                 cfg_start;
        reg              delay_finish;
        
        reg         [5:0]   addr;
        wire        [DATA_WIDTH-1:0]  mem_data;

        wire        [DATA_WIDTH-1:0]  mem_data_0;
        wire        [DATA_WIDTH-1:0]  mem_data_1;
        wire        [DATA_WIDTH-1:0]  mem_data_2;
        wire        [DATA_WIDTH-1:0]  mem_data_3;
        wire        [DATA_WIDTH-1:0]  mem_data_4;
        wire        [DATA_WIDTH-1:0]  mem_data_5;
        wire        [DATA_WIDTH-1:0]  mem_data_6;
        wire        [DATA_WIDTH-1:0]  mem_data_7;
        wire        [DATA_WIDTH-1:0]  mem_data_8;
        wire        [DATA_WIDTH-1:0]  mem_data_9;

        assign mem_data = (mem_data_0 & {24{sel_freq[0]}}) | (mem_data_1 & {24{sel_freq[1]}}) | (mem_data_2 & {24{sel_freq[2]}}) | (mem_data_3 & {24{sel_freq[3]}}) | 
                          (mem_data_4 & {24{sel_freq[4]}}) | (mem_data_5 & {24{sel_freq[5]}}) | (mem_data_6 & {24{sel_freq[6]}}) | (mem_data_7 & {24{sel_freq[7]}}) |
                          (mem_data_8 & {24{sel_freq[8]}}) | (mem_data_9 & {24{sel_freq[9]}}) ;

        // spi configure control : SPIREAD, WAIT, WAIT_CALDONE
        wire        check_state_flag;
        reg         check_ok;
        reg         check_done;
        reg   [3:0] bit_pos;
        reg         bit_expect;

        assign check_state_flag = mem_data[DATA_WIDTH-1:DATA_WIDTH-4] == 'h0  ? (mem_data[7:0] == 'hFF ? 0 : 1) : 0;

        always @(posedge cfg_clk ) begin
            freq_change_level_dly <= freq_change_level ;
        end

        always @(posedge cfg_clk ) begin
            if(rst)
                cfg_start <= 1'b0;
            else if(freq_change_level & ~freq_change_level_dly)
                cfg_start <= 1'b1;
            else
                cfg_start <= 1'b0;
        end



        always @(posedge cfg_clk ) begin
            if(rst)
                check_ok <= 1'b0;
            else begin
                if( c_state == P_WAIT_SPI_READ && spi_finish == 1'b1)
                    check_ok <= (spi_read_data[bit_pos] == bit_expect) ? 1 : 0;
                else
                    check_ok <= 1'b0; 
            end
        end

        always @(posedge cfg_clk ) begin
            if(rst)
                check_done <= 1'b0;
            else begin
                check_done <= spi_finish == 1'b1 ? 1 : 0;
            end
        end
    
        //configuration data FSM
        always @ (posedge cfg_clk)
        begin
            if(rst)
                c_state <= P_WAIT;
            else
                case(c_state)
                P_WAIT: 
                    begin
                        if(cfg_start)
                            c_state <= P_READ_ROM;
                        else
                            c_state <= P_WAIT;
                    end
              P_READ_ROM:c_state <= P_DELAY1;
                P_DELAY1:c_state <= P_DELAY2;
                P_DELAY2:c_state <=  P_CHECK;
                 P_CHECK: 
                    begin
                        if(&mem_data)
                            c_state <= P_FINISH;
                        else if(check_state_flag == 1'b1)
                            c_state <= P_WAIT_SPI_READ;
                        else
                            c_state <= P_DELAY3;
                    end
                P_WAIT_SPI_READ:
                    begin
                        if(check_done)
                            c_state <= P_READ_ROM;
                        else
                            c_state <= P_WAIT_SPI_READ;
                    end
                P_DELAY3: // use enough delay to ensure spi configue finish -- fly_pig
                    begin
                        if(spi_finish)
                            c_state <= P_READ_ROM;
                        else
                            c_state <= P_DELAY3;
                    end
                P_FINISH:c_state <= P_WAIT;
                default:c_state <= P_WAIT;
                endcase
        end
        //delay
        always @ (posedge cfg_clk)
        begin
            if(rst)
                begin
                    cnt_delay <= 24'd0;
                 delay_finish <= 1'b0;
                end
            else
            begin
                if(c_state == P_DELAY3)
                    begin
                        if(cnt_delay == DELAY_TIME)
                            delay_finish <= 1'b1;
                        else
                            cnt_delay <= cnt_delay + 1'b1;
                    end
                else
                    begin
                        cnt_delay <= 24'd0;
                        delay_finish <= 1'b0;
                    end
            end
        end
        //read rom en generate
        always @ (posedge cfg_clk)
        begin
            if(rst)
                rom_en <= 1'b0;
            else 
                if(c_state == P_READ_ROM)
                    rom_en <= 1'b1;
                else
                    rom_en <= 1'b0;
        end
        //rom out data check
        always @ (posedge cfg_clk)
        begin
            if(rst)
            begin
                init_cfg_valid <= 1'b0;
                 init_cfg_data <= 'b0;
                       bit_pos <= 'b0;
                    bit_expect <= 'b0;
            end
            else
            begin
                if(c_state == P_CHECK)
                    begin
                        if(&mem_data)
                            init_cfg_valid <= 1'b0;
                        else if(check_state_flag)
                            begin
                                init_cfg_valid <= 1'b1;
                                init_cfg_data <= mem_data;
                                bit_pos <= mem_data[7:4];
                                bit_expect <= mem_data[0];                                
                            end
                        else
                            begin
                                init_cfg_valid <= 1'b1;
                                init_cfg_data  <= mem_data;
                            end    
                    end
                else
                    init_cfg_valid <= 1'b0;
            end
        end
        //read address control
        always @ (posedge cfg_clk)
        begin
            if(rst)
                addr <= 'b0;
            else
                if(c_state == P_CHECK && check_state_flag != 1'b1)           
                    addr <= addr + 1'b1;
                else if(c_state == P_WAIT_SPI_READ) begin
                   if(check_ok)
                        addr <= addr + 1'b1;
                   else
                        addr <= addr;
                end
                else if(c_state == P_WAIT)
                    addr <= 'b0;
                else
                    addr <= addr;
        end
        //init_complete
        always @ (posedge cfg_clk)
        begin
            if(rst)
                init_complete <= 1'b0;
            else
                if(c_state == P_FINISH)
                    init_complete <= 1'b1;
                else if(c_state == P_WAIT)
                    init_complete <= 1'b0;
                else
                    init_complete <= init_complete;
        end
    
    
    // blk_mem_freq_change_9361 u_blk_mem_freq_change_9361 (
    // .clka(cfg_clk),    // input wire clka
    // .ena(rom_en),      // input wire ena
    // .addra(addr),  // input wire [4 : 0] addra
    // .douta(mem_data)  // output wire [23 : 0] douta
    // );

always @(posedge cfg_clk ) begin
    if(rst)
        freq_code_latch <= 8'd00;
    else
        if(freq_change_level)
            freq_code_latch <= freq_code;
        else
            freq_code_latch <= freq_code_latch;
end


always @(posedge cfg_clk ) begin
    if(rst)
        sel_freq <= 10'd0;
    else
        case (freq_code_latch)
            'd00   : sel_freq <= 10'b0000000001;
            'd10   : sel_freq <= 10'b0000000010;
            'd20   : sel_freq <= 10'b0000000100;
            'd30   : sel_freq <= 10'b0000001000;
            'd40   : sel_freq <= 10'b0000010000;
            'd50   : sel_freq <= 10'b0000100000;
            'd60   : sel_freq <= 10'b0001000000;
            'd70   : sel_freq <= 10'b0010000000;
            'd80   : sel_freq <= 10'b0100000000;
            'd90   : sel_freq <= 10'b1000000000;
            default: sel_freq <= 10'b0000000000; // exception ?
        endcase
end

blk_mem_gen_freq_0 u_blk_mem_gen_freq_0 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[0]),      
  .addra(addr),  
  .douta(mem_data_0)  
);

blk_mem_gen_freq_1 u_blk_mem_gen_freq_1 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[1]),      
  .addra(addr),  
  .douta(mem_data_1)  
);

blk_mem_gen_freq_2 u_blk_mem_gen_freq_2 (
  .clka(cfg_clk),   
  .ena(rom_en & sel_freq[2]),      
  .addra(addr),  
  .douta(mem_data_2)  
);

blk_mem_gen_freq_3 u_blk_mem_gen_freq_3 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[3]),     
  .addra(addr),  
  .douta(mem_data_3)  
);

blk_mem_gen_freq_4 u_blk_mem_gen_freq_4 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[4]),      
  .addra(addr),  
  .douta(mem_data_4)  
);

blk_mem_gen_freq_5 u_blk_mem_gen_freq_5 (
  .clka(cfg_clk),   
  .ena(rom_en & sel_freq[5]),      
  .addra(addr),  
  .douta(mem_data_5)  
);

blk_mem_gen_freq_6 u_blk_mem_gen_freq_6 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[6]),     
  .addra(addr),  
  .douta(mem_data_6)  
);

blk_mem_gen_freq_7 u_blk_mem_gen_freq_7 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[7]),     
  .addra(addr),  
  .douta(mem_data_7)  
);

blk_mem_gen_freq_8 u_blk_mem_gen_freq_8 (
  .clka(cfg_clk),    
  .ena(rom_en & sel_freq[8]),     
  .addra(addr),  
  .douta(mem_data_8)  
);

blk_mem_gen_freq_9 u_blk_mem_gen_freq_9 (
  .clka(cfg_clk),   
  .ena(rom_en & sel_freq[9]),     
  .addra(addr),  
  .douta(mem_data_9)  
);


//===========================================
// FPGA DEBUG
//===========================================
// `ifdef  FPGA_DEBUG
// (* MARK_DEBUG="true" *)reg                               rom_en_d ;
// (* MARK_DEBUG="true" *)reg  [7:0]               freq_code_latch_d ;
// (* MARK_DEBUG="true" *)reg  [9:0]                      sel_freq_d ;
// (* MARK_DEBUG="true" *)reg                            cfg_start_d ;
// (* MARK_DEBUG="true" *)reg  [5:0]                          addr_d ;
// (* MARK_DEBUG="true" *)reg  [DATA_WIDTH-1:0]           mem_data_d ;
// (* MARK_DEBUG="true" *)reg                    freq_change_level_d ;
// (* MARK_DEBUG="true" *)reg                           spi_finish_d ;
// (* MARK_DEBUG="true" *)reg  [7:0]                 spi_read_data_d ;
// (* MARK_DEBUG="true" *)reg                        init_complete_d ;

// always @(posedge cfg_clk ) begin
//            rom_en_d <=            rom_en ;
//   freq_code_latch_d <=   freq_code_latch ;
//          sel_freq_d <=          sel_freq ;
//         cfg_start_d <=         cfg_start ;
//              addr_d <=              addr ;
//          mem_data_d <=          mem_data ;
// freq_change_level_d <= freq_change_level ;
//        spi_finish_d <=        spi_finish ;
//     spi_read_data_d <=     spi_read_data ;
//     init_complete_d <=     init_complete ;
// end
// `endif

endmodule