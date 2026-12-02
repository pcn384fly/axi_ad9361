//  file name : pn_generate_64x.v
//  project    :
//  author    : Zhou Hong
//  history : created by Zhou Hong at 2024/4/12
//  comments :
 /*
  scramble & descramble
  generator polynomial :x^7+x^4+1
   */
//  Copyrights @ 2024,  Chengdu Ji Wei Technology ,Ltd.All Rights Reserved
//**************************************************************************
module  pn_generate_64x(
                clk,            
                rst,            
                enable,         
                                
                init         ,  
                i_data_valid ,  
                o_data       ,  
                o_data_valid     
);


//=======================================
// Dorts Declaration
//=======================================

input                           clk             ;
input                           rst             ;
input                           enable          ;
input     [6:0]                 init            ;
input                           i_data_valid         ;
output   reg  [63:0]            o_data               ;
output   reg                    o_data_valid         ;

//======================================
//   regs & wires  Declaration
//======================================
reg  [6:0]   D1 ;
reg  [6:0]   D2 ;
reg  [6:0]   D3 ;
reg  [6:0]   D4 ;
reg  [6:0]   D5 ;

reg  [6:0]   D6 ;
reg  [6:0]   D7 ;
reg  [6:0]   D8 ;
reg  [6:0]   D9 ;
reg  [6:0]   D10 ;

reg   enable_d1 ;
wire  start     ;
wire [63:0]  scramble_code ;

//======================================
//   function  Description
//======================================

always @(posedge clk)
  if (rst )
      enable_d1 <= 1'b0 ;
  else
      enable_d1 <= enable;

assign start = enable & ~enable_d1 ;


// generate scramble code
always @(posedge clk)
	if(rst)
		begin
				D1 <= 'd0 ;
				D2 <= 'd0 ;
				D3 <= 'd0 ;
				D4 <= 'd0 ;
				D5 <= 'd0 ;
				D6 <= 'd0 ;
				D7 <= 'd0 ;
				D8 <= 'd0 ;
				D9 <= 'd0 ;
				D10<= 'd0 ;
		end
	else if( enable )
		if (start)
			begin
					D1 <= init ;
					D2[6] <=  init[6]	^ init[4]	^ init[3]^ init[0] ;
					D2[5] <=  init[6]	^ init[5]	^ init[2] ;
					D2[4] <=  init[5]	^ init[4]	^ init[1] ;
					D2[3] <=  init[4]	^ init[3]	^ init[0] ;
					D2[2] <=  init[6]	^ init[2]	;
					D2[1] <=  init[5]	^ init[1]	;
					D2[0] <=  init[4]	^ init[0]	;

					D3[6] <=  init[6]	^ init[5]	^ init[1] ^ init[0] ;
					D3[5] <=  init[6]	^ init[5]	^ init[4] ^ init[3] ^ init[0] ;
					D3[4] <=  init[6]	^ init[5]	^ init[4] ^ init[2] ;
					D3[3] <=  init[5]	^ init[4]	^ init[3] ^ init[1] ;
					D3[2] <=  init[4]	^ init[3]	^ init[2] ^ init[0] ;
					D3[1] <=  init[6]	^ init[2]	^ init[1] ;
					D3[0] <=  init[5]	^ init[1]	^ init[0] ;
					
					D4[6] <=  init[3]	^ init[2]	^ init[1] ;
					D4[5] <=  init[2]	^ init[1]	^ init[0] ;
					D4[4] <=  init[6]	^ init[3]	^ init[1] ^ init[0] ; 
					D4[3] <=  init[6]	^ init[5]	^ init[3] ^ init[2] ^ init[0]	;
					D4[2] <=  init[6]	^ init[5]	^ init[4] ^ init[3] ^ init[2]	^ init[1] ;
					D4[1] <=  init[5]	^ init[4]	^ init[3] ^ init[2] ^ init[1]	^ init[0] ;
					D4[0] <=  init[6]	^ init[4]	^ init[2] ^ init[1] ^ init[0]	;
					
					D5[6] <=  init[6]	^ init[5]	^ init[4] ^ init[3] ^ init[3] ^ init[2] ^ init[1] ^ init[0] ;  
					D5[5] <=  init[6]	^ init[5]	^ init[4] ^ init[2] ^ init[2] ^ init[1] ^ init[0] ;   	       
					D5[4] <=  init[6]	^ init[5]	^ init[4] ^ init[1] ^ init[1] ^ init[0] ;                      
					D5[3] <=  init[6]	^ init[5]	^ init[4] ^ init[0] ;
					D5[2] <=  init[6]	^ init[5]	^ init[4] ;          		                                       
					D5[1] <=  init[5]	^ init[4]	^ init[3] ;                       		                         
					D5[0] <=  init[4]	^ init[3]	^ init[2] ;  
					
					D6[6] <=  init[6]	^ init[5]	^  init[0] ;  
					D6[5] <=  init[6]	^ init[5]	^ init[4] ^ init[3]  ;   	       
					D6[4] <=  init[5]	^ init[4] ^ init[3] ^ init[2] ;                      
					D6[3] <=  init[6]	^ init[5]	^ init[4] ^ init[0] ;
					D6[2] <=  init[3]	^ init[2]	^ init[1] ^ init[0];          		                                       
					D6[1] <=  init[5]	^ init[4]	^ init[3] ;                       		                         
					D6[0] <=  init[6]	^ init[5]	^ init[2] ^ init[3]	^ init[2]	^ init[1] ^ init[0];      
					
					D7[6] <=  init[5]	^ init[3]	^ init[2] ;        
					D7[5] <=  init[4]	^ init[2]	^ init[1] ;   	             
					D7[4] <=  init[3]	^ init[1]	^ init[0];                            
					D7[3] <=  init[6]	^ init[3]	^ init[2] ^ init[0] ;                                                
					D7[2] <=  init[6]	^ init[5]	^ init[3]^ init[2] ^ init[1];          		                                             
					D7[1] <=  init[5]	^ init[4]	^ init[2] ^ init[1] ^ init[0];                       		                               
					D7[0] <=  init[6]	^ init[4]	^ init[1] ^ init[0];          
					
					
					D8[6] <=  init[5]	^ init[4]	^ init[3] ^ init[0] ;                   
          D8[5] <=  init[6]	^ init[4]	^ init[2] ;   	                
          D8[4] <=  init[5]	^ init[3]	^ init[1] ;                      
          D8[3] <=  init[4]	^ init[2]	^ init[0] ;           
          D8[2] <=  init[6]	^ init[1]	;  
          D8[1] <=  init[5]	^ init[0]	;  
          D8[0] <=  init[6]	^ init[4]	^ init[3] ;    
          
          D9[6] <=  init[6]	^ init[4]	^ init[3] ^ init[2]  ^ init[1] ;
          D9[5] <=  init[5]	^ init[3]	^ init[2] ^ init[1]  ^ init[0] ; 
          D9[4] <=  init[6]	^ init[4]	^ init[3] ^ init[2]  ^ init[1] ^ init[0] ; 
          D9[3] <=  init[6]	^ init[5]	^ init[2] ^ init[1]  ^ init[0] ;
          D9[2] <=  init[6]	^ init[5]	^ init[4] ^ init[3]  ^ init[1] ^ init[0] ; 
          D9[1] <=  init[6]	^ init[5]	^ init[4] ^ init[2]  ^ init[0] ;
          D9[0] <=  init[6]	^ init[5]	^ init[4] ^ init[1]  ; 

          D10[6] <=  init[4]	^ init[2]	;           
          D10[5] <=  init[3]	^ init[1]	;  
          D10[4] <=  init[2]	^ init[0]	;  
          D10[3] <=  init[6]	^ init[3]	^ init[1] ;              
          D10[2] <=  init[5]	^ init[2]	^ init[0] ;                                          
					D10[1] <=  init[6]	^ init[4]	^ init[3] ^ init[1]  ;              
					D10[0] <=  init[5]	^ init[3]	^ init[2] ^ init[0]  ;  
					                                        		                         
			end
		else if (i_data_valid)
			begin
					D1[6]  <=  D1[5] ^ D1[3]	;
					D1[5]  <=  D1[4] ^ D1[2]	;
					D1[4]  <=  D1[3] ^ D1[1]	;
					D1[3]  <=  D1[2] ^ D1[0]	;
					D1[2]  <=  D1[6] ^ D1[3]	^ D1[1]	;
					D1[1]  <=  D1[5] ^ D1[2]	^ D1[0]	;
					D1[0]  <=  D1[6] ^ D1[4]	^ D1[3] ^ D1[1];

					D2[6]  <=  D2[5] ^ D2[3]	;                
					D2[5]  <=  D2[4] ^ D2[2]	;                
					D2[4]  <=  D2[3] ^ D2[1]	;                
					D2[3]  <=  D2[2] ^ D2[0]	;                
					D2[2]  <=  D2[6] ^ D2[3]	^ D2[1]	;        
					D2[1]  <=  D2[5] ^ D2[2]	^ D2[0]	;        
					D2[0]  <=  D2[6] ^ D2[4]	^ D2[3] ^ D2[1]; 

					D3[6]  <=  D3[5] ^ D3[3]	;                
					D3[5]  <=  D3[4] ^ D3[2]	;                
					D3[4]  <=  D3[3] ^ D3[1]	;                
					D3[3]  <=  D3[2] ^ D3[0]	;                
					D3[2]  <=  D3[6] ^ D3[3]	^ D3[1]	;        
					D3[1]  <=  D3[5] ^ D3[2]	^ D3[0]	;        
					D3[0]  <=  D3[6] ^ D3[4]	^ D3[3] ^ D3[1]; 
					
					D4[6]  <=  D4[5] ^ D4[3]	;                    
          D4[5]  <=  D4[4] ^ D4[2]	;                    
          D4[4]  <=  D4[3] ^ D4[1]	;                    
          D4[3]  <=  D4[2] ^ D4[0]	;                    
          D4[2]  <=  D4[6] ^ D4[3]	^ D4[1]	;            
          D4[1]  <=  D4[5] ^ D4[2]	^ D4[0]	;            
          D4[0]  <=  D4[6] ^ D4[4]	^ D4[3] ^ D4[1];     

          D5[6]  <=  D5[5] ^ D5[3]	;                    
          D5[5]  <=  D5[4] ^ D5[2]	;                    
          D5[4]  <=  D5[3] ^ D5[1]	;                    
          D5[3]  <=  D5[2] ^ D5[0]	;                    
          D5[2]  <=  D5[6] ^ D5[3]	^ D5[1]	;            
          D5[1]  <=  D5[5] ^ D5[2]	^ D5[0]	;            
          D5[0]  <=  D5[6] ^ D5[4]	^ D5[3] ^ D5[1];     

					D6[6]  <=  D6[5] ^ D6[3]	;                     
					D6[5]  <=  D6[4] ^ D6[2]	;                     
					D6[4]  <=  D6[3] ^ D6[1]	;                     
					D6[3]  <=  D6[2] ^ D6[0]	;                     
					D6[2]  <=  D6[6] ^ D6[3]	^ D6[1]	;             
					D6[1]  <=  D6[5] ^ D6[2]	^ D6[0]	;             
					D6[0]  <=  D6[6] ^ D6[4]	^ D6[3] ^ D6[1];      
                                                          
					D7[6]  <=  D7[5] ^ D7[3]	;                     
					D7[5]  <=  D7[4] ^ D7[2]	;                     
					D7[4]  <=  D7[3] ^ D7[1]	;                     
					D7[3]  <=  D7[2] ^ D7[0]	;                     
					D7[2]  <=  D7[6] ^ D7[3]	^ D7[1]	;             
					D7[1]  <=  D7[5] ^ D7[2]	^ D7[0]	;             
					D7[0]  <=  D7[6] ^ D7[4]	^ D7[3] ^ D7[1];      
                                                          
					D8[6]  <=  D8[5] ^ D8[3]	;                     
					D8[5]  <=  D8[4] ^ D8[2]	;                     
					D8[4]  <=  D8[3] ^ D8[1]	;                     
					D8[3]  <=  D8[2] ^ D8[0]	;                     
					D8[2]  <=  D8[6] ^ D8[3]	^ D8[1]	;             
					D8[1]  <=  D8[5] ^ D8[2]	^ D8[0]	;             
					D8[0]  <=  D8[6] ^ D8[4]	^ D8[3] ^ D8[1];      
					                                                
					D9[6]  <=  D9[5] ^ D9[3]	;                     
          D9[5]  <=  D9[4] ^ D9[2]	;                     
          D9[4]  <=  D9[3] ^ D9[1]	;                     
          D9[3]  <=  D9[2] ^ D9[0]	;                     
          D9[2]  <=  D9[6] ^ D9[3]	^ D9[1]	;             
          D9[1]  <=  D9[5] ^ D9[2]	^ D9[0]	;             
          D9[0]  <=  D9[6] ^ D9[4]	^ D9[3] ^ D9[1];      
                                                          
          D10[6]  <=  D10[5] ^ D10[3]	;                     
          D10[5]  <=  D10[4] ^ D10[2]	;                     
          D10[4]  <=  D10[3] ^ D10[1]	;                     
          D10[3]  <=  D10[2] ^ D10[0]	;                     
          D10[2]  <=  D10[6] ^ D10[3]	^ D10[1]	;             
          D10[1]  <=  D10[5] ^ D10[2]	^ D10[0]	;             
          D10[0]  <=  D10[6] ^ D10[4]	^ D10[3] ^ D10[1];      
			end
		else
			begin
					D1  <= D1 ;
					D2  <= D2 ;
					D3  <= D3 ;
			  	D4  <= D4 ;
					D5  <= D5 ;
					D6  <= D6 ;
					D7  <= D7 ;
					D8  <= D8 ;
			  	D9  <= D9 ;
					D10 <= D10;
	    end
	else
		begin
				D1  <= 'd0 ;
				D2  <= 'd0 ;
				D3  <= 'd0 ;
				D4  <= 'd0 ;
				D5  <= 'd0 ;   
				D6  <= 'd0 ;   
				D7  <= 'd0 ;   
				D8  <= 'd0 ;   
				D9  <= 'd0 ;   
				D10 <= 'd0 ;   
		end

  assign  scramble_code = {D1[0], D1[1], D1[2], D1[3], D1[4], D1[5], D1[6], 
                           D2[0], D2[1], D2[2], D2[3], D2[4], D2[5], D2[6], 
                           D3[0], D3[1], D3[2], D3[3], D3[4], D3[5], D3[6], 
                           D4[0], D4[1], D4[2], D4[3], D4[4], D4[5], D4[6], 
                           D5[0], D5[1], D5[2], D5[3], D5[4], D5[5], D5[6], 
                           D6[0], D6[1], D6[2], D6[3], D6[4], D6[5], D6[6], 
                           D7[0], D7[1], D7[2], D7[3], D7[4], D7[5], D7[6], 
                           D8[0], D8[1], D8[2], D8[3], D8[4], D8[5], D8[6], 
                           D9[0], D9[1], D9[2], D9[3], D9[4], D9[5], D9[6], 
                           D10[0] } ;
                           

//scramble or descramble
always @ (posedge clk )
  if(rst )
    begin
       o_data <='d0 ;
       o_data_valid <= 1'b0 ;
    end
  else if(i_data_valid)
    begin
	    	o_data <= scramble_code ;
	    	o_data_valid <= 1'b1 ;
    end
  else
      begin
        o_data <='d0 ;
        o_data_valid <= 1'b0 ;
      end


endmodule
