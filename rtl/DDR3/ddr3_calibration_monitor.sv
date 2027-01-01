module ddr3_calibration_monitor (
    input logic debug_clk,
    input logic ui_clk,
    input logic reset,
    input logic [15:0] async_status,
    input logic [31:0] calibration_flags,
    input logic [6:0] calibration_state,
    output logic [15:0] status,
    output logic [31:0] sample_flags,
    output logic [6:0] sample_state,
    output logic [15:0] sample_count,
    output logic sample_valid
);
    // Debug-only CDC: clocks/reset can fail independently of DDR calibration.
    (* ASYNC_REG = "TRUE" *) logic [1:0] debug_reset_pipe = '0;
    (* ASYNC_REG = "TRUE" *) logic [1:0] ui_reset_pipe = '0;
    wire debug_reset_n = debug_reset_pipe[1];
    wire ui_reset_n = ui_reset_pipe[1];

    always_ff @(posedge debug_clk or posedge reset) begin
        if (reset) debug_reset_pipe <= '0;
        else debug_reset_pipe <= {debug_reset_pipe[0], 1'b1};
    end
    always_ff @(posedge ui_clk or posedge reset) begin
        if (reset) ui_reset_pipe <= '0;
        else ui_reset_pipe <= {ui_reset_pipe[0], 1'b1};
    end

    (* ASYNC_REG = "TRUE" *) logic [15:0] status_meta;
    (* ASYNC_REG = "TRUE" *) logic [15:0] status_sync;
    (* ASYNC_REG = "TRUE" *) logic request_meta, request_sync;
    (* ASYNC_REG = "TRUE" *) logic ack_meta, ack_sync;
    logic request_toggle, ack_toggle, pending;
    logic [38:0] ui_snapshot;
    assign status = status_sync;

    // Status bits are independent levels. State/flags use the coherent snapshot below.
    always_ff @(posedge debug_clk) begin
        if (!debug_reset_n) begin
            status_meta <= '0;
            status_sync <= '0;
            ack_meta <= 1'b0;
            ack_sync <= 1'b0;
        end else begin
            status_meta <= async_status;
            status_sync <= status_meta;
            ack_meta <= ack_toggle;
            ack_sync <= ack_meta;
        end
    end

    always_ff @(posedge ui_clk) begin
        if (!ui_reset_n) begin
            request_meta <= 1'b0;
            request_sync <= 1'b0;
        end else begin
            request_meta <= request_toggle;
            request_sync <= request_meta;
        end
    end

    // Payload is held until the debug side consumes it and requests another sample.
    always_ff @(posedge ui_clk) begin
        if (!ui_reset_n) begin
            ui_snapshot <= '0;
            ack_toggle <= 1'b0;
        end else if (request_sync != ack_toggle) begin
            ui_snapshot <= {calibration_state, calibration_flags};
            ack_toggle <= request_sync;
        end
    end

    always_ff @(posedge debug_clk) begin
        if (!debug_reset_n) begin
            request_toggle <= 1'b0;
            pending <= 1'b0;
            sample_flags <= '0;
            sample_state <= '0;
            sample_count <= '0;
            sample_valid <= 1'b0;
        end else if (!pending) begin
            request_toggle <= !request_toggle;
            pending <= 1'b1;
        end else if (ack_sync == request_toggle) begin
            {sample_state, sample_flags} <= ui_snapshot;
            sample_count <= sample_count + 1'b1;
            sample_valid <= 1'b1;
            pending <= 1'b0;
        end
    end
endmodule : ddr3_calibration_monitor
