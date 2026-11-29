interface forwarding_unit_if (input bit clk);

    logic [31:0] Instr_E, Instr_M, Instr_W;
    logic REG_EN_M, REG_EN_W;
    logic [1:0] RS1_MUX, RS2_MUX;

    clocking forward_cb @(negedge clk);
        default output #0;
        output Instr_E, Instr_M, Instr_W, REG_EN_M, REG_EN_W;
    endclocking : forward_cb

    clocking forward_cbm @(posedge clk);
        default input #1step;
        input Instr_E, Instr_M, Instr_W, REG_EN_M, REG_EN_W, RS1_MUX, RS2_MUX;
    endclocking : forward_cbm

    modport DUT (
        input Instr_E, Instr_M, Instr_W, REG_EN_M, REG_EN_W,
        output RS1_MUX, RS2_MUX
    );

    modport TEST (clocking forward_cb);

    modport MONITOR (clocking forward_cbm);

endinterface : forwarding_unit_if