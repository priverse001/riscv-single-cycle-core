`timescale 1ns / 1ps


module processor( input clk,
        input rst );
        
//Wires for Program counter 
wire [31:0] pc_plus4;
wire [31:0] pc_next;
wire [31:0] pc_out;
wire [31:0] branch_target;

// Wires for Instr 
wire [31:0] instr;

//Wires for Register File 
wire [31:0] read_data1;
wire [31:0] read_data2;
wire [31:0] write_back_data;

//Wires for Extend Immediate 
wire [31:0] imm_ext;

//Wires for ALU module 
wire [31:0] src_a;
wire [31:0] src_b;
wire [31:0] alu_result;
wire zero_flag;

//Wires for Data Memory 
wire [31:0] read_data;

//Wires for control Unit 
wire reg_write;
wire alu_src;
wire mem_write;
wire mem_read;
wire result_src;
wire pc_src;
wire [3:0] alu_control;
wire [2:0] imm_src;


//Mux for alu input B 
assign src_b = alu_src ? imm_ext : read_data2; 
//Mux for register writing path
assign write_back_data = result_src ? read_data : alu_result;
//Branch Target 
assign branch_target = pc_out + imm_ext; 
//Mux for PC input 
assign pc_next = pc_src ? branch_target : pc_plus4;

//Program Counter Instantiation
pc pc_inst (
    .clk(clk),
    .rst(rst),
    .pc_in(pc_next),
    .pc_out(pc_out)
);

// PC Plus 4 Adder
pc_adder pc_add_inst (
    .pc_out(pc_out),
    .pc_next(pc_plus4)
    );
    // Instruction Memory
instruction_mem #(
    .DEPTH(64*4)
) imem_inst (
    .read_adr(pc_out),
    .instr(instr)
    );
    // Control Unit (Main Decoder + ALU Decoder)
control_unit control_unit_inst (
    .op(instr[6:0]),
    .funct3(instr[14:12]),
    .funct7_5(instr[30]),
    .zero(zero_flag),
    .reg_write(reg_write),
    .imm_src(imm_src),
    .alu_src(alu_src),
    .mem_write(mem_write),
    .mem_read(mem_read),
    .result_src(result_src),
    .pc_src(pc_src),
    .alu_control(alu_control)
);
    // Register File
register_file reg_file_inst (
    .write_en(reg_write),
    .clk(clk),
    .read_reg1(instr[19:15]),
    .read_reg2(instr[24:20]),
    .write_reg(instr[11:7]),
    .write_data(write_back_data),
    .read_data1(read_data1),
    .read_data2(read_data2)
);
    // Immediate Generator
immediate_generator imm_gen_inst (
    .imm_src(imm_src),
    .instr(instr),
    .imm_ext(imm_ext)
);
    // Arithmetic Logic Unit (ALU)
alu alu_inst (
    .A(read_data1),
    .B(src_b),
    .alu_control(alu_control),
    .alu_result(alu_result),
    .zero_flag(zero_flag)
);
    // Data Memory
data_mem #(
    .DEPTH(256)
) dmem_inst (
    .clk(clk),
    .mem_write(mem_write),
    .mem_read(mem_read),
    .adr(alu_result),
    .write_data(read_data2),
    .read_data(read_data)
);

endmodule

