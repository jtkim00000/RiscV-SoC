module stalling_unit (stalling_unit_if.DUT stalling_unit_if);

    logic load;
    logic rs1_match;
    logic rs2_match;

    always_comb begin

        load = ((stalling_unit_if.Instr_D[6:0] == 7'b0000011) && stalling_unit_if.Instr_D[11:7] != 5'd0);
        rs1_match = (stalling_unit_if.Instr_D[11:7] == stalling_unit_if.Instr_F[19:15] && stalling_unit_if.Instr_F[6:0] != 7'b1101111 && stalling_unit_if.Instr_F[6:0] != 7'b0110111 && stalling_unit_if.Instr_F[6:0] != 7'b0010111);
        rs2_match = (stalling_unit_if.Instr_D[11:7] == stalling_unit_if.Instr_F[24:20] && (stalling_unit_if.Instr_F[6:0] == 7'b0110011 || stalling_unit_if.Instr_F[6:0] == 7'b0100011 || stalling_unit_if.Instr_F[6:0] == 7'b1100011));

        if(load && (rs1_match || rs2_match))
            stalling_unit_if.Instr_MUX = 1'b1;
        else
            stalling_unit_if.Instr_MUX = 1'b0;
    end

endmodule : stalling_unit