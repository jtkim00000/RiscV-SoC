interface stalling_unit_if (input bit clk);

    logic [31:0] Instr_F, Instr_D;
    logic Instr_MUX;

    clocking stalling_unit_cb @(negedge clk);
        default output #0;
        output Instr_F, Instr_D;
    endclocking : stalling_unit_cb

    clocking stalling_unit_cbm @(posedge clk);
        default input #1step;
        input Instr_F, Instr_D, Instr_MUX;
    endclocking : stalling_unit_cbm

    modport DUT (
        input Instr_F, Instr_D,
        output Instr_MUX
    );

    modport TEST (clocking stalling_unit_cb);

    modport MONITOR (clocking stalling_unit_cbm);

endinterface : stalling_unit_if