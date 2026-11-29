interface forwarding_unit_if (input bit clk);

    logic [31:0] Instr_E, Instr_M, Instr_W;
    logic REG_EN_M, REG_EN_W;
    logic [1:0] RS1_MUX, RS2_MUX;

    clocking forwarding_unit_cb @(negedge clk);
        default output #0;
        output Instr_E, Instr_M, Instr_W, REG_EN_M, REG_EN_W;
    endclocking : forwarding_unit_cb

    clocking forwarding_unit_cbm @(posedge clk);
        default input #1step;
        input Instr_E, Instr_M, Instr_W, REG_EN_M, REG_EN_W, RS1_MUX, RS2_MUX;
    endclocking : forwarding_unit_cbm

    modport DUT (
        input Instr_E, Instr_M, Instr_W, REG_EN_M, REG_EN_W,
        output RS1_MUX, RS2_MUX
    );

    modport TEST (clocking forwarding_unit_cb);

    modport MONITOR (clocking forwarding_unit_cbm);

endinterface : forwarding_unit_if