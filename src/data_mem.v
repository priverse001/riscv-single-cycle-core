`timescale 1ns / 1ps

module data_mem #(
    parameter DEPTH = 4*64
    )(
    clk ,
    mem_write,
    mem_read,
    adr,
    write_data,
    read_data);
    
input clk , mem_write , mem_read;
input [31:0] adr , write_data;  //write_data is read signal from the register 
output reg [31:0] read_data;

reg [7:0] mem_data [0 : DEPTH - 1]; // 64 words byte addressible memory

initial
    begin
    $readmemh("data_mem.hex" , mem_data);
    end
    
always @(*)
    begin
        read_data = 32'b0;
        if(mem_read)
        read_data = {mem_data[adr +3] ,
                     mem_data[adr +2],
                     mem_data[adr +1],
                     mem_data[adr]};
    end 

always @(posedge clk)
    begin
        if(mem_write)
        begin
        mem_data[adr+3] <= write_data[31:24];
        mem_data[adr+2] <= write_data[23:16];
        mem_data[adr+1] <= write_data[15:8];
        mem_data[adr] <= write_data[7:0]; 
        end
    end          

endmodule
