`timescale 1ns / 1ps


module pc_adder(pc_out , pc_next);
input [31:0] pc_out;
output [31:0] pc_next;

assign pc_next = pc_out + 32'd4 ;

endmodule
