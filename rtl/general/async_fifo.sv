module async_fifo #(
    parameter int DATA_WIDTH = 7,
    parameter int ADDR_WIDTH = 1
) (async_fifo_if.DUT fifo_if);
    localparam int DEPTH = 1 << ADDR_WIDTH;
    // Inverting the top TWO Gray bits represents a full-buffer separation.
    localparam logic [ADDR_WIDTH:0] FULL_MASK = {2'b11, {(ADDR_WIDTH-1){1'b0}}};
    initial begin
        if(DATA_WIDTH < 1 || ADDR_WIDTH < 1)
            $fatal(1,"FIFO width must be positive and ADDR_WIDTH at least one");
        if(fifo_if.DATA_WIDTH != DATA_WIDTH)
            $fatal(1,"FIFO module/interface DATA_WIDTH must match");
    end

    (* ram_style = "distributed" *) logic [DATA_WIDTH-1:0] memory [0:DEPTH-1];
    logic reset_n, write_local_reset_n, read_local_reset_n;
    (* ASYNC_REG = "TRUE" *) logic [1:0] write_reset_pipe, read_reset_pipe;
    // Either input reset flushes the entire FIFO. Both endpoints must also
    // reset their transaction/ownership state; queued entries are discarded.
    assign reset_n = fifo_if.write_reset_n && fifo_if.read_reset_n;
    assign write_local_reset_n = write_reset_pipe[1];
    assign read_local_reset_n = read_reset_pipe[1];
    always_ff @(posedge fifo_if.write_clk or negedge reset_n) begin
        if(!reset_n) write_reset_pipe <= '0;
        else write_reset_pipe <= {write_reset_pipe[0],1'b1};
    end
    always_ff @(posedge fifo_if.read_clk or negedge reset_n) begin
        if(!reset_n) read_reset_pipe <= '0;
        else read_reset_pipe <= {read_reset_pipe[0],1'b1};
    end

    logic [ADDR_WIDTH:0] write_pointer, read_pointer;
    logic [ADDR_WIDTH:0] write_pointer_next, read_pointer_next;
    (* KEEP = "TRUE" *) logic [ADDR_WIDTH:0] write_gray, read_gray;
    logic [ADDR_WIDTH:0] write_gray_next, read_gray_next;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] write_gray_meta, write_gray_sync;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] read_gray_meta, read_gray_sync;
    logic full, empty, write_fire, read_fire;

    assign fifo_if.write_ready = write_local_reset_n && !full;
    assign fifo_if.read_valid = read_local_reset_n && !empty;
    assign write_fire = fifo_if.write_valid && fifo_if.write_ready;
    assign read_fire = fifo_if.read_valid && fifo_if.read_ready;
    assign write_pointer_next = write_pointer + write_fire;
    assign read_pointer_next = read_pointer + read_fire;
    assign write_gray_next = write_pointer_next ^ (write_pointer_next >> 1);
    assign read_gray_next = read_pointer_next ^ (read_pointer_next >> 1);
    // First-word fall-through: the head stays stable until valid && ready.
    assign fifo_if.read_data = fifo_if.read_valid ? memory[read_pointer[ADDR_WIDTH-1:0]] : '0;
    always_ff @(posedge fifo_if.write_clk) begin
        if(write_fire) memory[write_pointer[ADDR_WIDTH-1:0]] <= fifo_if.write_data;
    end
    always_ff @(posedge fifo_if.write_clk or negedge write_local_reset_n) begin
        if(!write_local_reset_n) begin
            write_pointer <= '0; write_gray <= '0; full <= 0;
            read_gray_meta <= '0; read_gray_sync <= '0;
        end else begin
            write_pointer <= write_pointer_next;
            write_gray <= write_gray_next;
            full <= (write_gray_next == (read_gray_sync ^ FULL_MASK));
            read_gray_meta <= read_gray;
            read_gray_sync <= read_gray_meta;
        end
    end
    always_ff @(posedge fifo_if.read_clk or negedge read_local_reset_n) begin
        if(!read_local_reset_n) begin
            read_pointer <= '0; read_gray <= '0; empty <= 1;
            write_gray_meta <= '0; write_gray_sync <= '0;
        end else begin
            read_pointer <= read_pointer_next;
            read_gray <= read_gray_next;
            empty <= (read_gray_next == write_gray_sync);
            write_gray_meta <= write_gray;
            write_gray_sync <= write_gray_meta;
        end
    end
endmodule : async_fifo
