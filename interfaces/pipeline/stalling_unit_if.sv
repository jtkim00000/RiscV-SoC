interface stalling_unit_if (input bit clk);

    logic [31:0] Instr_F, Instr_D;
    logic Instr_MUX;

    clocking stall_cb @(negedge clk);
        default output #0;
        output Instr_F, Instr_D;
    endclocking : stall_cb

    clocking stall_cbm @(posedge clk);
        default input #1step;
        input Instr_F, Instr_D, Instr_MUX;
    endclocking : stall_cbm

    modport DUT (
        input Instr_F, Instr_D,
        output Instr_MUX
    );

    modport TEST (clocking stall_cb);

    modport MONITOR (clocking stall_cbm);

endinterface : stalling_unit_if