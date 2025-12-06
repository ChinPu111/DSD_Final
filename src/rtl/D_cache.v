module D_cache(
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
parameter S_IDLE = 2'd0;
parameter S_STALL_READ = 2'd1;
parameter S_STALL_WRITE = 2'd2;

//==== wire/reg definition ================================
reg     [127:0] data [0:15];                 // 2-way associative, {0-4,1-5,2-6,3-7}, 0~3 is the more recently used one
reg     [127:0] data_nxt [0:15];
reg     [24:0]  tag [0:15];
reg     [24:0]  tag_nxt [0:15];

integer i;
wire    [ 1: 0] input_block_offset;
wire    [ 2: 0] input_block_index;
wire    [24: 0] input_tag;
reg     [ 1: 0] state, state_nxt;
reg     [15: 0] dirty, dirty_nxt, used, used_nxt;
wire    [3:0] recent_idx, less_recent_idx;
wire    [127:0] data_recent, data_less_recent;
wire    less_recent_used, recent_used , used_check;
wire    hit_recent, hit_less_recent , hit;

//==== combinational circuit ==============================
assign recent_idx = {1'd0, input_block_index};
assign less_recent_idx = {1'd1, input_block_index};
assign recent_used = used[recent_idx];
assign less_recent_used = used[less_recent_idx];
assign hit_recent = (input_tag==tag[recent_idx]);
assign hit_less_recent = (input_tag==tag[less_recent_idx]);
assign hit = hit_recent || hit_less_recent;
assign used_check = recent_used || less_recent_used;

assign data_recent = data[recent_idx];
assign data_less_recent = data[less_recent_idx];
// assign proc_rdata = ((state == S_STALL_READ) ? mem_rdata : ((hit_less_recent && used[less_recent_idx]) ? data_less_recent : data_recent)) >> (32 * input_block_offset);
assign proc_rdata = ((state == S_STALL_READ) ? mem_rdata : (used[less_recent_idx] ? ((hit_less_recent) ? data_less_recent : data_recent) : data_recent)) >> (32 * input_block_offset);
// assign proc_stall = (state == S_IDLE && ) ? 1'b1 : ((state == S_STALL_READ && mem_ready == 1) ? 1'b0 : 1'b1);
// assign proc_stall = (state_nxt != S_IDLE) ? 1'b1 : 1'b0;
// assign proc_stall = (state == S_IDLE && (!used_check || !hit)) ? 1'b1 : ( (state == S_STALL_READ && mem_ready == 1) ? 1'b0 : 1'b1);

assign proc_stall = (state == S_IDLE) ? 
                        (proc_read || proc_write) ? 
                            (!less_recent_used)?
                                (recent_used)?
                                    (hit_recent)?
                                        0
                                    :1
                                :1
                            :(hit)?
                                0
                            :1    
                        : 0
                    :1;//(state == S_STALL_READ && mem_ready) ? 0 : 1;
                    
assign mem_read = (state == S_STALL_READ) ? 1'b1 : 1'b0;
assign mem_write = (state == S_STALL_WRITE) ? 1'b1 : 1'b0;
assign mem_addr = (state == S_STALL_READ) ? proc_addr[29:2] : {tag[less_recent_idx], input_block_index};
assign mem_wdata = data_less_recent;

assign input_block_offset = proc_addr[ 1: 0];
assign input_block_index  = proc_addr[ 4: 2];
assign input_tag          = proc_addr[29: 5];

always @(*) begin
    state_nxt = state;
    dirty_nxt = dirty;
    used_nxt = used;
    for (i = 0; i <= 15; i = i + 1) begin
        data_nxt[i] = data[i];
        tag_nxt[i]  = tag[i];
    end
    case (state)
        S_IDLE: begin
            if(proc_read) begin
                if(!less_recent_used) begin // (set used only 1 block) or (set is not used yet)
                    // used_nxt[recent_idx] = 1;
                    if(recent_used) begin
                        if(hit_recent) begin
                            // Do nothing
                        end
                        else begin
                            state_nxt = S_STALL_READ;
                        end
                    end
                    else begin
                        state_nxt = S_STALL_READ;
                    end
                end
                else begin  // both block in set are used
                    if(hit) begin  //Read hit
                        // Read hit -> do nothing
                    end
                    else begin // Read miss
                        if(dirty[less_recent_idx] == 1) begin
                            state_nxt = S_STALL_WRITE;
                        end
                        else begin
                            state_nxt = S_STALL_READ;
                        end
                    end
                end
            end
            else if(proc_write) begin
                if(!less_recent_used) begin // (set used only 1 block) or (set is not used yet)
                    // used_nxt[recent_idx] = 1;
                    if(recent_used) begin
                        if(hit_recent) begin
                            // if(proc_wdata == data_recent >> (32 * input_block_offset)) begin
                                
                            // end
                            // else begin
                            //     dirty_nxt[recent_idx] = 1;
                            //     data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                            // end
                            dirty_nxt[recent_idx] = 1;
                            data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                        end
                        else begin
                            state_nxt = S_STALL_READ;
                        end
                    end
                    else begin
                        state_nxt = S_STALL_READ;
                    end
                end
                else begin  // both block in set are used
                    if(hit_recent) begin        // Write hit the more recent block
                        // if(proc_wdata == data_recent >> (32 * input_block_offset)) begin
                            
                        // end
                        // else begin
                        //     dirty_nxt[recent_idx] = 1;
                        //     data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                        // end
                        dirty_nxt[recent_idx] = 1;
                        data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                    end
                    else if (hit_less_recent) begin  // Write hit the less recent block
                        data_nxt[less_recent_idx]   = data_recent;
                        data_nxt[recent_idx]   = data_less_recent;
                        tag_nxt[less_recent_idx]    = tag[recent_idx];
                        tag_nxt[recent_idx]    = tag[less_recent_idx];
                        dirty_nxt[less_recent_idx]  = dirty[recent_idx];
                        // dirty_nxt[recent_idx]  = dirty[less_recent_idx];
                        //no need to swap used since both = 1
                        // if(proc_wdata == data_less_recent >> (32 * input_block_offset)) begin
                            
                        // end
                        // else begin
                        //     dirty_nxt[recent_idx] = 1;
                        //     data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                        // end
                        dirty_nxt[recent_idx] = 1;
                        data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                    end
                    else begin  // write miss
                        if(dirty[less_recent_idx] == 1) begin
                            state_nxt = S_STALL_WRITE;
                        end
                        else begin
                            state_nxt = S_STALL_READ;
                        end
                    end
                end
            end
        end 
        S_STALL_READ: begin
            if(mem_ready) begin
                data_nxt[less_recent_idx]   = data_recent;
                tag_nxt[less_recent_idx]    = tag[recent_idx];
                dirty_nxt[less_recent_idx]  = dirty[recent_idx];
                used_nxt[less_recent_idx]   = used[recent_idx];

                data_nxt[recent_idx] = mem_rdata;
                tag_nxt[recent_idx] = input_tag;
                dirty_nxt[recent_idx] = 0;
                used_nxt[recent_idx] = 1;
                state_nxt = S_IDLE;
                if (proc_write) begin
                    // if(proc_wdata == mem_rdata >> (32*input_block_offset)) begin
                        
                    // end
                    // else begin
                    //     dirty_nxt[recent_idx] = 1;
                    //     data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                    // end
                    dirty_nxt[recent_idx] = 1;
                    data_nxt[recent_idx][32*input_block_offset +: 32] = proc_wdata;
                end
            end
        end
        S_STALL_WRITE: begin
            if(mem_ready) begin
                state_nxt = S_STALL_READ;
            end
        end
        default:
        state_nxt = state;
    endcase
end

//==== sequential circuit =================================
always@( posedge clk ) begin
    if( proc_reset ) begin
        state   <= S_IDLE;
        dirty   <= 16'd0;
        used    <= 16'd0;
        
        for (i = 0; i <= 15; i = i + 1) begin
            data[i] <= 128'd0;
            tag[i]  <= 25'd0 ;
        end
        
    end
    else begin
        state   <= state_nxt;
        dirty   <= dirty_nxt;
        used    <= used_nxt;
        for (i = 0; i <= 15; i = i + 1) begin
            data[i] <= data_nxt[i];
            tag[i]  <= tag_nxt[i] ;
        end
    end
end

endmodule
