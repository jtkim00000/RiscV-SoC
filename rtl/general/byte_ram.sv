module byte_ram #(
    parameter int unsigned DEPTH = 512,
    parameter int unsigned ADDR_WIDTH =
        (DEPTH > 1) ? $clog2(DEPTH) : 1,
    parameter string INIT_FILE = "",
    // -1: file already contains this bank; 0..3: lane of one byte image.
    parameter int INIT_BANK = -1
) (
    input  logic                  clk,
    input  logic                  write_enable,
    input  logic [ADDR_WIDTH-1:0] addr,
    input  logic [7:0]            write_data,
    output logic [7:0]            read_data
);

    (* ram_style = "distributed" *)
    logic [7:0] memory [0:DEPTH-1];

    if (INIT_FILE != "" && INIT_BANK >= 0) begin : g_init_image
        // Initialization only: select this bank's bytes from the shared image.
        // There is still one clocked write port and one asynchronous read port.
        logic [7:0] image [0:4*DEPTH-1];

        initial begin
            if (INIT_BANK > 3)
                $fatal(1, "INIT_BANK must select byte lane 0..3");
            // Unspecified instructions are RV32I NOPs (00000013).
            for (int i = 0; i < 4*DEPTH; i++)
                image[i] = (i % 4 == 0) ? 8'h13 : 8'h00;

            $readmemh(INIT_FILE, image, 0, 4*DEPTH-1);
            for (int i = 0; i < DEPTH; i++)
                memory[i] = image[4*i + INIT_BANK];
        end
    end
    else begin : g_init_bank
        initial begin
            if (INIT_FILE != "")
                $readmemh(INIT_FILE, memory);
        end
    end

    always_ff @(posedge clk) begin
        if (write_enable)
            memory[addr] <= write_data;
    end

    assign read_data = memory[addr];

endmodule : byte_ram