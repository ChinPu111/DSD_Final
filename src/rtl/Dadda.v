module Dadda(
    i_1,
    i_2,
    o_result
);

input  [31:0] i_1, i_2;
output [31:0] o_result;

genvar i, j, k;

wire [31:0] adder_tree_stage_0 [31:0];
generate
    for (i = 0; i < 32; i = i + 1) begin : gen_adder_tree_stage_0_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_0_col
            assign adder_tree_stage_0[i][j] = i_1[i-j] & i_2[j];
        end
    end
endgenerate

// stage 1: reduce to 28
wire [27:0] adder_tree_stage_1 [31:0];
generate
    for (i = 0; i < 28; i = i + 1) begin : gen_adder_tree_stage_1_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_1_col
            assign adder_tree_stage_1[i][j] = adder_tree_stage_0[i][j];
        end
    end
endgenerate

// col 28
half_adder stage1_ha0(.a(adder_tree_stage_0[28][0]), .b(adder_tree_stage_0[28][1]), .s(adder_tree_stage_1[28][0]), .cout(adder_tree_stage_1[29][0]));
generate
    for (k = 1; k < 28; k = k + 1) begin : gen_adder_tree_stage_1_col_28
    	assign adder_tree_stage_1[28][k] = adder_tree_stage_0[28][k+1];
    end
endgenerate

// col 29
half_adder stage1_ha1(.a(adder_tree_stage_0[29][0]), .b(adder_tree_stage_0[29][1]), .s(adder_tree_stage_1[29][1]), .cout(adder_tree_stage_1[30][0]));
full_adder stage1_fa0(.a(adder_tree_stage_0[29][2]), .b(adder_tree_stage_0[29][3]), .cin(adder_tree_stage_0[29][4]), .s(adder_tree_stage_1[29][2]), .cout(adder_tree_stage_1[30][1]));
generate
    for (k = 3; k < 28; k = k + 1) begin : gen_adder_tree_stage_1_col_29
    	assign adder_tree_stage_1[29][k] = adder_tree_stage_0[29][k+2];
    end
endgenerate

// col 30
half_adder stage1_ha2(.a(adder_tree_stage_0[30][0]), .b(adder_tree_stage_0[30][1]), .s(adder_tree_stage_1[30][2]), .cout(adder_tree_stage_1[31][0]));
full_adder stage1_fa1(.a(adder_tree_stage_0[30][2]), .b(adder_tree_stage_0[30][3]), .cin(adder_tree_stage_0[30][4]), .s(adder_tree_stage_1[30][3]), .cout(adder_tree_stage_1[31][1]));
full_adder stage1_fa2(.a(adder_tree_stage_0[30][5]), .b(adder_tree_stage_0[30][6]), .cin(adder_tree_stage_0[30][7]), .s(adder_tree_stage_1[30][4]), .cout(adder_tree_stage_1[31][2]));
generate
    for (k = 5; k < 28; k = k + 1) begin : gen_adder_tree_stage_1_col_30
    	assign adder_tree_stage_1[30][k] = adder_tree_stage_0[30][k+3];
    end
endgenerate

// col 31
half_adder stage1_ha3(.a(adder_tree_stage_0[31][0]), .b(adder_tree_stage_0[31][1]), .s(adder_tree_stage_1[31][3]), .cout());
full_adder stage1_fa3(.a(adder_tree_stage_0[31][2]), .b(adder_tree_stage_0[31][3]), .cin(adder_tree_stage_0[31][4]), .s(adder_tree_stage_1[31][4]), .cout());
full_adder stage1_fa4(.a(adder_tree_stage_0[31][5]), .b(adder_tree_stage_0[31][6]), .cin(adder_tree_stage_0[31][7]), .s(adder_tree_stage_1[31][5]), .cout());
full_adder stage1_fa5(.a(adder_tree_stage_0[31][8]), .b(adder_tree_stage_0[31][9]), .cin(adder_tree_stage_0[31][10]), .s(adder_tree_stage_1[31][6]), .cout());
generate
    for (k = 7; k < 28; k = k + 1) begin : gen_adder_tree_stage_1_col_31
    	assign adder_tree_stage_1[31][k] = adder_tree_stage_0[31][k+4];
    end
endgenerate

// stage 2: reduce to 19
wire [18:0] adder_tree_stage_2 [31:0];
generate
    for (i = 0; i < 19; i = i + 1) begin : gen_adder_tree_stage_2_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_2_col
            assign adder_tree_stage_2[i][j] = adder_tree_stage_1[i][j];
        end
    end
endgenerate

// col 19
half_adder stage2_ha0(.a(adder_tree_stage_1[19][0]), .b(adder_tree_stage_1[19][1]), .s(adder_tree_stage_2[19][0]), .cout(adder_tree_stage_2[20][0]));
generate
    for (k = 1; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_19
    	assign adder_tree_stage_2[19][k] = adder_tree_stage_1[19][k+1];
    end
endgenerate

// col 20
half_adder stage2_ha1(.a(adder_tree_stage_1[20][0]), .b(adder_tree_stage_1[20][1]), .s(adder_tree_stage_2[20][1]), .cout(adder_tree_stage_2[21][0]));
full_adder stage2_fa0(.a(adder_tree_stage_1[20][2]), .b(adder_tree_stage_1[20][3]), .cin(adder_tree_stage_1[20][4]), .s(adder_tree_stage_2[20][2]), .cout(adder_tree_stage_2[21][1]));
generate
    for (k = 3; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_20
    	assign adder_tree_stage_2[20][k] = adder_tree_stage_1[20][k+2];
    end
endgenerate

// col 21
half_adder stage2_ha2(.a(adder_tree_stage_1[21][0]), .b(adder_tree_stage_1[21][1]), .s(adder_tree_stage_2[21][2]), .cout(adder_tree_stage_2[22][0]));
full_adder stage2_fa1(.a(adder_tree_stage_1[21][2]), .b(adder_tree_stage_1[21][3]), .cin(adder_tree_stage_1[21][4]), .s(adder_tree_stage_2[21][3]), .cout(adder_tree_stage_2[22][1]));
full_adder stage2_fa2(.a(adder_tree_stage_1[21][5]), .b(adder_tree_stage_1[21][6]), .cin(adder_tree_stage_1[21][7]), .s(adder_tree_stage_2[21][4]), .cout(adder_tree_stage_2[22][2]));
generate
    for (k = 5; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_21
    	assign adder_tree_stage_2[21][k] = adder_tree_stage_1[21][k+3];
    end
endgenerate

// col 22
half_adder stage2_ha3(.a(adder_tree_stage_1[22][0]), .b(adder_tree_stage_1[22][1]), .s(adder_tree_stage_2[22][3]), .cout(adder_tree_stage_2[23][0]));
full_adder stage2_fa3(.a(adder_tree_stage_1[22][2]), .b(adder_tree_stage_1[22][3]), .cin(adder_tree_stage_1[22][4]), .s(adder_tree_stage_2[22][4]), .cout(adder_tree_stage_2[23][1]));
full_adder stage2_fa4(.a(adder_tree_stage_1[22][5]), .b(adder_tree_stage_1[22][6]), .cin(adder_tree_stage_1[22][7]), .s(adder_tree_stage_2[22][5]), .cout(adder_tree_stage_2[23][2]));
full_adder stage2_fa5(.a(adder_tree_stage_1[22][8]), .b(adder_tree_stage_1[22][9]), .cin(adder_tree_stage_1[22][10]), .s(adder_tree_stage_2[22][6]), .cout(adder_tree_stage_2[23][3]));
generate
    for (k = 7; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_22
    	assign adder_tree_stage_2[22][k] = adder_tree_stage_1[22][k+4];
    end
endgenerate

// col 23
half_adder stage2_ha4(.a(adder_tree_stage_1[23][0]), .b(adder_tree_stage_1[23][1]), .s(adder_tree_stage_2[23][4]), .cout(adder_tree_stage_2[24][0]));
full_adder stage2_fa6(.a(adder_tree_stage_1[23][2]), .b(adder_tree_stage_1[23][3]), .cin(adder_tree_stage_1[23][4]), .s(adder_tree_stage_2[23][5]), .cout(adder_tree_stage_2[24][1]));
full_adder stage2_fa7(.a(adder_tree_stage_1[23][5]), .b(adder_tree_stage_1[23][6]), .cin(adder_tree_stage_1[23][7]), .s(adder_tree_stage_2[23][6]), .cout(adder_tree_stage_2[24][2]));
full_adder stage2_fa8(.a(adder_tree_stage_1[23][8]), .b(adder_tree_stage_1[23][9]), .cin(adder_tree_stage_1[23][10]), .s(adder_tree_stage_2[23][7]), .cout(adder_tree_stage_2[24][3]));
full_adder stage2_fa9(.a(adder_tree_stage_1[23][11]), .b(adder_tree_stage_1[23][12]), .cin(adder_tree_stage_1[23][13]), .s(adder_tree_stage_2[23][8]), .cout(adder_tree_stage_2[24][4]));
generate
    for (k = 9; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_23
    	assign adder_tree_stage_2[23][k] = adder_tree_stage_1[23][k+5];
    end
endgenerate

// col 24
half_adder stage2_ha5(.a(adder_tree_stage_1[24][0]), .b(adder_tree_stage_1[24][1]), .s(adder_tree_stage_2[24][5]), .cout(adder_tree_stage_2[25][0]));
full_adder stage2_fa10(.a(adder_tree_stage_1[24][2]), .b(adder_tree_stage_1[24][3]), .cin(adder_tree_stage_1[24][4]), .s(adder_tree_stage_2[24][6]), .cout(adder_tree_stage_2[25][1]));
full_adder stage2_fa11(.a(adder_tree_stage_1[24][5]), .b(adder_tree_stage_1[24][6]), .cin(adder_tree_stage_1[24][7]), .s(adder_tree_stage_2[24][7]), .cout(adder_tree_stage_2[25][2]));
full_adder stage2_fa12(.a(adder_tree_stage_1[24][8]), .b(adder_tree_stage_1[24][9]), .cin(adder_tree_stage_1[24][10]), .s(adder_tree_stage_2[24][8]), .cout(adder_tree_stage_2[25][3]));
full_adder stage2_fa13(.a(adder_tree_stage_1[24][11]), .b(adder_tree_stage_1[24][12]), .cin(adder_tree_stage_1[24][13]), .s(adder_tree_stage_2[24][9]), .cout(adder_tree_stage_2[25][4]));
full_adder stage2_fa14(.a(adder_tree_stage_1[24][14]), .b(adder_tree_stage_1[24][15]), .cin(adder_tree_stage_1[24][16]), .s(adder_tree_stage_2[24][10]), .cout(adder_tree_stage_2[25][5]));
generate
    for (k = 11; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_24
    	assign adder_tree_stage_2[24][k] = adder_tree_stage_1[24][k+6];
    end
endgenerate

// col 25
half_adder stage2_ha6(.a(adder_tree_stage_1[25][0]), .b(adder_tree_stage_1[25][1]), .s(adder_tree_stage_2[25][6]), .cout(adder_tree_stage_2[26][0]));
full_adder stage2_fa15(.a(adder_tree_stage_1[25][2]), .b(adder_tree_stage_1[25][3]), .cin(adder_tree_stage_1[25][4]), .s(adder_tree_stage_2[25][7]), .cout(adder_tree_stage_2[26][1]));
full_adder stage2_fa16(.a(adder_tree_stage_1[25][5]), .b(adder_tree_stage_1[25][6]), .cin(adder_tree_stage_1[25][7]), .s(adder_tree_stage_2[25][8]), .cout(adder_tree_stage_2[26][2]));
full_adder stage2_fa17(.a(adder_tree_stage_1[25][8]), .b(adder_tree_stage_1[25][9]), .cin(adder_tree_stage_1[25][10]), .s(adder_tree_stage_2[25][9]), .cout(adder_tree_stage_2[26][3]));
full_adder stage2_fa18(.a(adder_tree_stage_1[25][11]), .b(adder_tree_stage_1[25][12]), .cin(adder_tree_stage_1[25][13]), .s(adder_tree_stage_2[25][10]), .cout(adder_tree_stage_2[26][4]));
full_adder stage2_fa19(.a(adder_tree_stage_1[25][14]), .b(adder_tree_stage_1[25][15]), .cin(adder_tree_stage_1[25][16]), .s(adder_tree_stage_2[25][11]), .cout(adder_tree_stage_2[26][5]));
full_adder stage2_fa20(.a(adder_tree_stage_1[25][17]), .b(adder_tree_stage_1[25][18]), .cin(adder_tree_stage_1[25][19]), .s(adder_tree_stage_2[25][12]), .cout(adder_tree_stage_2[26][6]));
generate
    for (k = 13; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_25
    	assign adder_tree_stage_2[25][k] = adder_tree_stage_1[25][k+7];
    end
endgenerate

// col 26
half_adder stage2_ha7(.a(adder_tree_stage_1[26][0]), .b(adder_tree_stage_1[26][1]), .s(adder_tree_stage_2[26][7]), .cout(adder_tree_stage_2[27][0]));
full_adder stage2_fa21(.a(adder_tree_stage_1[26][2]), .b(adder_tree_stage_1[26][3]), .cin(adder_tree_stage_1[26][4]), .s(adder_tree_stage_2[26][8]), .cout(adder_tree_stage_2[27][1]));
full_adder stage2_fa22(.a(adder_tree_stage_1[26][5]), .b(adder_tree_stage_1[26][6]), .cin(adder_tree_stage_1[26][7]), .s(adder_tree_stage_2[26][9]), .cout(adder_tree_stage_2[27][2]));
full_adder stage2_fa23(.a(adder_tree_stage_1[26][8]), .b(adder_tree_stage_1[26][9]), .cin(adder_tree_stage_1[26][10]), .s(adder_tree_stage_2[26][10]), .cout(adder_tree_stage_2[27][3]));
full_adder stage2_fa24(.a(adder_tree_stage_1[26][11]), .b(adder_tree_stage_1[26][12]), .cin(adder_tree_stage_1[26][13]), .s(adder_tree_stage_2[26][11]), .cout(adder_tree_stage_2[27][4]));
full_adder stage2_fa25(.a(adder_tree_stage_1[26][14]), .b(adder_tree_stage_1[26][15]), .cin(adder_tree_stage_1[26][16]), .s(adder_tree_stage_2[26][12]), .cout(adder_tree_stage_2[27][5]));
full_adder stage2_fa26(.a(adder_tree_stage_1[26][17]), .b(adder_tree_stage_1[26][18]), .cin(adder_tree_stage_1[26][19]), .s(adder_tree_stage_2[26][13]), .cout(adder_tree_stage_2[27][6]));
full_adder stage2_fa27(.a(adder_tree_stage_1[26][20]), .b(adder_tree_stage_1[26][21]), .cin(adder_tree_stage_1[26][22]), .s(adder_tree_stage_2[26][14]), .cout(adder_tree_stage_2[27][7]));
generate
    for (k = 15; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_26
    	assign adder_tree_stage_2[26][k] = adder_tree_stage_1[26][k+8];
    end
endgenerate

// col 27
half_adder stage2_ha8(.a(adder_tree_stage_1[27][0]), .b(adder_tree_stage_1[27][1]), .s(adder_tree_stage_2[27][8]), .cout(adder_tree_stage_2[28][0]));
full_adder stage2_fa28(.a(adder_tree_stage_1[27][2]), .b(adder_tree_stage_1[27][3]), .cin(adder_tree_stage_1[27][4]), .s(adder_tree_stage_2[27][9]), .cout(adder_tree_stage_2[28][1]));
full_adder stage2_fa29(.a(adder_tree_stage_1[27][5]), .b(adder_tree_stage_1[27][6]), .cin(adder_tree_stage_1[27][7]), .s(adder_tree_stage_2[27][10]), .cout(adder_tree_stage_2[28][2]));
full_adder stage2_fa30(.a(adder_tree_stage_1[27][8]), .b(adder_tree_stage_1[27][9]), .cin(adder_tree_stage_1[27][10]), .s(adder_tree_stage_2[27][11]), .cout(adder_tree_stage_2[28][3]));
full_adder stage2_fa31(.a(adder_tree_stage_1[27][11]), .b(adder_tree_stage_1[27][12]), .cin(adder_tree_stage_1[27][13]), .s(adder_tree_stage_2[27][12]), .cout(adder_tree_stage_2[28][4]));
full_adder stage2_fa32(.a(adder_tree_stage_1[27][14]), .b(adder_tree_stage_1[27][15]), .cin(adder_tree_stage_1[27][16]), .s(adder_tree_stage_2[27][13]), .cout(adder_tree_stage_2[28][5]));
full_adder stage2_fa33(.a(adder_tree_stage_1[27][17]), .b(adder_tree_stage_1[27][18]), .cin(adder_tree_stage_1[27][19]), .s(adder_tree_stage_2[27][14]), .cout(adder_tree_stage_2[28][6]));
full_adder stage2_fa34(.a(adder_tree_stage_1[27][20]), .b(adder_tree_stage_1[27][21]), .cin(adder_tree_stage_1[27][22]), .s(adder_tree_stage_2[27][15]), .cout(adder_tree_stage_2[28][7]));
full_adder stage2_fa35(.a(adder_tree_stage_1[27][23]), .b(adder_tree_stage_1[27][24]), .cin(adder_tree_stage_1[27][25]), .s(adder_tree_stage_2[27][16]), .cout(adder_tree_stage_2[28][8]));
generate
    for (k = 17; k < 19; k = k + 1) begin : gen_adder_tree_stage_2_col_27
    	assign adder_tree_stage_2[27][k] = adder_tree_stage_1[27][k+9];
    end
endgenerate

// col 28, 29, 30
generate
	for (k = 28; k < 31; k = k + 1) begin : gen_adder_tree_stage_2_col_28_to_30
		full_adder stage2_fa36(.a(adder_tree_stage_1[k][0]), .b(adder_tree_stage_1[k][1]), .cin(adder_tree_stage_1[k][2]), .s(adder_tree_stage_2[k][9]), .cout(adder_tree_stage_2[k+1][0]));
		full_adder stage2_fa37(.a(adder_tree_stage_1[k][3]), .b(adder_tree_stage_1[k][4]), .cin(adder_tree_stage_1[k][5]), .s(adder_tree_stage_2[k][10]), .cout(adder_tree_stage_2[k+1][1]));
		full_adder stage2_fa38(.a(adder_tree_stage_1[k][6]), .b(adder_tree_stage_1[k][7]), .cin(adder_tree_stage_1[k][8]), .s(adder_tree_stage_2[k][11]), .cout(adder_tree_stage_2[k+1][2]));
		full_adder stage2_fa39(.a(adder_tree_stage_1[k][9]), .b(adder_tree_stage_1[k][10]), .cin(adder_tree_stage_1[k][11]), .s(adder_tree_stage_2[k][12]), .cout(adder_tree_stage_2[k+1][3]));
		full_adder stage2_fa40(.a(adder_tree_stage_1[k][12]), .b(adder_tree_stage_1[k][13]), .cin(adder_tree_stage_1[k][14]), .s(adder_tree_stage_2[k][13]), .cout(adder_tree_stage_2[k+1][4]));
		full_adder stage2_fa41(.a(adder_tree_stage_1[k][15]), .b(adder_tree_stage_1[k][16]), .cin(adder_tree_stage_1[k][17]), .s(adder_tree_stage_2[k][14]), .cout(adder_tree_stage_2[k+1][5]));
		full_adder stage2_fa42(.a(adder_tree_stage_1[k][18]), .b(adder_tree_stage_1[k][19]), .cin(adder_tree_stage_1[k][20]), .s(adder_tree_stage_2[k][15]), .cout(adder_tree_stage_2[k+1][6]));
		full_adder stage2_fa43(.a(adder_tree_stage_1[k][21]), .b(adder_tree_stage_1[k][22]), .cin(adder_tree_stage_1[k][23]), .s(adder_tree_stage_2[k][16]), .cout(adder_tree_stage_2[k+1][7]));
		full_adder stage2_fa44(.a(adder_tree_stage_1[k][24]), .b(adder_tree_stage_1[k][25]), .cin(adder_tree_stage_1[k][26]), .s(adder_tree_stage_2[k][17]), .cout(adder_tree_stage_2[k+1][8]));
		assign adder_tree_stage_2[k][18] = adder_tree_stage_1[k][27];
	end
endgenerate

// col 31
full_adder stage2_fa45(.a(adder_tree_stage_1[31][0]), .b(adder_tree_stage_1[31][1]), .cin(adder_tree_stage_1[31][2]), .s(adder_tree_stage_2[31][9]), .cout());
full_adder stage2_fa46(.a(adder_tree_stage_1[31][3]), .b(adder_tree_stage_1[31][4]), .cin(adder_tree_stage_1[31][5]), .s(adder_tree_stage_2[31][10]), .cout());
full_adder stage2_fa47(.a(adder_tree_stage_1[31][6]), .b(adder_tree_stage_1[31][7]), .cin(adder_tree_stage_1[31][8]), .s(adder_tree_stage_2[31][11]), .cout());
full_adder stage2_fa48(.a(adder_tree_stage_1[31][9]), .b(adder_tree_stage_1[31][10]), .cin(adder_tree_stage_1[31][11]), .s(adder_tree_stage_2[31][12]), .cout());
full_adder stage2_fa49(.a(adder_tree_stage_1[31][12]), .b(adder_tree_stage_1[31][13]), .cin(adder_tree_stage_1[31][14]), .s(adder_tree_stage_2[31][13]), .cout());
full_adder stage2_fa50(.a(adder_tree_stage_1[31][15]), .b(adder_tree_stage_1[31][16]), .cin(adder_tree_stage_1[31][17]), .s(adder_tree_stage_2[31][14]), .cout());
full_adder stage2_fa51(.a(adder_tree_stage_1[31][18]), .b(adder_tree_stage_1[31][19]), .cin(adder_tree_stage_1[31][20]), .s(adder_tree_stage_2[31][15]), .cout());
full_adder stage2_fa52(.a(adder_tree_stage_1[31][21]), .b(adder_tree_stage_1[31][22]), .cin(adder_tree_stage_1[31][23]), .s(adder_tree_stage_2[31][16]), .cout());
full_adder stage2_fa53(.a(adder_tree_stage_1[31][24]), .b(adder_tree_stage_1[31][25]), .cin(adder_tree_stage_1[31][26]), .s(adder_tree_stage_2[31][17]), .cout());
assign adder_tree_stage_2[31][18] = adder_tree_stage_1[31][27];

// stage 3: reduce to 13
wire [12:0] adder_tree_stage_3 [31:0];
generate
    for (i = 0; i < 13; i = i + 1) begin : gen_adder_tree_stage_3_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_3_col
            assign adder_tree_stage_3[i][j] = adder_tree_stage_2[i][j];
        end
    end
endgenerate

// col 13
half_adder stage3_ha0(.a(adder_tree_stage_2[13][0]), .b(adder_tree_stage_2[13][1]), .s(adder_tree_stage_3[13][0]), .cout(adder_tree_stage_3[14][0]));
generate
    for (k = 1; k < 13; k = k + 1) begin : gen_adder_tree_stage_3_col_13
        assign adder_tree_stage_3[13][k] = adder_tree_stage_2[13][k+1];
    end
endgenerate

// col 14
half_adder stage3_ha1(.a(adder_tree_stage_2[14][0]), .b(adder_tree_stage_2[14][1]), .s(adder_tree_stage_3[14][1]), .cout(adder_tree_stage_3[15][0]));
full_adder stage3_fa0(.a(adder_tree_stage_2[14][2]), .b(adder_tree_stage_2[14][3]), .cin(adder_tree_stage_2[14][4]), .s(adder_tree_stage_3[14][2]), .cout(adder_tree_stage_3[15][1]));
generate
    for (k = 3; k < 13; k = k + 1) begin : gen_adder_tree_stage_3_col_14
        assign adder_tree_stage_3[14][k] = adder_tree_stage_2[14][k+2];
    end
endgenerate

// col 15
half_adder stage3_ha2(.a(adder_tree_stage_2[15][0]), .b(adder_tree_stage_2[15][1]), .s(adder_tree_stage_3[15][2]), .cout(adder_tree_stage_3[16][0]));
full_adder stage3_fa1(.a(adder_tree_stage_2[15][2]), .b(adder_tree_stage_2[15][3]), .cin(adder_tree_stage_2[15][4]), .s(adder_tree_stage_3[15][3]), .cout(adder_tree_stage_3[16][1]));
full_adder stage3_fa2(.a(adder_tree_stage_2[15][5]), .b(adder_tree_stage_2[15][6]), .cin(adder_tree_stage_2[15][7]), .s(adder_tree_stage_3[15][4]), .cout(adder_tree_stage_3[16][2]));
generate
    for (k = 5; k < 13; k = k + 1) begin : gen_adder_tree_stage_3_col_15
        assign adder_tree_stage_3[15][k] = adder_tree_stage_2[15][k+3];
    end
endgenerate

// col 16
half_adder stage3_ha3(.a(adder_tree_stage_2[16][0]), .b(adder_tree_stage_2[16][1]), .s(adder_tree_stage_3[16][3]), .cout(adder_tree_stage_3[17][0]));
full_adder stage3_fa3(.a(adder_tree_stage_2[16][2]), .b(adder_tree_stage_2[16][3]), .cin(adder_tree_stage_2[16][4]), .s(adder_tree_stage_3[16][4]), .cout(adder_tree_stage_3[17][1]));
full_adder stage3_fa4(.a(adder_tree_stage_2[16][5]), .b(adder_tree_stage_2[16][6]), .cin(adder_tree_stage_2[16][7]), .s(adder_tree_stage_3[16][5]), .cout(adder_tree_stage_3[17][2]));
full_adder stage3_fa5(.a(adder_tree_stage_2[16][8]), .b(adder_tree_stage_2[16][9]), .cin(adder_tree_stage_2[16][10]), .s(adder_tree_stage_3[16][6]), .cout(adder_tree_stage_3[17][3]));
generate
    for (k = 7; k < 13; k = k + 1) begin : gen_adder_tree_stage_3_col_16
        assign adder_tree_stage_3[16][k] = adder_tree_stage_2[16][k+4];
    end
endgenerate

// col 17
half_adder stage3_ha4(.a(adder_tree_stage_2[17][0]), .b(adder_tree_stage_2[17][1]), .s(adder_tree_stage_3[17][4]), .cout(adder_tree_stage_3[18][0]));
full_adder stage3_fa6(.a(adder_tree_stage_2[17][2]), .b(adder_tree_stage_2[17][3]), .cin(adder_tree_stage_2[17][4]), .s(adder_tree_stage_3[17][5]), .cout(adder_tree_stage_3[18][1]));
full_adder stage3_fa7(.a(adder_tree_stage_2[17][5]), .b(adder_tree_stage_2[17][6]), .cin(adder_tree_stage_2[17][7]), .s(adder_tree_stage_3[17][6]), .cout(adder_tree_stage_3[18][2]));
full_adder stage3_fa8(.a(adder_tree_stage_2[17][8]), .b(adder_tree_stage_2[17][9]), .cin(adder_tree_stage_2[17][10]), .s(adder_tree_stage_3[17][7]), .cout(adder_tree_stage_3[18][3]));
full_adder stage3_fa9(.a(adder_tree_stage_2[17][11]), .b(adder_tree_stage_2[17][12]), .cin(adder_tree_stage_2[17][13]), .s(adder_tree_stage_3[17][8]), .cout(adder_tree_stage_3[18][4]));
generate
    for (k = 9; k < 13; k = k + 1) begin : gen_adder_tree_stage_3_col_17
        assign adder_tree_stage_3[17][k] = adder_tree_stage_2[17][k+5];
    end
endgenerate

// col 18
half_adder stage3_ha5(.a(adder_tree_stage_2[18][0]), .b(adder_tree_stage_2[18][1]), .s(adder_tree_stage_3[18][5]), .cout(adder_tree_stage_3[19][0]));
full_adder stage3_fa10(.a(adder_tree_stage_2[18][2]), .b(adder_tree_stage_2[18][3]), .cin(adder_tree_stage_2[18][4]), .s(adder_tree_stage_3[18][6]), .cout(adder_tree_stage_3[19][1]));
full_adder stage3_fa11(.a(adder_tree_stage_2[18][5]), .b(adder_tree_stage_2[18][6]), .cin(adder_tree_stage_2[18][7]), .s(adder_tree_stage_3[18][7]), .cout(adder_tree_stage_3[19][2]));
full_adder stage3_fa12(.a(adder_tree_stage_2[18][8]), .b(adder_tree_stage_2[18][9]), .cin(adder_tree_stage_2[18][10]), .s(adder_tree_stage_3[18][8]), .cout(adder_tree_stage_3[19][3]));
full_adder stage3_fa13(.a(adder_tree_stage_2[18][11]), .b(adder_tree_stage_2[18][12]), .cin(adder_tree_stage_2[18][13]), .s(adder_tree_stage_3[18][9]), .cout(adder_tree_stage_3[19][4]));
full_adder stage3_fa14(.a(adder_tree_stage_2[18][14]), .b(adder_tree_stage_2[18][15]), .cin(adder_tree_stage_2[18][16]), .s(adder_tree_stage_3[18][10]), .cout(adder_tree_stage_3[19][5]));
generate
    for (k = 11; k < 13; k = k + 1) begin : gen_adder_tree_stage_3_col_18
        assign adder_tree_stage_3[18][k] = adder_tree_stage_2[18][k+6];
    end
endgenerate

// col 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
generate
    for (k = 19; k < 31; k = k + 1) begin : gen_adder_tree_stage_3_col_19_to_30
        full_adder stage3_fa15(.a(adder_tree_stage_2[k][0]), .b(adder_tree_stage_2[k][1]), .cin(adder_tree_stage_2[k][2]), .s(adder_tree_stage_3[k][6]), .cout(adder_tree_stage_3[k+1][0]));
        full_adder stage3_fa16(.a(adder_tree_stage_2[k][3]), .b(adder_tree_stage_2[k][4]), .cin(adder_tree_stage_2[k][5]), .s(adder_tree_stage_3[k][7]), .cout(adder_tree_stage_3[k+1][1]));
        full_adder stage3_fa17(.a(adder_tree_stage_2[k][6]), .b(adder_tree_stage_2[k][7]), .cin(adder_tree_stage_2[k][8]), .s(adder_tree_stage_3[k][8]), .cout(adder_tree_stage_3[k+1][2]));
        full_adder stage3_fa18(.a(adder_tree_stage_2[k][9]), .b(adder_tree_stage_2[k][10]), .cin(adder_tree_stage_2[k][11]), .s(adder_tree_stage_3[k][9]), .cout(adder_tree_stage_3[k+1][3]));
        full_adder stage3_fa19(.a(adder_tree_stage_2[k][12]), .b(adder_tree_stage_2[k][13]), .cin(adder_tree_stage_2[k][14]), .s(adder_tree_stage_3[k][10]), .cout(adder_tree_stage_3[k+1][4]));
        full_adder stage3_fa20(.a(adder_tree_stage_2[k][15]), .b(adder_tree_stage_2[k][16]), .cin(adder_tree_stage_2[k][17]), .s(adder_tree_stage_3[k][11]), .cout(adder_tree_stage_3[k+1][5]));
        assign adder_tree_stage_3[k][12] = adder_tree_stage_2[k][18];
    end
endgenerate

// col 31
full_adder stage3_fa21(.a(adder_tree_stage_2[31][0]), .b(adder_tree_stage_2[31][1]), .cin(adder_tree_stage_2[31][2]), .s(adder_tree_stage_3[31][6]), .cout());
full_adder stage3_fa22(.a(adder_tree_stage_2[31][3]), .b(adder_tree_stage_2[31][4]), .cin(adder_tree_stage_2[31][5]), .s(adder_tree_stage_3[31][7]), .cout());
full_adder stage3_fa23(.a(adder_tree_stage_2[31][6]), .b(adder_tree_stage_2[31][7]), .cin(adder_tree_stage_2[31][8]), .s(adder_tree_stage_3[31][8]), .cout());
full_adder stage3_fa24(.a(adder_tree_stage_2[31][9]), .b(adder_tree_stage_2[31][10]), .cin(adder_tree_stage_2[31][11]), .s(adder_tree_stage_3[31][9]), .cout());
full_adder stage3_fa25(.a(adder_tree_stage_2[31][12]), .b(adder_tree_stage_2[31][13]), .cin(adder_tree_stage_2[31][14]), .s(adder_tree_stage_3[31][10]), .cout());
full_adder stage3_fa26(.a(adder_tree_stage_2[31][15]), .b(adder_tree_stage_2[31][16]), .cin(adder_tree_stage_2[31][17]), .s(adder_tree_stage_3[31][11]), .cout());
assign adder_tree_stage_3[31][12] = adder_tree_stage_2[31][18];

// stage 4: reduce to 9
wire [8:0] adder_tree_stage_4 [31:0];
generate
    for (i = 0; i < 9; i = i + 1) begin : gen_adder_tree_stage_4_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_4_col
            assign adder_tree_stage_4[i][j] = adder_tree_stage_3[i][j];
        end
    end
endgenerate

// col 9
half_adder stage4_ha0(.a(adder_tree_stage_3[9][0]), .b(adder_tree_stage_3[9][1]), .s(adder_tree_stage_4[9][0]), .cout(adder_tree_stage_4[10][0]));
generate
    for (k = 1; k < 9; k = k + 1) begin : gen_adder_tree_stage_4_col_9
        assign adder_tree_stage_4[9][k] = adder_tree_stage_3[9][k+1];
    end
endgenerate

// col 10
half_adder stage4_ha1(.a(adder_tree_stage_3[10][0]), .b(adder_tree_stage_3[10][1]), .s(adder_tree_stage_4[10][1]), .cout(adder_tree_stage_4[11][0]));
full_adder stage4_fa0(.a(adder_tree_stage_3[10][2]), .b(adder_tree_stage_3[10][3]), .cin(adder_tree_stage_3[10][4]), .s(adder_tree_stage_4[10][2]), .cout(adder_tree_stage_4[11][1]));
generate
    for (k = 3; k < 9; k = k + 1) begin : gen_adder_tree_stage_4_col_10
        assign adder_tree_stage_4[10][k] = adder_tree_stage_3[10][k+2];
    end
endgenerate

// col 11
half_adder stage4_ha2(.a(adder_tree_stage_3[11][0]), .b(adder_tree_stage_3[11][1]), .s(adder_tree_stage_4[11][2]), .cout(adder_tree_stage_4[12][0]));
full_adder stage4_fa1(.a(adder_tree_stage_3[11][2]), .b(adder_tree_stage_3[11][3]), .cin(adder_tree_stage_3[11][4]), .s(adder_tree_stage_4[11][3]), .cout(adder_tree_stage_4[12][1]));
full_adder stage4_fa2(.a(adder_tree_stage_3[11][5]), .b(adder_tree_stage_3[11][6]), .cin(adder_tree_stage_3[11][7]), .s(adder_tree_stage_4[11][4]), .cout(adder_tree_stage_4[12][2]));
generate
    for (k = 5; k < 9; k = k + 1) begin : gen_adder_tree_stage_4_col_11
        assign adder_tree_stage_4[11][k] = adder_tree_stage_3[11][k+3];
    end
endgenerate

// col 12
half_adder stage4_ha3(.a(adder_tree_stage_3[12][0]), .b(adder_tree_stage_3[12][1]), .s(adder_tree_stage_4[12][3]), .cout(adder_tree_stage_4[13][0]));
full_adder stage4_fa3(.a(adder_tree_stage_3[12][2]), .b(adder_tree_stage_3[12][3]), .cin(adder_tree_stage_3[12][4]), .s(adder_tree_stage_4[12][4]), .cout(adder_tree_stage_4[13][1]));
full_adder stage4_fa4(.a(adder_tree_stage_3[12][5]), .b(adder_tree_stage_3[12][6]), .cin(adder_tree_stage_3[12][7]), .s(adder_tree_stage_4[12][5]), .cout(adder_tree_stage_4[13][2]));
full_adder stage4_fa5(.a(adder_tree_stage_3[12][8]), .b(adder_tree_stage_3[12][9]), .cin(adder_tree_stage_3[12][10]), .s(adder_tree_stage_4[12][6]), .cout(adder_tree_stage_4[13][3]));
generate
    for (k = 7; k < 9; k = k + 1) begin : gen_adder_tree_stage_4_col_12
        assign adder_tree_stage_4[12][k] = adder_tree_stage_3[12][k+4];
    end
endgenerate

// col 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
generate
    for (k = 13; k < 31; k = k + 1) begin : gen_adder_tree_stage_4_col_13_to_30
        full_adder stage4_fa6(.a(adder_tree_stage_3[k][0]), .b(adder_tree_stage_3[k][1]), .cin(adder_tree_stage_3[k][2]), .s(adder_tree_stage_4[k][4]), .cout(adder_tree_stage_4[k+1][0]));
        full_adder stage4_fa7(.a(adder_tree_stage_3[k][3]), .b(adder_tree_stage_3[k][4]), .cin(adder_tree_stage_3[k][5]), .s(adder_tree_stage_4[k][5]), .cout(adder_tree_stage_4[k+1][1]));
        full_adder stage4_fa8(.a(adder_tree_stage_3[k][6]), .b(adder_tree_stage_3[k][7]), .cin(adder_tree_stage_3[k][8]), .s(adder_tree_stage_4[k][6]), .cout(adder_tree_stage_4[k+1][2]));
        full_adder stage4_fa9(.a(adder_tree_stage_3[k][9]), .b(adder_tree_stage_3[k][10]), .cin(adder_tree_stage_3[k][11]), .s(adder_tree_stage_4[k][7]), .cout(adder_tree_stage_4[k+1][3]));
        assign adder_tree_stage_4[k][8] = adder_tree_stage_3[k][12];
    end
endgenerate

// col 31
full_adder stage4_fa10(.a(adder_tree_stage_3[31][0]), .b(adder_tree_stage_3[31][1]), .cin(adder_tree_stage_3[31][2]), .s(adder_tree_stage_4[31][4]), .cout());
full_adder stage4_fa11(.a(adder_tree_stage_3[31][3]), .b(adder_tree_stage_3[31][4]), .cin(adder_tree_stage_3[31][5]), .s(adder_tree_stage_4[31][5]), .cout());
full_adder stage4_fa12(.a(adder_tree_stage_3[31][6]), .b(adder_tree_stage_3[31][7]), .cin(adder_tree_stage_3[31][8]), .s(adder_tree_stage_4[31][6]), .cout());
full_adder stage4_fa13(.a(adder_tree_stage_3[31][9]), .b(adder_tree_stage_3[31][10]), .cin(adder_tree_stage_3[31][11]), .s(adder_tree_stage_4[31][7]), .cout());
assign adder_tree_stage_4[31][8] = adder_tree_stage_3[31][12];

// stage 5: reduce to 6
wire [5:0] adder_tree_stage_5 [31:0];
generate
    for (i = 0; i < 6; i = i + 1) begin : gen_adder_tree_stage_5_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_5_col
            assign adder_tree_stage_5[i][j] = adder_tree_stage_4[i][j];
        end
    end
endgenerate

// col 6
half_adder stage5_ha0(.a(adder_tree_stage_4[6][0]), .b(adder_tree_stage_4[6][1]), .s(adder_tree_stage_5[6][0]), .cout(adder_tree_stage_5[7][0]));
generate
    for (k = 1; k < 6; k = k + 1) begin : gen_adder_tree_stage_5_col_6
        assign adder_tree_stage_5[6][k] = adder_tree_stage_4[6][k+1];
    end
endgenerate

// col 7
half_adder stage5_ha1(.a(adder_tree_stage_4[7][0]), .b(adder_tree_stage_4[7][1]), .s(adder_tree_stage_5[7][1]), .cout(adder_tree_stage_5[8][0]));
full_adder stage5_fa0(.a(adder_tree_stage_4[7][2]), .b(adder_tree_stage_4[7][3]), .cin(adder_tree_stage_4[7][4]), .s(adder_tree_stage_5[7][2]), .cout(adder_tree_stage_5[8][1]));
generate
    for (k = 3; k < 6; k = k + 1) begin : gen_adder_tree_stage_5_col_7
        assign adder_tree_stage_5[7][k] = adder_tree_stage_4[7][k+2];
    end
endgenerate

// col 8
half_adder stage5_ha2(.a(adder_tree_stage_4[8][0]), .b(adder_tree_stage_4[8][1]), .s(adder_tree_stage_5[8][2]), .cout(adder_tree_stage_5[9][0]));
full_adder stage5_fa1(.a(adder_tree_stage_4[8][2]), .b(adder_tree_stage_4[8][3]), .cin(adder_tree_stage_4[8][4]), .s(adder_tree_stage_5[8][3]), .cout(adder_tree_stage_5[9][1]));
full_adder stage5_fa2(.a(adder_tree_stage_4[8][5]), .b(adder_tree_stage_4[8][6]), .cin(adder_tree_stage_4[8][7]), .s(adder_tree_stage_5[8][4]), .cout(adder_tree_stage_5[9][2]));
assign adder_tree_stage_5[8][5] = adder_tree_stage_4[8][8];


// col 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
generate
    for (k = 9; k < 31; k = k + 1) begin : gen_adder_tree_stage_5_col_9_to_30
        full_adder stage5_fa3(.a(adder_tree_stage_4[k][0]), .b(adder_tree_stage_4[k][1]), .cin(adder_tree_stage_4[k][2]), .s(adder_tree_stage_5[k][3]), .cout(adder_tree_stage_5[k+1][0]));
        full_adder stage5_fa4(.a(adder_tree_stage_4[k][3]), .b(adder_tree_stage_4[k][4]), .cin(adder_tree_stage_4[k][5]), .s(adder_tree_stage_5[k][4]), .cout(adder_tree_stage_5[k+1][1]));
        full_adder stage5_fa5(.a(adder_tree_stage_4[k][6]), .b(adder_tree_stage_4[k][7]), .cin(adder_tree_stage_4[k][8]), .s(adder_tree_stage_5[k][5]), .cout(adder_tree_stage_5[k+1][2]));
    end
endgenerate

// col 31
full_adder stage5_fa6(.a(adder_tree_stage_4[31][0]), .b(adder_tree_stage_4[31][1]), .cin(adder_tree_stage_4[31][2]), .s(adder_tree_stage_5[31][3]), .cout());
full_adder stage5_fa7(.a(adder_tree_stage_4[31][3]), .b(adder_tree_stage_4[31][4]), .cin(adder_tree_stage_4[31][5]), .s(adder_tree_stage_5[31][4]), .cout());
full_adder stage5_fa8(.a(adder_tree_stage_4[31][6]), .b(adder_tree_stage_4[31][7]), .cin(adder_tree_stage_4[31][8]), .s(adder_tree_stage_5[31][5]), .cout());

// stage 6: reduce to 4
wire [3:0] adder_tree_stage_6 [31:0];
generate
    for (i = 0; i < 4; i = i + 1) begin : gen_adder_tree_stage_6_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_6_col
            assign adder_tree_stage_6[i][j] = adder_tree_stage_5[i][j];
        end
    end
endgenerate

// col 4
half_adder stage6_ha0(.a(adder_tree_stage_5[4][0]), .b(adder_tree_stage_5[4][1]), .s(adder_tree_stage_6[4][0]), .cout(adder_tree_stage_6[5][0]));
generate
    for (k = 1; k < 4; k = k + 1) begin : gen_adder_tree_stage_6_col_4
        assign adder_tree_stage_6[4][k] = adder_tree_stage_5[4][k+1];
    end
endgenerate

// col 5
half_adder stage6_ha1(.a(adder_tree_stage_5[5][0]), .b(adder_tree_stage_5[5][1]), .s(adder_tree_stage_6[5][1]), .cout(adder_tree_stage_6[6][0]));
full_adder stage6_fa0(.a(adder_tree_stage_5[5][2]), .b(adder_tree_stage_5[5][3]), .cin(adder_tree_stage_5[5][4]), .s(adder_tree_stage_6[5][2]), .cout(adder_tree_stage_6[6][1]));
assign adder_tree_stage_6[5][3] = adder_tree_stage_5[5][5];

// col 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
generate
    for (k = 6; k < 31; k = k + 1) begin : gen_adder_tree_stage_6_col_6_to_30
        full_adder stage5_fa1(.a(adder_tree_stage_5[k][0]), .b(adder_tree_stage_5[k][1]), .cin(adder_tree_stage_5[k][2]), .s(adder_tree_stage_6[k][2]), .cout(adder_tree_stage_6[k+1][0]));
        full_adder stage5_fa2(.a(adder_tree_stage_5[k][3]), .b(adder_tree_stage_5[k][4]), .cin(adder_tree_stage_5[k][5]), .s(adder_tree_stage_6[k][3]), .cout(adder_tree_stage_6[k+1][1]));
    end
endgenerate

// col 31
full_adder stage6_fa3(.a(adder_tree_stage_5[31][0]), .b(adder_tree_stage_5[31][1]), .cin(adder_tree_stage_5[31][2]), .s(adder_tree_stage_6[31][2]), .cout());
full_adder stage6_fa4(.a(adder_tree_stage_5[31][3]), .b(adder_tree_stage_5[31][4]), .cin(adder_tree_stage_5[31][5]), .s(adder_tree_stage_6[31][3]), .cout());

// stage 7: reduce to 3
wire [2:0] adder_tree_stage_7 [31:0];
generate
    for (i = 0; i < 3; i = i + 1) begin : gen_adder_tree_stage_7_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_7_col
            assign adder_tree_stage_7[i][j] = adder_tree_stage_6[i][j];
        end
    end
endgenerate

// col 3
half_adder stage7_ha0(.a(adder_tree_stage_6[3][0]), .b(adder_tree_stage_6[3][1]), .s(adder_tree_stage_7[3][0]), .cout(adder_tree_stage_7[4][0]));
generate
    for (k = 1; k < 3; k = k + 1) begin : gen_adder_tree_stage_7_col_3
        assign adder_tree_stage_7[3][k] = adder_tree_stage_6[3][k+1];
    end
endgenerate

// col 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
generate
    for (k = 4; k < 31; k = k + 1) begin : gen_adder_tree_stage_7_col_4_to_30
        full_adder stage7_fa0(.a(adder_tree_stage_6[k][0]), .b(adder_tree_stage_6[k][1]), .cin(adder_tree_stage_6[k][2]), .s(adder_tree_stage_7[k][1]), .cout(adder_tree_stage_7[k+1][0]));
        assign adder_tree_stage_7[k][2] = adder_tree_stage_6[k][3];
    end
endgenerate

// col 31
full_adder stage7_fa1(.a(adder_tree_stage_6[31][0]), .b(adder_tree_stage_6[31][1]), .cin(adder_tree_stage_6[31][2]), .s(adder_tree_stage_7[31][1]), .cout());
assign adder_tree_stage_7[31][2] = adder_tree_stage_6[31][3];

// stage 8: reduce to 2
wire [1:0] adder_tree_stage_8 [31:0];
generate
    for (i = 0; i < 2; i = i + 1) begin : gen_adder_tree_stage_8_row
        for (j = 0; j <= i; j = j + 1) begin : gen_adder_tree_stage_8_col
            assign adder_tree_stage_8[i][j] = adder_tree_stage_7[i][j];
        end
    end
endgenerate

// col 2
half_adder stage8_ha0(.a(adder_tree_stage_7[2][0]), .b(adder_tree_stage_7[2][1]), .s(adder_tree_stage_8[2][0]), .cout(adder_tree_stage_8[3][0]));
assign adder_tree_stage_8[2][1] = adder_tree_stage_7[2][2];

// col 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30
generate
    for (k = 3; k < 31; k = k + 1) begin : gen_adder_tree_stage_8_col_3_to_30
        full_adder stage8_fa0(.a(adder_tree_stage_7[k][0]), .b(adder_tree_stage_7[k][1]), .cin(adder_tree_stage_7[k][2]), .s(adder_tree_stage_8[k][1]), .cout(adder_tree_stage_8[k+1][0]));
    end
endgenerate

// col 31
full_adder stage8_fa1(.a(adder_tree_stage_7[31][0]), .b(adder_tree_stage_7[31][1]), .cin(adder_tree_stage_7[31][2]), .s(adder_tree_stage_8[31][1]), .cout());

// final stage: adder
wire cout[30:0];
assign o_result[0] = adder_tree_stage_8[0][0];
half_adder final_ha0(.a(adder_tree_stage_8[1][0]), .b(adder_tree_stage_8[1][1]), .s(o_result[1]), .cout(cout[0]));
generate
    for (k = 2; k <= 31; k = k + 1) begin : adder_col_2_to_31
        full_adder final_fa0(.a(adder_tree_stage_8[k][0]), .b(adder_tree_stage_8[k][1]), .cin(cout[k-2]), .s(o_result[k]), .cout(cout[k-1]));
    end
endgenerate

endmodule

module full_adder(
	a,
	b,
	cin,
	s, cout
);

input a, b, cin;
output s, cout;

assign s = a ^ b ^ cin;
assign cout = (a & b) | (b & cin) | (a & cin);

endmodule

module half_adder(
	a,
	b,
	s,
	cout
);

input a, b;
output s, cout;

assign s = a ^ b;
assign cout = a & b;

endmodule