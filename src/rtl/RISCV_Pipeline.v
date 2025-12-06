module RISCV_Pipeline(
		// control interface
		clk            , 
		rst_n          ,	
		ICACHE_ren     ,
		ICACHE_wen     ,
		ICACHE_addr    ,
		ICACHE_wdata   ,
		ICACHE_stall   ,
		ICACHE_rdata   ,
		DCACHE_ren     ,
		DCACHE_wen     ,
		DCACHE_addr    ,
		DCACHE_wdata   ,
		DCACHE_stall   ,
		DCACHE_rdata   ,
		PC
	);
//========================================================== parameter definition ==============================================================
parameter NOP = 32'h13;
parameter ALU_ADD = 4'd0;
parameter ALU_SUB = 4'd1;
parameter ALU_AND = 4'd2;
parameter ALU_BEQ = 4'd3;
parameter ALU_BNE = 4'd4;
parameter ALU_MUL = 4'd5;
parameter ALU_OR  = 4'd6;
parameter ALU_SLL = 4'd7;
parameter ALU_SLT = 4'd8;
parameter ALU_SRA = 4'd9;
parameter ALU_SRL = 4'd10;
parameter ALU_XOR = 4'd11;
parameter FROM_ALU = 2'd0;
parameter FROM_MEM = 2'd1;
parameter FROM_PC4 = 2'd2;
//========================================================== input/output definition ==========================================================

input clk;
input rst_n;

output reg      ICACHE_ren;
output          ICACHE_wen;
output [29:0]   ICACHE_addr;
output [31:0]   ICACHE_wdata;
input           ICACHE_stall;
input [31:0]    ICACHE_rdata;

output          DCACHE_ren;
output          DCACHE_wen;
output [29:0]   DCACHE_addr;
output [31:0]   DCACHE_wdata;
input           DCACHE_stall;
input [31:0]    DCACHE_rdata;

output	[31:0]	PC;

assign ICACHE_wdata = 32'b0;
assign ICACHE_addr = PC[31:2];
assign ICACHE_wen = PC[1];
// assign ICACHE_wen = 1'b0;
// assign ICACHE_ren = 1'b1;
//============================================================== wire/reg definition ==============================================================
wire [31:0] ICACHE_rdata_correct, DCACHE_rdata_correct;
assign ICACHE_rdata_correct = ICACHE_rdata;//{ICACHE_rdata[ 7: 0],ICACHE_rdata[15: 8],ICACHE_rdata[23:16],ICACHE_rdata[31:24]};
assign DCACHE_rdata_correct = {DCACHE_rdata[ 7: 0],DCACHE_rdata[15: 8],DCACHE_rdata[23:16],DCACHE_rdata[31:24]};

wire is_rvc;
assign is_rvc = (ICACHE_rdata_correct[1:0] == 2'b11) ? 1'd0 : 1'd1;

wire [31:0] ID_EX_wire_PC_add_imme;

reg [3:0] 	pipe_ready, pipe_ready_nxt;

reg [31:0] PC, PC_nxt;
wire [31:0] PC_add4or2;
wire [31:0] Reg_file_busW;

reg [31:0] 	IF_ID_instruction, IF_ID_instruction_nxt;
reg [31:0]	IF_ID_PC, IF_ID_PC_nxt;
wire IF_ID_is_rvc;

wire [4:0]	rs1, rs2, rd;
wire [6:0]	opcode;
wire [2:0]	func3;
wire [6:0]  func7;

wire [31:0]	imme;
//wire [4:0]	shamt;

wire [31:0] data1, data2;
wire [31:0] data1_dhz, data2_dhz;
wire load_hazard_stall;

reg [31:0]	ID_EX_data1, ID_EX_data1_nxt;
reg	[31:0]	ID_EX_data2, ID_EX_data2_nxt;
reg [31:0] 	ID_EX_imme, ID_EX_imme_nxt;
reg [31:0]	ID_EX_PC, ID_EX_PC_nxt;
reg [4:0]	ID_EX_rd, ID_EX_rd_nxt;
reg	ID_EX_memWrite, ID_EX_memWrite_nxt;
reg	ID_EX_memRead, ID_EX_memRead_nxt;
wire memWrite, memRead;
reg ID_EX_write_reg, ID_EX_write_reg_nxt;
wire write_reg;
reg [1:0]	ID_EX_w_path, ID_EX_w_path_nxt;
wire [1:0] w_path;
reg [1:0] ID_EX_jump, ID_EX_jump_nxt; 
wire [1:0] jump;
wire [1:0] early_jump; // for jal operation
wire [1:0] early_jump_rvc;
wire [31:0] early_imme, early_imme_rvc;

reg ID_EX_branch, ID_EX_branch_nxt;
wire branch;
reg ID_EX_aluSrc, ID_EX_aluSrc_nxt; 
wire aluSrc;
reg [3:0] ID_EX_alu_op, ID_EX_alu_op_nxt; 
wire [3:0] alu_op;

reg ID_EX_is_rvc, ID_EX_is_rvc_nxt;

wire signed [31:0] alu_in_1, alu_in_2;
wire signed [31:0] alu_out;
wire signed	[31:0] dadda_result;

wire [31:0]	PC_add_imme;
wire [31:0] EX_PC_add4;

reg	[31:0] 	EX_MEM_PC_add_imme, EX_MEM_PC_add_imme_nxt;
reg [31:0]	EX_MEM_alu_out, EX_MEM_alu_out_nxt;
reg EX_MEM_write_reg, EX_MEM_write_reg_nxt;
// reg [31:0]	EX_MEM_data1, EX_MEM_data1_nxt;
reg	[31:0]	EX_MEM_data2, EX_MEM_data2_nxt;
reg	EX_MEM_memWrite, EX_MEM_memWrite_nxt;
reg	EX_MEM_memRead, EX_MEM_memRead_nxt;
reg EX_MEM_branch, EX_MEM_branch_nxt;
reg [4:0]	EX_MEM_rd, EX_MEM_rd_nxt;
reg [1:0]	EX_MEM_w_path, EX_MEM_w_path_nxt;
reg [31:0]	EX_MEM_PC4, EX_MEM_PC4_nxt;

reg MEM_WB_write_reg, MEM_WB_write_reg_nxt;
reg [31:0]	MEM_WB_alu_out, MEM_WB_alu_out_nxt;
reg [4:0]	MEM_WB_rd, MEM_WB_rd_nxt;
reg [1:0]	MEM_WB_w_path, MEM_WB_w_path_nxt;
reg [31:0]	MEM_WB_PC4, MEM_WB_PC4_nxt;
reg [31:0] 	MEM_WB_mem, MEM_WB_mem_nxt;

//============================================================== Submodule definition ==============================================================
Register_file Reg_0(	
    .clk  (clk),
    .RST_N(rst_n),
    .WEN  (!DCACHE_stall && MEM_WB_write_reg),
    .RW   (MEM_WB_rd),
    .busW (Reg_file_busW),
    .RX   (rs1),
    .RY   (rs2),
    .busX (data1),
    .busY (data2)
);

Dadda multiplier0(
	.i_1(alu_in_1),
	.i_2(alu_in_2),
	.o_result(dadda_result)
);
//============================================================= PC =============================================================

assign PC_add4or2 = PC + ((is_rvc) ? 32'd2 : 32'd4);
// assign PC_add4or2 = PC + 32'd4;
assign PC_add_imme = PC + ((is_rvc) ? early_imme_rvc : early_imme);
assign early_jump = ICACHE_rdata_correct[3:2];
assign early_jump_rvc = ICACHE_rdata_correct[14:13];
assign early_imme = {{12{ICACHE_rdata_correct[31]}}, ICACHE_rdata_correct[19:12], ICACHE_rdata_correct[20], ICACHE_rdata_correct[30:21], 1'b0};
assign early_imme_rvc = {{21{ICACHE_rdata_correct[12]}}, ICACHE_rdata_correct[8], ICACHE_rdata_correct[10:9], ICACHE_rdata_correct[6], ICACHE_rdata_correct[7], ICACHE_rdata_correct[2], ICACHE_rdata_correct[11], ICACHE_rdata_correct[5:3], 1'b0};
//============================================================= wire assignment (ID) =============================================================
assign IF_ID_is_rvc = (IF_ID_instruction[1:0] == 2'b11) ? 1'd0 : 1'd1;

assign rs1 = 	(IF_ID_is_rvc) ? 
					(IF_ID_instruction[14] == 1'b1) ?
						{2'd01,IF_ID_instruction[9:7]}
					:(IF_ID_instruction[15:13] == 3'b100 && IF_ID_instruction[1:0] == 2'b01) ?
						{2'd01,IF_ID_instruction[9:7]}
					:(IF_ID_instruction[15:12] == 4'b1000 && IF_ID_instruction[6:0] != 7'b0000010) ?
						5'd0
					:IF_ID_instruction[11:7]
				: IF_ID_instruction[19:15];
assign rs2 = 	(IF_ID_is_rvc) ?  
					(IF_ID_instruction[6:0] == 7'b0000010) ?
						5'd0
					:(IF_ID_instruction[1:0] == 2'b01) ?
						5'd0
					:(IF_ID_instruction[1:0] == 2'b00) ? // c.sw & c.lw, rs2 is dontcare in lw
						{2'd01,IF_ID_instruction[4:2]}
					:IF_ID_instruction[6:2]
				: IF_ID_instruction[24:20];
assign rd = 	(IF_ID_is_rvc) ?  
					(IF_ID_instruction[1:0] == 2'b00) ? // c.sw & c.lw, rd is dontcare in lw
						{2'd01,IF_ID_instruction[4:2]}
					:(IF_ID_instruction[15:13] == 3'b100 && IF_ID_instruction[1:0] == 2'b01) ? // c.andi, c.srli, s.srai
						{2'd01,IF_ID_instruction[9:7]}
					:(IF_ID_instruction[1:0] == 2'b10)?
						(IF_ID_instruction[6:2] == 5'd0) ?
							{4'd0, IF_ID_instruction[12]} // c.jr : x0, c.jalr : x1
						:{2'd01,IF_ID_instruction[11:7]}
					:(IF_ID_instruction[15:13] == 3'b101) ?
						5'd0
					:(IF_ID_instruction[15:13] == 3'b001) ?
						5'd1
					:IF_ID_instruction[11: 7]
				: IF_ID_instruction[11: 7];
assign opcode = (IF_ID_is_rvc) ?  
					(IF_ID_instruction[1:0] == 2'b10) ? 
						(IF_ID_instruction[6:2] == 5'd0) ? // jalr
							7'b1100111
						:(IF_ID_instruction[15:13] == 3'd0) ? // slli
							7'b0010011
						:7'b0110011 // add
					:(IF_ID_instruction[1:0] == 2'b00) ? 
						(IF_ID_instruction[15] == 1'd0) ? 
							7'b0000011 // lw
						:7'b0100011 //sw
					:(IF_ID_instruction[14] == 1'd0) ? 
						(IF_ID_instruction[13] == 1'd1) ? 
							7'b1101111 // jal
						: 7'b0010011 // other I types
					:7'b1100011 // bne, beq
				: IF_ID_instruction[ 6: 0];
assign func3 = 	(IF_ID_is_rvc) ?  
					(IF_ID_instruction[1:0] == 2'b00) ? 
						3'b010  //lw, sw
					:(IF_ID_instruction[15:13] == 3'b100 && IF_ID_instruction[1:0] == 2'b01) ? 
						(IF_ID_instruction[11] == 1'd0) ?
							3'b101 // srai, srli
						: 3'b111 // andi
					:(IF_ID_instruction[15:13] == 3'b000 && IF_ID_instruction[1:0] == 2'b10) ? 
						3'b001 // slli
					:(IF_ID_instruction[15:13] == 3'b111 && IF_ID_instruction[1:0] == 2'b01) ? 
						3'b001 // bnez
					:3'b000 // beq, add, addi, jalr, jal
				: IF_ID_instruction[14:12];
assign func7 = 	(IF_ID_is_rvc) ?  
					(IF_ID_instruction[15:13] == 3'b100 && IF_ID_instruction[11:10] == 2'b01 && IF_ID_instruction[1:0] == 2'b01) ? 
						7'b0100000
					:7'b0000000
				: IF_ID_instruction[31:25];
//assign shamt = 	IF_ID_instruction[24:20];
assign imme = 	(IF_ID_is_rvc) ?  // if is rvc
					(IF_ID_instruction[1:0] == 2'b00) ? // lw sw
						{25'd0, IF_ID_instruction[5], IF_ID_instruction[12:10], IF_ID_instruction[6], 2'd0}
					:(IF_ID_instruction[1:0] == 2'b10) ? 
						(IF_ID_instruction[15:13] == 3'b100) ? //add, jalr
							32'd0 
						:{26'd0, IF_ID_instruction[12], IF_ID_instruction[6:2]} //slli
					:(IF_ID_instruction[14:13] == 2'b01) ? // jal
						{{21{IF_ID_instruction[12]}}, IF_ID_instruction[8], IF_ID_instruction[10:9], IF_ID_instruction[6], IF_ID_instruction[7], IF_ID_instruction[2], IF_ID_instruction[11], IF_ID_instruction[5:3], 1'b0}
					:(IF_ID_instruction[15:14] == 2'b11) ?  // beq, bne
						{{24{IF_ID_instruction[12]}}, IF_ID_instruction[6:5], IF_ID_instruction[2], IF_ID_instruction[11:10], IF_ID_instruction[4:3], 1'b0}
					:(IF_ID_instruction[15:13] == 3'b100 && IF_ID_instruction[11] == 1'b0 && IF_ID_instruction[1:0] == 2'b01) ?  
						{26'd0, IF_ID_instruction[12], IF_ID_instruction[6:2]}
					:{{26{IF_ID_instruction[12]}}, IF_ID_instruction[12], IF_ID_instruction[6:2]}
					// :(IF_ID_instruction[15:13] == 2'b100 && IF_ID_instruction[11:10] == 2'b10) ? 
					// 	{{26{IF_ID_instruction[12]}}, IF_ID_instruction[12], IF_ID_instruction[6:2]}
					// :{{26{IF_ID_instruction[12]}}, IF_ID_instruction[12], IF_ID_instruction[6:2]}
				:  // else : (if not rvc)
					//(opcode == 7'b0110011) ? 32'd0 :
					(opcode == 7'b0010011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:20]} : // I type
					(opcode == 7'b1100111) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:20]} : // jalr
					(opcode == 7'b1101111) ? {{12{IF_ID_instruction[31]}}, IF_ID_instruction[19:12], IF_ID_instruction[20], IF_ID_instruction[30:21], 1'b0} : //jal
					(opcode == 7'b1100011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[7], IF_ID_instruction[30:25], IF_ID_instruction[11:8], 1'b0} : // SB type
					(opcode == 7'b0000011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:20]} : //lw
					(opcode == 7'b0100011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:25], IF_ID_instruction[11: 7]} : //sw
					32'd0;

//  Control **********************************
assign aluSrc = (opcode == 7'b0110011 || opcode == 7'b1100011) ? 1'b1 : 1'b0;
assign alu_op = (opcode == 7'b0110011) ? 
					(func7[5] == 1'b1) ?
						ALU_SUB
					: (func7[0] == 1'b1) ?
						ALU_MUL
					: (func3 == 3'b000) ?
						ALU_ADD
					: (func3 == 3'b111) ?
						ALU_AND
					: (func3 == 3'b110) ?
						ALU_OR
					: (func3 == 3'b100) ?
						ALU_XOR
					: (func3 == 3'b010) ?
						ALU_SLT
					: ALU_ADD
				: (opcode == 7'b0010011) ?
					(func3 == 3'b000) ?
						ALU_ADD
					: (func3 == 3'b111) ?
						ALU_AND
					: (func3 == 3'b110) ?
						ALU_OR
					: (func3 == 3'b100) ?
						ALU_XOR
					: (func3 == 3'b010) ?
						ALU_SLT
					: (func3 == 3'b001) ?
						ALU_SLL
					: (func3 == 3'b101) ?
						(func7[5] == 1'b1) ?
							ALU_SRA
						: ALU_SRL
					: ALU_ADD
				: (opcode == 7'b1100011) ?
					(func3[0] == 1'b1) ?
						ALU_BNE
					:ALU_BEQ
				: ALU_ADD;
assign branch = (opcode == 7'b1100011) ? 1'b1 : 1'b0;
assign memWrite = (opcode == 7'b0100011) ? 1'b1 : 1'b0;
assign memRead  = (opcode == 7'b0000011) ? 1'b1 : 1'b0;
assign write_reg = (opcode == 7'b1100011 || opcode == 7'b0100011) ? 1'b0 : 1'b1;
assign w_path = (opcode == 7'b0000011) ? 
					FROM_MEM
				: (opcode[6:5] == 2'b11) ? 
					FROM_PC4
				: FROM_ALU;
assign jump = opcode[3:2];
//  Control End ******************************

// assign rs1 = 	IF_ID_instruction[19:15];
// assign rs2 = 	IF_ID_instruction[24:20];
// assign rd = 	IF_ID_instruction[11: 7];
// assign opcode = IF_ID_instruction[ 6: 0];
// assign func3 = 	IF_ID_instruction[14:12];
// assign func7 = 	IF_ID_instruction[31:25];
// //assign shamt = 	IF_ID_instruction[24:20];
// assign imme = 	//(opcode == 7'b0110011) ? 32'd0 :
// 				(opcode == 7'b0010011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:20]} : // I type
// 				(opcode == 7'b1100111) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:20]} : // jalr
// 				(opcode == 7'b1101111) ? {{12{IF_ID_instruction[31]}}, IF_ID_instruction[19:12], IF_ID_instruction[20], IF_ID_instruction[30:21], 1'b0} : //jal
// 				(opcode == 7'b1100011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[7], IF_ID_instruction[30:25], IF_ID_instruction[11:8], 1'b0} : // SB type
// 				(opcode == 7'b0000011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:20]} : //lw
// 				(opcode == 7'b0100011) ? {{20{IF_ID_instruction[31]}}, IF_ID_instruction[31:25], IF_ID_instruction[11: 7]} : //sw
// 				32'd0;

// //  Control **********************************
// assign aluSrc = (opcode == 7'b0110011 || opcode == 7'b1100011) ? 1'b1 : 1'b0;
// assign alu_op = (opcode == 7'b0110011) ? 
// 					(func7[5] == 1'b1) ?
// 						ALU_SUB
// 					: (func7[0] == 1'b1) ?
// 						ALU_MUL
// 					: (func3 == 3'b000) ?
// 						ALU_ADD
// 					: (func3 == 3'b111) ?
// 						ALU_AND
// 					: (func3 == 3'b110) ?
// 						ALU_OR
// 					: (func3 == 3'b100) ?
// 						ALU_XOR
// 					: (func3 == 3'b010) ?
// 						ALU_SLT
// 					: ALU_ADD
// 				: (opcode == 7'b0010011) ?
// 					(func3 == 3'b000) ?
// 						ALU_ADD
// 					: (func3 == 3'b111) ?
// 						ALU_AND
// 					: (func3 == 3'b110) ?
// 						ALU_OR
// 					: (func3 == 3'b100) ?
// 						ALU_XOR
// 					: (func3 == 3'b010) ?
// 						ALU_SLT
// 					: (func3 == 3'b001) ?
// 						ALU_SLL
// 					: (func3 == 3'b101) ?
// 						(func7[5] == 1'b1) ?
// 							ALU_SRA
// 						: ALU_SRL
// 					: ALU_ADD
// 				: (opcode == 7'b1100011) ?
// 					(func3[0] == 1'b1) ?
// 						ALU_BNE
// 					:ALU_BEQ
// 				: ALU_ADD;
// assign branch = (opcode == 7'b1100011) ? 1'b1 : 1'b0;
// assign memWrite = (opcode == 7'b0100011) ? 1'b1 : 1'b0;
// assign memRead  = (opcode == 7'b0000011) ? 1'b1 : 1'b0;
// assign write_reg = (opcode == 7'b1100011 || opcode == 7'b0100011) ? 1'b0 : 1'b1;
// assign w_path = (opcode == 7'b0000011) ? 
// 					FROM_MEM
// 				: (opcode[6:5] == 2'b11) ? 
// 					FROM_PC4
// 				: FROM_ALU;
// assign jump = opcode[3:2];
// //  Control End ******************************

// Data hazard Ctrl ******************************

assign data1_dhz = 	(ID_EX_write_reg == 1'b1 && ID_EX_rd == rs1 && ID_EX_rd != 5'd0) ? 
						(ID_EX_w_path == FROM_ALU) ?
							alu_out :
						(ID_EX_w_path == FROM_PC4) ?
							PC_add4or2 :
						32'd0 : //load_use_hazard : Need to stall 
					(EX_MEM_write_reg == 1'b1 && EX_MEM_rd == rs1 && EX_MEM_rd != 5'd0) ? 
						(EX_MEM_w_path == FROM_ALU) ?
							EX_MEM_alu_out :
						(EX_MEM_w_path == FROM_PC4) ?
							EX_MEM_PC4 :
						DCACHE_rdata_correct : //load_use_hazard 
					(MEM_WB_write_reg == 1'b1 && MEM_WB_rd == rs1 && MEM_WB_rd !=5'd0) ? 
						(MEM_WB_w_path == FROM_ALU) ?
							MEM_WB_alu_out :
						(MEM_WB_w_path == FROM_PC4) ?
							MEM_WB_PC4 :
						MEM_WB_mem : //load_use_hazard 
					data1;

assign data2_dhz = 	(ID_EX_write_reg == 1'b1 && ID_EX_rd == rs2 && ID_EX_rd != 5'd0 )? 
						(ID_EX_w_path == FROM_ALU) ?
							alu_out :
						(ID_EX_w_path == FROM_PC4) ?
							PC_add4or2 :
						32'd0 : //load_use_hazard : Need to stall 
					(EX_MEM_write_reg == 1'b1 && EX_MEM_rd == rs2 && EX_MEM_rd != 5'd0) ? 
						(EX_MEM_w_path == FROM_ALU) ?
							EX_MEM_alu_out :
						(EX_MEM_w_path == FROM_PC4) ?
							EX_MEM_PC4 :
						DCACHE_rdata_correct : //load_use_hazard 
					(MEM_WB_write_reg == 1'b1 && MEM_WB_rd == rs2 && MEM_WB_rd != 5'd0) ? 
						(MEM_WB_w_path == FROM_ALU) ?
							MEM_WB_alu_out :
						(MEM_WB_w_path == FROM_PC4) ?
							MEM_WB_PC4 :
						MEM_WB_mem : //load_use_hazard 
					data2;
assign load_hazard_stall = (ID_EX_write_reg == 1'b1 && (ID_EX_rd == rs1 || ID_EX_rd == rs2) && ID_EX_memRead == 1'b1);
// ***********************************************

//============================================================= wire assignment (EX) ============================================================

assign ID_EX_wire_PC_add_imme = ID_EX_PC + ID_EX_imme;
assign EX_PC_add4 = ID_EX_PC + ((ID_EX_is_rvc) ? 32'd2 : 32'd4);

// **** ALU ****
assign alu_in_1 = ID_EX_data1;
assign alu_in_2 = (ID_EX_aluSrc == 1'b1) ? ID_EX_data2 : ID_EX_imme;
assign alu_out = 	(ID_EX_alu_op == ALU_ADD) ? alu_in_1 + alu_in_2 :
					(ID_EX_alu_op == ALU_SUB) ? alu_in_1 - alu_in_2 :
					(ID_EX_alu_op == ALU_BEQ) ? ((alu_in_1 == alu_in_2) ? 32'd1 : 32'd0) :
					(ID_EX_alu_op == ALU_BNE) ? ((alu_in_1 == alu_in_2) ? 32'd0 : 32'd1) :
					(ID_EX_alu_op == ALU_SLT) ? ((alu_in_1 < alu_in_2) ? 32'd1 : 32'd0) :
					(ID_EX_alu_op == ALU_AND) ? alu_in_1 & alu_in_2 :
					(ID_EX_alu_op == ALU_OR ) ? alu_in_1 | alu_in_2 :
					(ID_EX_alu_op == ALU_XOR) ? alu_in_1 ^ alu_in_2 :
					(ID_EX_alu_op == ALU_SLL) ? alu_in_1 << alu_in_2[4:0] :
					(ID_EX_alu_op == ALU_SRL) ? alu_in_1 >> alu_in_2[4:0] :
					(ID_EX_alu_op == ALU_SRA) ? {{32{alu_in_1[31]}},alu_in_1} >> alu_in_2[4:0] :
					(ID_EX_alu_op == ALU_MUL) ? dadda_result :
					32'd0;

// *************
//============================================================= wire assignment (MEM) ============================================================

assign DCACHE_addr = EX_MEM_alu_out[31:2]; //(EX_MEM_memRead | EX_MEM_memWrite) ? EX_MEM_alu_out[31:2] : 29'd0;
assign DCACHE_wdata = {EX_MEM_data2[7:0],EX_MEM_data2[15:8],EX_MEM_data2[23:16],EX_MEM_data2[31:24]};
assign DCACHE_ren = EX_MEM_memRead;
assign DCACHE_wen = EX_MEM_memWrite;

//============================================================= wire assignment (WB) ============================================================
assign Reg_file_busW = 	(MEM_WB_w_path == FROM_ALU) ?
							MEM_WB_alu_out
						: (MEM_WB_w_path == FROM_MEM) ?
							MEM_WB_mem
						: MEM_WB_PC4;
//============================================================= combinational circuit ============================================================
always @(*) begin
	if(ICACHE_stall) pipe_ready_nxt = pipe_ready; // avoid passing X from memRead to whole CPU
	else pipe_ready_nxt = (pipe_ready << 1) + 4'b1;
	// pipe_ready_nxt = 4'b1111;
	if(!DCACHE_stall && !ICACHE_stall) begin
	// if(!DCACHE_stall) begin
		IF_ID_instruction_nxt 	= IF_ID_instruction;
		IF_ID_PC_nxt = PC;
		if(pipe_ready[1]) begin
			
			if(load_hazard_stall) begin
				ID_EX_memRead_nxt 		= 1'd0;
				ID_EX_memWrite_nxt 		= 1'd0;
				ID_EX_write_reg_nxt 	= 1'd0;
				ID_EX_branch_nxt		= 1'd0;
			end
			else begin
				ID_EX_branch_nxt 		= branch;
				ID_EX_memRead_nxt 		= memRead;
				ID_EX_memWrite_nxt 		= memWrite;
				ID_EX_write_reg_nxt		= write_reg;
			end
			
			// ID_EX_branch_nxt 		= branch;
			// ID_EX_memRead_nxt 		= memRead;
			// ID_EX_memWrite_nxt 		= memWrite;
			// ID_EX_write_reg_nxt		= write_reg;
			
			ID_EX_data1_nxt 		= data1_dhz;
			ID_EX_data2_nxt 		= data2_dhz;
			ID_EX_imme_nxt 			= imme;
			ID_EX_PC_nxt 			= IF_ID_PC;
			ID_EX_aluSrc_nxt 		= aluSrc;
			ID_EX_alu_op_nxt 		= alu_op;
			ID_EX_rd_nxt 			= rd;
			ID_EX_w_path_nxt 		= w_path;
			ID_EX_jump_nxt			= jump;
			ID_EX_is_rvc_nxt		= IF_ID_is_rvc;
		end
		else begin	
			ID_EX_data1_nxt 		= ID_EX_data1;
			ID_EX_data2_nxt 		= ID_EX_data2;
			ID_EX_imme_nxt 			= ID_EX_imme;
			ID_EX_PC_nxt 			= ID_EX_PC;
			ID_EX_aluSrc_nxt 		= ID_EX_aluSrc;
			ID_EX_alu_op_nxt 		= ID_EX_alu_op;
			ID_EX_rd_nxt 			= ID_EX_rd;
			ID_EX_branch_nxt 		= ID_EX_branch;
			ID_EX_memRead_nxt 		= ID_EX_memRead;
			ID_EX_memWrite_nxt 		= ID_EX_memWrite;
			ID_EX_write_reg_nxt		= ID_EX_write_reg;
			ID_EX_w_path_nxt 		= ID_EX_w_path;
			ID_EX_jump_nxt			= ID_EX_jump;
			ID_EX_is_rvc_nxt		= ID_EX_is_rvc;
		end
		
		if(pipe_ready[2]) begin
			/*
			if(load_hazard_stall) begin
				EX_MEM_memRead_nxt 		= 1'd0;
				EX_MEM_memWrite_nxt 	= 1'd0;
				EX_MEM_write_reg_nxt 	= 1'd0;
			end
			else begin
				EX_MEM_memRead_nxt 		= ID_EX_memRead;
				EX_MEM_memWrite_nxt 	= ID_EX_memWrite;
				EX_MEM_write_reg_nxt 	= ID_EX_write_reg;
			end*/
			EX_MEM_memRead_nxt 		= ID_EX_memRead;
			EX_MEM_memWrite_nxt 	= ID_EX_memWrite;
			EX_MEM_write_reg_nxt 	= ID_EX_write_reg;

			EX_MEM_PC_add_imme_nxt 	= ID_EX_wire_PC_add_imme;
			EX_MEM_alu_out_nxt 		= alu_out;
			EX_MEM_branch_nxt 		= ID_EX_branch;
			//EX_MEM_data1_nxt 		= ID_EX_data1;
			EX_MEM_data2_nxt 		= ID_EX_data2;
			EX_MEM_rd_nxt 			= ID_EX_rd;
			EX_MEM_w_path_nxt 		= ID_EX_w_path;
			EX_MEM_PC4_nxt			= EX_PC_add4;
		end
		else begin
			EX_MEM_PC_add_imme_nxt 	= EX_MEM_PC_add_imme;
			EX_MEM_alu_out_nxt 		= EX_MEM_alu_out;
			EX_MEM_branch_nxt 		= EX_MEM_branch;
			//EX_MEM_data1_nxt 		= //EX_MEM_data1;
			EX_MEM_data2_nxt 		= EX_MEM_data2;
			EX_MEM_rd_nxt 			= EX_MEM_rd;
			EX_MEM_memRead_nxt 		= EX_MEM_memRead;
			EX_MEM_memWrite_nxt 	= EX_MEM_memWrite;
			EX_MEM_write_reg_nxt 	= EX_MEM_write_reg;
			EX_MEM_w_path_nxt 		= EX_MEM_w_path;
			EX_MEM_PC4_nxt			= EX_MEM_PC4;
		end
		
		if(pipe_ready[3]) begin
			MEM_WB_alu_out_nxt 		= EX_MEM_alu_out;
			MEM_WB_rd_nxt			= EX_MEM_rd;
			MEM_WB_write_reg_nxt	= EX_MEM_write_reg;
			MEM_WB_w_path_nxt 		= EX_MEM_w_path;
			MEM_WB_PC4_nxt			= EX_MEM_PC4;
			MEM_WB_mem_nxt			= DCACHE_rdata_correct;
		end
		else begin
			MEM_WB_alu_out_nxt 		= MEM_WB_alu_out;
			MEM_WB_rd_nxt			= MEM_WB_rd;

			MEM_WB_write_reg_nxt	= MEM_WB_write_reg;
			MEM_WB_w_path_nxt 		= MEM_WB_w_path;
			MEM_WB_PC4_nxt			= MEM_WB_PC4;
			MEM_WB_mem_nxt			= MEM_WB_mem;
		end
		
		case (ICACHE_stall)
		1'd0: begin
			if(load_hazard_stall) begin
				PC_nxt = PC;
				IF_ID_instruction_nxt = IF_ID_instruction;
			end
			else if (branch || ID_EX_branch || (jump == 2'b01)) begin
				PC_nxt = PC;
				IF_ID_instruction_nxt = NOP;
			end
			else begin
				if((EX_MEM_branch && (EX_MEM_alu_out == 32'd1))) begin
					PC_nxt = EX_MEM_PC_add_imme;
				end 
				else if((is_rvc == 1'b0 && early_jump == 2'b11) || (is_rvc == 1'b1 && early_jump_rvc == 2'b01)) begin
					PC_nxt = PC_add_imme;
					if(ICACHE_rdata_correct[15:0] == 16'd1) IF_ID_instruction_nxt = NOP;
					else IF_ID_instruction_nxt = ICACHE_rdata_correct;
				end
				else if(ID_EX_jump == 2'b01)  begin
					PC_nxt = alu_out;
					IF_ID_instruction_nxt = NOP;
				end 
				else if(pipe_ready != 4'b0000) begin
					PC_nxt = PC_add4or2;
					if(ICACHE_rdata_correct[15:0] == 16'd1) IF_ID_instruction_nxt = NOP;
					else IF_ID_instruction_nxt = ICACHE_rdata_correct;
				end 
				else begin
					PC_nxt = PC;
				end
				/*
				if((EX_MEM_branch && (EX_MEM_alu_out == 32'd1)) || (ID_EX_jump == 2'b11)) PC_nxt = PC_add_imme;
				else if(ID_EX_jump == 2'b01) PC_nxt = alu_out;
				else PC_nxt = PC_add4or2;
				IF_ID_instruction_nxt = {ICACHE_rdata[ 7: 0],ICACHE_rdata[15: 8],ICACHE_rdata[23:16],ICACHE_rdata[31:24]};*/
			end
			
		end 
		1'd1: begin
			if((EX_MEM_branch && (EX_MEM_alu_out == 32'd1))) begin
				PC_nxt = EX_MEM_PC_add_imme;
			end 
			else if((early_jump == 2'b11)) begin
				PC_nxt = PC_add_imme;
			end
			else if(ID_EX_jump == 2'b01)  begin
				PC_nxt = alu_out;
			end 
			else begin
				PC_nxt = PC;
			end 
			// PC_nxt = PC;
			IF_ID_instruction_nxt = IF_ID_instruction;
			IF_ID_PC_nxt = IF_ID_PC;
		end 
		endcase
	end
	else begin
		PC_nxt = PC;
		IF_ID_instruction_nxt 	= IF_ID_instruction;
		IF_ID_PC_nxt 			= IF_ID_PC;

		ID_EX_data1_nxt 		= ID_EX_data1;
		ID_EX_data2_nxt 		= ID_EX_data2;
		ID_EX_imme_nxt 			= ID_EX_imme;
		ID_EX_PC_nxt 			= ID_EX_PC;
		ID_EX_aluSrc_nxt 		= ID_EX_aluSrc;
		ID_EX_alu_op_nxt 		= ID_EX_alu_op;
		ID_EX_rd_nxt 			= ID_EX_rd;
		ID_EX_branch_nxt 		= ID_EX_branch;
		ID_EX_memRead_nxt 		= ID_EX_memRead;
		ID_EX_memWrite_nxt 		= ID_EX_memWrite;
		ID_EX_write_reg_nxt		= ID_EX_write_reg;
		ID_EX_w_path_nxt 		= ID_EX_w_path;
		ID_EX_jump_nxt			= ID_EX_jump;
		ID_EX_is_rvc_nxt		= ID_EX_is_rvc;

		EX_MEM_PC_add_imme_nxt 	= EX_MEM_PC_add_imme;
		EX_MEM_alu_out_nxt 		= EX_MEM_alu_out;
		EX_MEM_branch_nxt 		= EX_MEM_branch;
		//EX_MEM_data1_nxt 		= //EX_MEM_data1;
		EX_MEM_data2_nxt 		= EX_MEM_data2;
		EX_MEM_rd_nxt 			= EX_MEM_rd;
		EX_MEM_memRead_nxt 		= EX_MEM_memRead;
		EX_MEM_memWrite_nxt 	= EX_MEM_memWrite;
		EX_MEM_write_reg_nxt 	= EX_MEM_write_reg;
		EX_MEM_w_path_nxt 		= EX_MEM_w_path;
		EX_MEM_PC4_nxt			= EX_MEM_PC4;

		MEM_WB_alu_out_nxt 		= MEM_WB_alu_out;
		MEM_WB_rd_nxt			= MEM_WB_rd;
		MEM_WB_write_reg_nxt	= MEM_WB_write_reg;
		MEM_WB_w_path_nxt 		= MEM_WB_w_path;
		MEM_WB_PC4_nxt			= MEM_WB_PC4;
		MEM_WB_mem_nxt			= MEM_WB_mem;
	end
end

//============================================================= sequential circuit ===============================================================

always @(posedge clk) begin
    if(!rst_n) begin
		pipe_ready			<= 4'b0000;
		ICACHE_ren			<= 1'b0;

        PC 	<= 32'd0;
		IF_ID_instruction	<= NOP;
		IF_ID_PC			<= 32'd0;
		ID_EX_data1			<= 32'd0;
		ID_EX_data2			<= 32'd0;
		ID_EX_imme			<= 32'd0;
		ID_EX_aluSrc		<= 1'b0;
		ID_EX_alu_op		<= ALU_ADD;
		ID_EX_PC			<= 32'd0;
		ID_EX_rd			<= 5'd0;
		ID_EX_branch		<= 1'd0;
		ID_EX_memRead		<= 1'b0;
		ID_EX_memWrite		<= 1'b0;
		ID_EX_write_reg		<= 1'b0;
		ID_EX_w_path		<= 2'd0;
		ID_EX_jump			<= 2'd0;
		ID_EX_is_rvc		<= 1'd0;

		//EX_MEM_data1		<= 32'd0;
		EX_MEM_data2		<= 32'd0;
		EX_MEM_branch		<= 1'd0;
		EX_MEM_PC_add_imme	<= 32'd0;
		EX_MEM_alu_out		<= 32'd0;
		EX_MEM_memRead		<= 1'b0;
		EX_MEM_memWrite		<= 1'b0;
		EX_MEM_write_reg	<= 1'b0;
		EX_MEM_rd			<= 5'd0;
		EX_MEM_w_path		<= FROM_ALU;
		EX_MEM_PC4			<= 32'd0;

		MEM_WB_alu_out		<= 32'd0;
		MEM_WB_rd			<= 5'd0;
		MEM_WB_write_reg	<= 1'b0;
		MEM_WB_w_path		<= 2'd0;
		MEM_WB_PC4			<= 32'd0;
		MEM_WB_mem			<= 32'd0;

    end
    else begin
		pipe_ready			<= pipe_ready_nxt;
        PC 					<= PC_nxt;
		IF_ID_instruction	<= IF_ID_instruction_nxt;
		ICACHE_ren			<= 1'b1;
		IF_ID_PC			<= IF_ID_PC_nxt;

		ID_EX_data1			<= ID_EX_data1_nxt;
		ID_EX_data2			<= ID_EX_data2_nxt;
		ID_EX_imme			<= ID_EX_imme_nxt;
		ID_EX_aluSrc		<= ID_EX_aluSrc_nxt;
		ID_EX_alu_op		<= ID_EX_alu_op_nxt;
		ID_EX_PC			<= ID_EX_PC_nxt;
		ID_EX_rd			<= ID_EX_rd_nxt;
		ID_EX_branch		<= ID_EX_branch_nxt;
		ID_EX_memRead		<= ID_EX_memRead_nxt;
		ID_EX_memWrite		<= ID_EX_memWrite_nxt;
		ID_EX_write_reg		<= ID_EX_write_reg_nxt;
		ID_EX_w_path		<= ID_EX_w_path_nxt;
		ID_EX_jump			<= ID_EX_jump_nxt;
		ID_EX_is_rvc		<= ID_EX_is_rvc_nxt;

		//EX_MEM_data1		<= EX_MEM_data1_nxt;
		EX_MEM_data2		<= EX_MEM_data2_nxt;
		EX_MEM_branch		<= EX_MEM_branch_nxt;
		EX_MEM_PC_add_imme	<= EX_MEM_PC_add_imme_nxt;
		EX_MEM_alu_out		<= EX_MEM_alu_out_nxt;
		EX_MEM_memRead		<= EX_MEM_memRead_nxt;
		EX_MEM_memWrite		<= EX_MEM_memWrite_nxt;
		EX_MEM_write_reg	<= EX_MEM_write_reg_nxt;
		EX_MEM_rd			<= EX_MEM_rd_nxt;
		EX_MEM_w_path		<= EX_MEM_w_path_nxt;
		EX_MEM_PC4			<= EX_MEM_PC4_nxt;	

		MEM_WB_alu_out		<= MEM_WB_alu_out_nxt;
		MEM_WB_rd			<= MEM_WB_rd_nxt;
		MEM_WB_write_reg	<= MEM_WB_write_reg_nxt;
		MEM_WB_w_path		<= MEM_WB_w_path_nxt;
		MEM_WB_PC4			<= MEM_WB_PC4_nxt;
		MEM_WB_mem			<= MEM_WB_mem_nxt;
    end
end

endmodule