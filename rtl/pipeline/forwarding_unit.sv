module forwarding_unit (forwarding_unit_if.DUT forwarding_unit_if);

    always_comb begin
        if (forwarding_unit_if.REG_EN_M && forwarding_unit_if.Instr_M[11:7] == forwarding_unit_if.Instr_E[19:15] && forwarding_unit_if.Instr_M[11:7] != 5'd0)
            forwarding_unit_if.RS1_MUX = 2'b01;
        else if (forwarding_unit_if.REG_EN_W && forwarding_unit_if.Instr_W[11:7] == forwarding_unit_if.Instr_E[19:15] && forwarding_unit_if.Instr_W[11:7] != 5'd0)
            forwarding_unit_if.RS1_MUX = 2'b10;
        else
            forwarding_unit_if.RS1_MUX = 2'b00;

        if (forwarding_unit_if.REG_EN_M && forwarding_unit_if.Instr_M[11:7] == forwarding_unit_if.Instr_E[24:20] && forwarding_unit_if.Instr_M[11:7] != 5'd0)
            forwarding_unit_if.RS2_MUX = 2'b01;
        else if (forwarding_unit_if.REG_EN_W && forwarding_unit_if.Instr_W[11:7] == forwarding_unit_if.Instr_E[24:20] && forwarding_unit_if.Instr_W[11:7] != 5'd0)
            forwarding_unit_if.RS2_MUX = 2'b10;
        else
            forwarding_unit_if.RS2_MUX = 2'b00;
    end

endmodule : forwarding_unit