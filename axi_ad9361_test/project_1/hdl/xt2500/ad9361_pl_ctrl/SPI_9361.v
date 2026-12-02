`timescale 1ns / 1ps

module SPI_9361(
	reset                   ,
	clock                   ,
	enable                  ,
	data_in                 ,
	data_out                ,
	sclk                    ,
	sdata                   ,
    csn                     ,
	sdata_in                ,
	finish                
);
 
 
//======================================
//local parameters                     
//======================================
localparam  [5:0]        IDLE      = 'd00         ;
localparam  [5:0]     WR_LOAD      = 'd01         ; // W/Rb
localparam  [5:0]   WR_SAMPLE      = 'd02         ; 
localparam  [5:0]    D14_LOAD      = 'd03         ; // NB2
localparam  [5:0]  D14_SAMPLE      = 'd04         ;
localparam  [5:0]    D13_LOAD      = 'd05         ; // NB1
localparam  [5:0]  D13_SAMPLE      = 'd06         ;
localparam  [5:0]    D12_LOAD      = 'd07         ; // NB0
localparam  [5:0]  D12_SAMPLE      = 'd08         ;
localparam  [5:0]    D11_LOAD      = 'd09         ; // X
localparam  [5:0]  D11_SAMPLE      = 'd10         ;
localparam  [5:0]    D10_LOAD      = 'd11         ; // X
localparam  [5:0]  D10_SAMPLE      = 'd12         ;
localparam  [5:0]    A09_LOAD      = 'd13         ; // A[9:0]
localparam  [5:0]  A09_SAMPLE      = 'd14         ;
localparam  [5:0]    A08_LOAD      = 'd15         ;
localparam  [5:0]  A08_SAMPLE      = 'd16         ;
localparam  [5:0]    A07_LOAD      = 'd17         ;
localparam  [5:0]  A07_SAMPLE      = 'd18         ;
localparam  [5:0]    A06_LOAD      = 'd19         ;
localparam  [5:0]  A06_SAMPLE      = 'd20         ;
localparam  [5:0]    A05_LOAD      = 'd21         ;
localparam  [5:0]  A05_SAMPLE      = 'd22         ;
localparam  [5:0]    A04_LOAD      = 'd23         ;
localparam  [5:0]  A04_SAMPLE      = 'd24         ;
localparam  [5:0]    A03_LOAD      = 'd25         ;
localparam  [5:0]  A03_SAMPLE      = 'd26         ;
localparam  [5:0]    A02_LOAD      = 'd27         ;
localparam  [5:0]  A02_SAMPLE      = 'd28         ;
localparam  [5:0]    A01_LOAD      = 'd29         ;
localparam  [5:0]  A01_SAMPLE      = 'd30         ;
localparam  [5:0]    A00_LOAD      = 'd31         ; // A[9:0]
localparam  [5:0]  A00_SAMPLE      = 'd32         ;
localparam  [5:0]    D07_LOAD      = 'd33         ; // data[7:0]
localparam  [5:0]  D07_SAMPLE      = 'd34         ;
localparam  [5:0]    D06_LOAD      = 'd35         ;
localparam  [5:0]  D06_SAMPLE      = 'd36         ;
localparam  [5:0]    D05_LOAD      = 'd37         ;
localparam  [5:0]  D05_SAMPLE      = 'd38         ;
localparam  [5:0]    D04_LOAD      = 'd39         ;
localparam  [5:0]  D04_SAMPLE      = 'd40         ;
localparam  [5:0]    D03_LOAD      = 'd41         ;
localparam  [5:0]  D03_SAMPLE      = 'd42         ;
localparam  [5:0]    D02_LOAD      = 'd43         ;
localparam  [5:0]  D02_SAMPLE      = 'd44         ;
localparam  [5:0]    D01_LOAD      = 'd45         ;
localparam  [5:0]  D01_SAMPLE      = 'd46         ;
localparam  [5:0]    D00_LOAD      = 'd47         ; // data[7:0]
localparam  [5:0]  D00_SAMPLE      = 'd48         ;
localparam  [5:0]      FINISH      = 'd49         ;
localparam  [5:0]  START_DELAY     = 'd50       ; // csn == 0 delay for sclk
localparam  [5:0]  END_DELAY       = 'd51       ;

//======================================
//port declaration 
//======================================
input  wire            clock         ;
input  wire            reset         ;
input  wire           enable         ;
input  wire [23:0]   data_in         ;

input                 sdata_in       ;


output reg               sclk        ;
output wire             sdata        ;
output reg                csn        ;
output reg             finish        ;
output reg [7:0]     data_out = 'd0  ;


//====================================== 
//reg & wire                      
//======================================  
reg [5:0]        current_state_1         ;
reg [5:0]           next_state_1         ;
reg [23:0]            data_reg_1         ;
reg                       Wn_R_1         ; // 0 for read and 1 for write
reg                      io_en_1         ;
reg                       read_flag      ; // 1: when read state , mosi ouput all 0;
wire                      mosi_1         ;
wire                      miso_1         ;

//IOBUF IOBUF_inst (
//      .O(miso_1),   // 1-bit output: Buffer output
//      .I(mosi_1),   // 1-bit input: Buffer input
//      .IO(sdata_1), // 1-bit inout: Buffer inout (connect directly to top-level port)
//      .T(io_en_1)    // 1-bit input: 3-state enable input
//   );
   
 //----------------another way----------------------
 //assign sdata = io_en ? 1'b z : mosi ;
 //assign miso = io_en ? sdata : 1'b z ;
 //---------------------------------------------------  
  
  
assign  sdata  =  mosi_1   ;
assign  miso_1 =  sdata_in ;                         


assign mosi_1 = csn == 1'b1 || read_flag == 1'b1 ? 1'b0 : data_reg_1[23];

always @( posedge clock)
begin
	if(reset)
        read_flag <= 1'b0;
	else
		begin
			case(current_state_1)
                D07_LOAD, D06_LOAD, D05_LOAD, D04_LOAD, D03_LOAD, D02_LOAD, D01_LOAD, D00_LOAD, D07_SAMPLE, D06_SAMPLE, D05_SAMPLE, D04_SAMPLE, D03_SAMPLE, D02_SAMPLE, D01_SAMPLE, D00_SAMPLE:
                        begin
                            if(Wn_R_1) // write
								read_flag <= 1'b0;
                            else // read
								read_flag <= 1'b1;
                        end
				default: read_flag <= 1'b0 ;         
			endcase	
		end
end

always @( posedge clock)
begin
   data_out <= (current_state_1 == FINISH) ? data_reg_1[7:0] : 8'h00 ;
	// data_out <= (current_state_1 == FINISH) ? 8'h80 : 8'h00 ; // sim_use_only
end


always @( posedge clock ) 
begin
	if(reset)
		current_state_1 <= IDLE ;
	else
		current_state_1 <= next_state_1 ;	
end

always @( *) 
begin
	case(current_state_1)
		
		
		IDLE:
			begin
				if(enable )
					next_state_1 = START_DELAY ;
				else
					next_state_1 = IDLE    ;
			end
        START_DELAY    : next_state_1 =   WR_LOAD       ;  
		   WR_LOAD     : next_state_1 =    WR_SAMPLE    ;
		 WR_SAMPLE     : next_state_1 =     D14_LOAD    ;
		  D14_LOAD     : next_state_1 =   D14_SAMPLE    ;
		D14_SAMPLE     : next_state_1 =     D13_LOAD    ;
		  D13_LOAD     : next_state_1 =   D13_SAMPLE    ;
		D13_SAMPLE     : next_state_1 =     D12_LOAD    ;
		  D12_LOAD     : next_state_1 =   D12_SAMPLE    ;
		D12_SAMPLE     : next_state_1 =     D11_LOAD    ;
		  D11_LOAD     : next_state_1 =   D11_SAMPLE    ;
		D11_SAMPLE     : next_state_1 =     D10_LOAD    ;
		  D10_LOAD     : next_state_1 =   D10_SAMPLE    ;
		D10_SAMPLE     : next_state_1 =     A09_LOAD    ;
		  A09_LOAD     : next_state_1 =   A09_SAMPLE    ;
		A09_SAMPLE     : next_state_1 =     A08_LOAD    ;
		  A08_LOAD     : next_state_1 =   A08_SAMPLE    ;
		A08_SAMPLE     : next_state_1 =     A07_LOAD    ;
		  A07_LOAD     : next_state_1 =   A07_SAMPLE    ;
		A07_SAMPLE     : next_state_1 =     A06_LOAD    ;
		  A06_LOAD     : next_state_1 =   A06_SAMPLE    ;
		A06_SAMPLE     : next_state_1 =     A05_LOAD    ;
		  A05_LOAD     : next_state_1 =   A05_SAMPLE    ;
		A05_SAMPLE     : next_state_1 =     A04_LOAD    ;
		  A04_LOAD     : next_state_1 =   A04_SAMPLE    ;
		A04_SAMPLE     : next_state_1 =     A03_LOAD    ;
		  A03_LOAD     : next_state_1 =   A03_SAMPLE    ;
		A03_SAMPLE     : next_state_1 =     A02_LOAD    ;
		  A02_LOAD     : next_state_1 =   A02_SAMPLE    ;
		A02_SAMPLE     : next_state_1 =     A01_LOAD    ;
		  A01_LOAD     : next_state_1 =   A01_SAMPLE    ;
		A01_SAMPLE     : next_state_1 =     A00_LOAD    ;
		  A00_LOAD     : next_state_1 =   A00_SAMPLE    ;
		A00_SAMPLE     : next_state_1 =     D07_LOAD    ;
		  D07_LOAD     : next_state_1 =   D07_SAMPLE    ;
		D07_SAMPLE     : next_state_1 =     D06_LOAD    ;
		  D06_LOAD     : next_state_1 =   D06_SAMPLE    ;
		D06_SAMPLE     : next_state_1 =     D05_LOAD    ;
		  D05_LOAD     : next_state_1 =   D05_SAMPLE    ;
		D05_SAMPLE     : next_state_1 =     D04_LOAD    ;
		  D04_LOAD     : next_state_1 =   D04_SAMPLE    ;
		D04_SAMPLE     : next_state_1 =     D03_LOAD    ;
		  D03_LOAD     : next_state_1 =   D03_SAMPLE    ;
		D03_SAMPLE     : next_state_1 =     D02_LOAD    ;
		  D02_LOAD     : next_state_1 =   D02_SAMPLE    ;
		D02_SAMPLE     : next_state_1 =     D01_LOAD    ;
		  D01_LOAD     : next_state_1 =   D01_SAMPLE    ;
		D01_SAMPLE     : next_state_1 =     D00_LOAD    ;
		  D00_LOAD     : next_state_1 =   D00_SAMPLE    ;
		D00_SAMPLE     : next_state_1 =       FINISH    ;
		    FINISH     : next_state_1 =         IDLE    ;
		default        : next_state_1 =         IDLE    ;
	endcase
end

//------------------------------data_reg---------------------
always @( posedge clock)
begin
	if(reset)
        data_reg_1 <= 24'h 0;
	else
		begin
			case(current_state_1)
				WR_LOAD: data_reg_1 <= data_in ;
                D14_LOAD, D13_LOAD, D12_LOAD, D11_LOAD, D10_LOAD, A09_LOAD, A08_LOAD, A07_LOAD, A06_LOAD, A05_LOAD, A04_LOAD, A03_LOAD, A02_LOAD, A01_LOAD, A00_LOAD:
                        begin
                            data_reg_1[23:0] <= {data_reg_1[22:0],1'b 0} ;
                        end
                D07_LOAD, D06_LOAD, D05_LOAD, D04_LOAD, D03_LOAD, D02_LOAD, D01_LOAD, D00_LOAD:
                        begin
                            if(Wn_R_1) // write
                                begin
                                    data_reg_1[23:0]  <= {data_reg_1[22:0],1'b 0} ;
                                end
                            else // read
                                begin
                                    data_reg_1 <= data_reg_1 ; 				
                                end
                        end
				D07_SAMPLE, D06_SAMPLE, D05_SAMPLE, D04_SAMPLE, D03_SAMPLE, D02_SAMPLE, D01_SAMPLE, D00_SAMPLE: 	
                        begin
                            if(Wn_R_1) // write
                                data_reg_1 <= data_reg_1 ;
                            else	// read
                                data_reg_1[7:0] <= {data_reg_1[6:0], miso_1};
                        end
				default: data_reg_1 <= data_reg_1 ;         
			endcase	
		end
end

//-------------------------------sclk---------------------
always @( posedge clock)
begin
	if(reset)
		   sclk <= 1'b 0; 
	else
		begin
			case(current_state_1)
				IDLE, START_DELAY:       sclk <= 1'b 0 ;
				default:    sclk <= ~sclk ;
			endcase	
		end
end

//---------------------------- Wn_R------------------
always @( posedge clock)
begin
	if(reset)
		begin
			Wn_R_1        <= 1'b 1;
		end
	else
		begin
			case(current_state_1)
				WR_LOAD: 
					begin
						Wn_R_1    <= data_in[23] ;
					end
				FINISH : 
					begin
						Wn_R_1        <= Wn_R_1        ;
					end
				default:   
					begin
						Wn_R_1        <= Wn_R_1        ;
					end    
			endcase	
		end
end

//----------------------------csn-finish-----------------------------------------
always @( posedge clock)
begin
	if(reset)
		begin
			   csn <= 1'b 1 ;
			finish <= 1'b 0 ;
		end
	else
		begin
			case(current_state_1)
				IDLE: 
					begin
                        finish <= 1'b 0 ;
                           csn <= 1'b 1 ;
					end
				START_DELAY:
					begin
                        finish <= 1'b 0 ;
                           csn <= 1'b 0 ;
					end	
				FINISH:
					begin
                           csn <= 1'b 1 ;  
                        finish <= 1'b 1 ; 
					end
				default: 	
					begin
                           csn <= 1'b 0 ;	
                        finish <= 1'b 0 ;
					end
			endcase
		end
end
endmodule
