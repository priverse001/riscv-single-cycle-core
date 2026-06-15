`timescale 1ns / 1ps

//  i will use byte adressible memory to keep the structure of both data and inst memory same
module instruction_mem #(
    parameter DEPTH = 4*64 //64 instructions or words ( x4 bccoz byte addressible memory is only 8 bit wide)
    )(read_adr , instr);

input [31:0] read_adr;
output reg [31:0] instr;

reg[7:0] mem_data [0:DEPTH-1]; //memory having 64 32 bits words

initial 
    begin
        $readmemh("mem_data.hex" , mem_data);
   end 
   
   
always @(*)
    begin
        instr = { mem_data[read_adr + 3],
                   mem_data[read_adr + 2],
                   mem_data[read_adr + 1],
                   mem_data[read_adr]}; //little endian format
    end
endmodule
