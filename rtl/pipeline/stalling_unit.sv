module stalling_unit (stalling_unit_if.DUT stalling_unit_if);

    always_comb begin
        if(stalling_unit_if.Instr_D[6:0] == 7'b0000011 && (stalling_unit_if.Instr_D[11:7] == stalling_unit_if.Instr_F[19:15] || stalling_unit_if.Instr_D[11:7] == stalling_unit_if.Instr_F[24:20]) && stalling_unit_if.Instr_D[11:7] != 5'd0)
            stalling_unit_if.Instr_MUX = 1'b1;
        else
            stalling_unit_if.Instr_MUX = 1'b0;
    end

endmodule : stalling_unit