interface if_id_if (input bit clk);

    logic enable;
    logic FLUSH_E;
    logic [31:0] Instr_F, Instr_D;
    logic [31:0] PC_F, PC_D;
    logic [31:0] PC_Plus_4_F, PC_Plus_4_D;

    clocking if_id_cb @(posedge clk);
        default input #1step output #0;
        output enable;
        input Instr_D, PC_D, PC_Plus_4_D;
        output FLUSH_E, Instr_F, PC_F, PC_Plus_4_F;
    endclocking : if_id_cb

    clocking if_id_cbm @(posedge clk);
        default input #1step;
        input enable;
        input FLUSH_E, Instr_F, PC_F, PC_Plus_4_F, Instr_D, PC_D, PC_Plus_4_D;
    endclocking : if_id_cbm

    modport DUT (
        input clk, enable, FLUSH_E, Instr_F, PC_F, PC_Plus_4_F,
        output Instr_D, PC_D, PC_Plus_4_D
    );

    modport TEST (clocking if_id_cb);

    modport MONITOR (clocking if_id_cbm);

endinterface : if_id_if