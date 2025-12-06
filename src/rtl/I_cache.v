module I_cache(
    clk,
    proc_reset,
    proc_read,
    proc_write,
    proc_addr,
    proc_rdata,
    proc_wdata,
    proc_stall,
    mem_read,
    mem_write,
    mem_addr,
    mem_rdata,
    mem_wdata,
    mem_ready
);

parameter NOP = 32'h0000_0013;

//==== input/output definition ============================
input          clk;
// processor interface
input          proc_reset;
input          proc_read, proc_write;
input   [29:0] proc_addr;
input   [31:0] proc_wdata;
output         proc_stall;
output  [31:0] proc_rdata;
// memory interface
input  [127:0] mem_rdata;
input          mem_ready;
output         mem_read, mem_write;
output  [27:0] mem_addr;
output [127:0] mem_wdata;


//==== parameter definition ================================
parameter S_IDLE = 0;
parameter S_STALL_READ = 1;
parameter S_PREFETCH = 2;

//==== wire/reg definition ================================
wire    is_PCadd2 ;
wire    [31:0]  mem_rdata_32bit [0:3];
wire    [31:0]  mem_rdata_32bit_correct [0:3];
wire    [127:0] mem_rdata_correct;
reg     [127:0] data [0:15];
reg     [127:0] data_nxt ;//[0:7];
reg     [23:0]  tag [0:15];
reg     [23:0]  tag_nxt ;//[0:7];

integer i;
wire    [ 1: 0] input_block_offset;
wire    [ 3: 0] input_block_index, input_block_index_add1;
wire    [ 3: 0] write_index;
wire    [23: 0] input_tag;
reg     [ 1: 0] state, state_nxt;
reg     [15: 0] used, used_nxt;
reg     [27: 0] mem_addr_add1, mem_addr_add1_nxt;

wire    [127:0] debug_1, debug_2;
wire    [27:0] mem_next_wire;
//==== combinational circuit ==============================
assign is_PCadd2 = proc_write;
assign mem_rdata_32bit[0] = mem_rdata[0*32 +: 32];
assign mem_rdata_32bit[1] = mem_rdata[1*32 +: 32];
assign mem_rdata_32bit[2] = mem_rdata[2*32 +: 32];
assign mem_rdata_32bit[3] = mem_rdata[3*32 +: 32];
assign mem_rdata_32bit_correct[0] = {mem_rdata_32bit[0][ 7: 0],mem_rdata_32bit[0][15: 8],mem_rdata_32bit[0][23:16],mem_rdata_32bit[0][31:24]};
assign mem_rdata_32bit_correct[1] = {mem_rdata_32bit[1][ 7: 0],mem_rdata_32bit[1][15: 8],mem_rdata_32bit[1][23:16],mem_rdata_32bit[1][31:24]};
assign mem_rdata_32bit_correct[2] = {mem_rdata_32bit[2][ 7: 0],mem_rdata_32bit[2][15: 8],mem_rdata_32bit[2][23:16],mem_rdata_32bit[2][31:24]};
assign mem_rdata_32bit_correct[3] = {mem_rdata_32bit[3][ 7: 0],mem_rdata_32bit[3][15: 8],mem_rdata_32bit[3][23:16],mem_rdata_32bit[3][31:24]};

assign mem_rdata_correct = {mem_rdata_32bit_correct[3], mem_rdata_32bit_correct[2], mem_rdata_32bit_correct[1], mem_rdata_32bit_correct[0]};
assign debug_1 = data[input_block_index];
assign debug_2 = data[input_block_index_add1];
assign proc_rdata = (input_block_offset == 2'b11 && is_PCadd2 == 1'b1) ? {data[input_block_index_add1][15:0], data[input_block_index][127:112]} : (data[input_block_index] >> (32 * input_block_offset + (16 * is_PCadd2)));
// assign proc_stall = (state_nxt != S_IDLE) ? 1'b1 : 1'b0;
assign proc_stall = (state == S_IDLE || state == S_PREFETCH) ? 
                        (proc_read) ?
                            (used[input_block_index] == 0)?
                                1
                            :(tag[input_block_index] == input_tag)?
                                // ({input_block_offset,is_PCadd2} == 3'b111) ? 
                                (state == S_PREFETCH && used[input_block_index_add1] == 0)?
                                    1
                                :(input_block_offset == 2'b11 && is_PCadd2 == 1'b1) ? 
                                    (tag[input_block_index_add1] == mem_next_wire[27:4]) ?
                                        0
                                    :1
                                :0
                            :1
                        :0
                    :1;//(state == S_STALL_READ && mem_ready) ? 0 : 1; 
assign mem_read = (state == S_STALL_READ || state == S_PREFETCH) ? 1'b1 : 1'b0;
assign mem_addr = (state == S_PREFETCH) ? mem_addr_add1 : proc_addr[29:2];
assign mem_write = 1'b0;
assign mem_wdata = 127'd0;

assign input_block_offset   = proc_addr[ 1: 0];
assign input_block_index    = proc_addr[ 5: 2];
assign input_block_index_add1 = input_block_index + 4'd1;
assign input_tag            = proc_addr[29: 6];
assign write_index          = (state == S_PREFETCH) ? mem_addr_add1[3:0] : input_block_index;
assign mem_next_wire = proc_addr[29:2] + 28'd1;

always @(*) begin
    mem_addr_add1_nxt = mem_addr_add1;
    state_nxt = state;
    used_nxt = used;
    /*
    for (i = 0; i <= 7; i = i + 1) begin
        data_nxt[i] = data[i];
        //tag_nxt[i]  = tag[i];
    end
    */
    data_nxt = data[write_index];
    tag_nxt = tag[write_index];
    case (state)
        S_IDLE: begin
            if(proc_read) begin
                if(used[input_block_index] == 0) begin // cache block not used yet
                    // used_nxt[input_block_index] = 1;
                    state_nxt = S_STALL_READ;
                end
                else begin
                    if(tag[input_block_index] == input_tag) begin  // Read hit
                        if(used[input_block_index_add1] == 0) begin // cache block not used yet
                            // used_nxt[input_block_index + 1] = 1;
                            state_nxt = S_PREFETCH;
                            mem_addr_add1_nxt = mem_next_wire;
                        end
                        else if(tag[input_block_index_add1] == mem_next_wire[27:4]) begin  // Read hit
                            //do nothing
                        end
                        else begin
                            state_nxt = S_PREFETCH;
                            mem_addr_add1_nxt = mem_next_wire;
                        end
                    end
                    else begin
                        state_nxt = S_STALL_READ;
                    end
                end
            end
        end 
        S_PREFETCH: begin
            if(mem_ready) begin
                data_nxt = mem_rdata_correct;
                tag_nxt = mem_addr_add1[27:4];
                state_nxt = S_IDLE;
                used_nxt[mem_addr_add1[3:0]] = 1;
            end
        end
        S_STALL_READ: begin
            if(mem_ready) begin
                data_nxt = mem_rdata_correct;
                tag_nxt = input_tag;
                state_nxt = S_IDLE;
                used_nxt[write_index] = 1;
            end
        end
        default:
            state_nxt = state;
    endcase
end

//==== sequential circuit =================================
always@( posedge clk) begin
    if( proc_reset ) begin
        state   <= S_IDLE;
        used    <= 16'd0;
        mem_addr_add1   <= 28'd0;
        
        for (i = 0; i <= 15; i = i + 1) begin
            data[i] <= {4{NOP}};
            tag[i]  <= 24'd0;
        end
        
    end
    else begin
        state   <= state_nxt;
        used    <= used_nxt;
        mem_addr_add1   <= mem_addr_add1_nxt;
        data[write_index] <= data_nxt;
        tag[write_index]  <= tag_nxt;
        /*
        for (i = 0; i <= 7; i = i + 1) begin
            data[i] <= data_nxt[i];
            tag[i]  <= tag_nxt[i] ;
        end
        */
    end
end

endmodule
