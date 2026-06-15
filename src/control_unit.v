`timescale 1ns / 1ps


module control_unit(
    input [6:0] op,             // opcode from instruction[6:0]
    input [2:0] funct3,         // funct3 from instruction[14:12]
    input funct7_5,             // funct7[5] from instruction[30]
    input zero,                 // zero flag from ALU
    
    output reg_write,           // to Register File
    output [2:0] imm_src,       // to Immediate Generator
    output alu_src,             // to ALU MUX
    output mem_write,           // to Data Memory
    output mem_read,            // to Data Memory
    output result_src,          // to Write-back MUX
    output pc_src,              // to PC MUX (decides if we branch)
    output [3:0] alu_control    // to ALU
);

wire [1:0] alu_op;
wire branch;


 main_decoder md (
        .opcode(op),            
        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .result_src(result_src),
        .branch(branch),
        .alu_op(alu_op)
    );

    alu_decoder ad (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_5(funct7_5),
        .op5(op[5]),           
        .alu_control(alu_control)
    );
    
     assign pc_src = branch & zero;

endmodule

module main_decoder(
    opcode , 
    reg_write,
    imm_src,
    alu_src,
    mem_write,
    mem_read,
    result_src,
    branch,
    alu_op);
    
input [6:0] opcode; //7bit opcode 
output reg reg_write , alu_src , mem_write , mem_read , result_src , branch ;
output reg [2:0] imm_src;
output reg [1:0] alu_op;

always @(*)
    begin
        reg_write = 0;
        imm_src = 3'b000;
        alu_src = 0; // 1 means use imm ( reg vs imm)
        mem_write = 0;
        mem_read = 0;
        result_src = 0; // 0 means use alu result (alu vs memory)
        branch = 0;
        alu_op = 2'b00; 
        
    case(opcode)
    7'b0000011 : //load word
        begin
        reg_write = 1;
        imm_src = 3'b000;
        alu_src = 1; // 1 means use imm ( reg vs imm)
        mem_write = 0;
        mem_read = 1;
        result_src = 1; // 0 means use alu result (alu vs memory)
        branch = 0;
        alu_op = 2'b00;
        end 
        
    7'b0100011 : //store word
        begin
        reg_write = 0;
        imm_src = 3'b001;
        alu_src = 1; // 1 means use imm ( reg vs imm)
        mem_write = 1;
        mem_read = 0;
        result_src = 1'bx; // 0 means use alu result (alu vs memory)
        branch = 0;
        alu_op = 2'b00;
        end 
       
    7'b0110011 : //R-Type instr
        begin
        reg_write = 1;
        imm_src = 3'bxxx;
        alu_src =0; // 0 means use imm ( reg vs imm)
        mem_write = 0;
        mem_read = 0;
        result_src = 0; // 0 means use alu result (alu vs memory)
        branch = 0;
        alu_op = 2'b10;
        end 
        
    7'b0010011: //I-type instr
        begin
        reg_write = 1;
        imm_src = 3'b000;
        alu_src = 1; // 1 means use imm ( reg vs imm)
        mem_write = 0;
        mem_read = 0;
        result_src = 0; // 0 means use alu result (alu vs memory)
        branch = 0;
        alu_op = 2'b10;
        end 
        
    7'b1100011: //Branch Equal
        begin
        reg_write = 0;
        imm_src = 3'b010;
        alu_src = 0; // 0 means use reg ( reg vs imm)
        mem_write = 0;
        mem_read = 0;
        result_src = 1'bx; // 0 means use alu result (alu vs memory)
        branch = 1;
        alu_op = 2'b01;
        end 
    endcase
    
    end
    
    endmodule
    


module alu_decoder(
    alu_op,
    funct3,
    funct7_5,
    op5,
    alu_control);
    
input [1:0] alu_op;
input [2:0] funct3;
input funct7_5; //funct7[5]
input op5; //opcode[5]
output reg [3:0] alu_control;

always @(*)
    begin
    case(alu_op)
    2'b00 : alu_control = 4'b0010; //add for lw and sw 
    2'b01 : alu_control = 4'b0110; //sub for beq 
    2'b10 : // R and I type instr
        begin
        case(funct3)
        3'b000 : 
            alu_control = (funct7_5 == 1'b1 && op5 == 1'b1) ? 4'b0110 : 4'b0010; //funct7_5 = 1 for sub(r-type) and 0 for add/addi
        3'b001 : alu_control = 4'b0100;        
        3'b010 : alu_control = 4'b0111;
        3'b011 : alu_control = 4'b1000;
        3'b100 : alu_control = 4'b0011;
        3'b101 : alu_control = (funct7_5 == 1'b1) ? 4'b1001 : 4'b0101;
        3'b110 : alu_control = 4'b0001; 
        3'b111 : alu_control = 4'b0000;
        default : alu_control = 4'b0010; //using add as default operation 
        endcase
        end
     default : alu_control = 4'b0010; // usinng add for deafult 
     endcase
     end 
endmodule
     
        
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
