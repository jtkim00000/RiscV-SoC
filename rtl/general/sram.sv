module sram #(
    parameter string INIT_FILE0 = "",
    parameter string INIT_FILE1 = "",
    parameter string INIT_FILE2 = "",
    parameter string INIT_FILE3 = "",
    // Optional complete little-endian byte image; takes priority over bank files.
    parameter string INIT_FILE = "",
    // Retain the original 2 KiB default for general SRAM users/testbenches.
    parameter int unsigned SIZE_BYTES = 2048
) (
    sram_if.DUT sramif
);

    localparam int unsigned BANK_DEPTH = SIZE_BYTES / 4;
    localparam int unsigned BANK_ADDR_WIDTH = (BANK_DEPTH > 1) ? $clog2(BANK_DEPTH) : 1;

    initial begin
        if (SIZE_BYTES < 8 || (SIZE_BYTES & (SIZE_BYTES - 1)) != 0)
            $fatal(1, "SRAM SIZE_BYTES must be a power of two and at least 8");
    end

    logic [BANK_ADDR_WIDTH-1:0] bank_addr [0:3];
    logic [3:0] bank_write_enable;
    logic [7:0] bank_write_data [0:3];
    logic [7:0] bank_read_data  [0:3];

    for (genvar bank = 0; bank < 4; bank++) begin : g_bank
        localparam string BANK_FILE =
            (bank == 0) ? INIT_FILE0 :
            (bank == 1) ? INIT_FILE1 :
            (bank == 2) ? INIT_FILE2 :
                        INIT_FILE3;

        byte_ram #(
            .DEPTH     (BANK_DEPTH),
            .INIT_FILE (INIT_FILE != "" ? INIT_FILE : BANK_FILE),
            .INIT_BANK (INIT_FILE != "" ? bank : -1)
        ) ram (
            .clk          (sramif.clk),
            .write_enable (bank_write_enable[bank]),
            .addr         (bank_addr[bank]),
            .write_data   (bank_write_data[bank]),
            .read_data    (bank_read_data[bank])
        );
    end

    logic sign_bit;

    always_comb begin : route_addresses
        for (int bank = 0; bank < 4; bank++) begin
            // Truncation wraps only at this instance's configured capacity.
            bank_addr[bank] = BANK_ADDR_WIDTH'(sramif.addr >> 2);

            if (bank < int'(sramif.addr[1:0]))
                bank_addr[bank] = bank_addr[bank] + 1'b1;
        end
    end

    always_comb begin : read_write
        int unsigned bank_index;
        sign_bit = 1'b0;


        for(integer i = 0; i < 4; ++i) begin
            bank_index = (int'(sramif.addr[1:0]) + i) % 4;

            if (i <= int'(sramif.num_bytes)) begin
                sramif.read_data[i*8 +: 8] = bank_read_data[bank_index];
                sign_bit = bank_read_data[bank_index][7];
            end
            else if (sramif.sz)
                sramif.read_data[i*8 +: 8] = {8{sign_bit}};
            else
                sramif.read_data[i*8 +: 8] = 8'h00;
        end

        for (int i = 0; i < 4; i++) begin
            bank_index = (int'(sramif.addr[1:0]) + i) % 4;

            bank_write_data[bank_index] = sramif.write_data[i*8 +: 8];

            bank_write_enable[bank_index] = sramif.write_enable && (i <= int'(sramif.num_bytes));
        end

    end

endmodule : sram