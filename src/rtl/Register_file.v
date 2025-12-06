module Register_file (	
    clk  ,
    RST_N,
    WEN  ,
    RW   ,
    busW ,
    RX   ,
    RY   ,
    busX ,
    busY
);

input clk, RST_N;
input WEN;
input  [4:0] RW, RX, RY;
input  [31:0] busW;
output [31:0] busX, busY;

reg [31:0] registers [0:31];
reg [31:0] registers_nxt; 

assign busX = registers[RX];
assign busY = registers[RY];

always @(*) begin
    if (RW == 0) registers_nxt = 32'd0;
    else if(WEN) registers_nxt = busW;
    else registers_nxt = registers[RW];
end

integer i;

always @(posedge clk) begin
    if(!RST_N) begin
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] <= 32'd0;
        end
    end
    else begin
        registers[RW] <= registers_nxt;
    end
end

endmodule
