module cpu #(
    parameter string INIT_FILE0 = "",
    parameter string INIT_FILE1 = "",
    parameter string INIT_FILE2 = "",
    parameter string INIT_FILE3 = "",
    parameter string INIT_FILE = "",
    parameter int unsigned INSTRUCTION_BYTES = 8192
) (
    input bit clk,
    input bit reset,
    // DDR3 wrapper interface (ui_clk domain)
    input logic ui_clk,
    input logic ddr_reset_n,
    input logic init_calib_complete,
    output logic req_valid,
    input logic req_ready,
    output logic req_write,
    output logic [23:0] req_word_addr,
    output logic [63:0] req_wdata,
    output logic [7:0] req_wstrb,
    input logic rsp_valid,
    output logic rsp_ready,
    input logic [63:0] rsp_rdata,
    input logic rsp_error,
    output logic memory_error
);

    // ========================================
    //  Central Processing Unit
    // ========================================

    /*
        This file contains the interface and
        module instantiations and wiring 
        connections between them. 

        The cpu includes a 5-stage pipelined
        datapath with IF/ID/EX/MEM/WB stages.
        There is also a forwarding and stalling
        unit added to resolve pipeline hazards.
        Most other components and all other
        "significant" components (excluding
        muxes) are shared with the single cycle 
        datapath. This code is probably hard
        to read without documention :)

        Datapath documentation can be found at:
        
        * RiscV-SoC/docs/cpu-datapath.pdf *

    */

    // A DDR reset also restarts the CPU, discarding any outstanding access.
    logic cpu_reset;
    logic memory_reset_request;
    (* ASYNC_REG = "TRUE" *) logic [1:0] memory_reset_pipe = 2'b11;

    assign memory_reset_request = reset || !ddr_reset_n;
    always_ff @(posedge clk or posedge memory_reset_request) begin
        if (memory_reset_request)
            memory_reset_pipe <= 2'b11;
        else
            memory_reset_pipe <= {memory_reset_pipe[0], 1'b0};
    end
    assign cpu_reset = memory_reset_pipe[1];

    logic mem_stall;
    logic pipeline_enable;

    // ========================================
    //  INSTANTIATING INTERFACES
    // ========================================

    // ========================================
    //  INSTRUCTION FETCH

    pc_if program_counter_if (.clk(clk));

    sram_if instruction_memory_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(2)
    ) instr_mux_if (.clk(clk));

    adder_if pc_plus4_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(4)
    ) pc_mux_if (.clk(clk));

    if_id_if if_id_if (.clk(clk));

    // ========================================
    //  INSTRUCTION DECODE

    register_file_if register_file_if (.clk(clk));

    immediate_generator_if immediate_generator_if (.clk(clk));

    control_unit_if control_unit_if (.clk(clk));

    stalling_unit_if stalling_unit_if (.clk(clk));

    id_ex_if id_ex_if (.clk(clk));

    // ========================================
    //  EXECUTE

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(3)
    ) forward_mux1_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(3)
    ) forward_mux2_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(2)
    ) alu_mux1_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(2)
    ) alu_mux2_if (.clk(clk));

    alu_if alu_if (.clk(clk));

    adder_if pc_adder_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(2)
    ) jump_mux_if (.clk(clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(2)
    ) jalr_mux_if (.clk(clk));

    mul_if mul_if (.clk(clk));

    ex_mem_if ex_mem_if (.clk(clk));

    // ========================================
    //  MEMORY

    memory_access_unit_if memory_access_unit_if (.clk(clk));

    ddr3_clock_domain_if ddr3_clock_domain_if (.clk_100Mhz(clk), .ui_clk(ui_clk));

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(5)
    ) reg_mux_m_if (.clk(clk));

    mem_wb_if mem_wb_if (.clk(clk));

    // ========================================
    //  WRITEBACK

    mux_if #(
        .DATA_WIDTH(32),
        .INPUT_WIDTH(5)
    ) reg_mux_w_if (.clk(clk));

    forwarding_unit_if forwarding_unit_if (.clk(clk));

    // ========================================





    // ========================================
    //  INSTANTIATING MODULES
    // ========================================

    // ========================================
    //  INSTRUCTION FETCH

    pc program_counter (program_counter_if.DUT);
    
    sram #(
        .INIT_FILE0(INIT_FILE0),
        .INIT_FILE1(INIT_FILE1),
        .INIT_FILE2(INIT_FILE2),
        .INIT_FILE3(INIT_FILE3),
        .INIT_FILE(INIT_FILE),
        .SIZE_BYTES(INSTRUCTION_BYTES)
    ) instruction_memory (instruction_memory_if.DUT);

    mux instr_mux (instr_mux_if.DUT);

    adder pc_plus4 (pc_plus4_if.DUT);

    mux pc_mux (pc_mux_if.DUT);

    if_id if_id (if_id_if.DUT);

    // ========================================
    //  INSTRUCTION DECODE

    register_file register_file (register_file_if.DUT);

    immediate_generator immediate_generator (immediate_generator_if.DUT);

    control_unit control_unit (control_unit_if.DUT);

    stalling_unit stalling_unit (stalling_unit_if.DUT);

    id_ex id_ex (id_ex_if.DUT);

    // ========================================
    //  EXECUTE

    mux forward_mux1 (forward_mux1_if.DUT);

    mux forward_mux2 (forward_mux2_if.DUT);

    mux alu_mux1 (alu_mux1_if.DUT);

    mux alu_mux2 (alu_mux2_if.DUT);

    alu alu (alu_if.DUT);
    
    adder pc_adder (pc_adder_if.DUT);
    
    logic FLUSH_E;

    mux jump_mux (jump_mux_if.DUT);

    mux jalr_mux (jalr_mux_if.DUT);

    mul mul (mul_if.DUT);

    ex_mem ex_mem (ex_mem_if.DUT);

    // ========================================
    //  MEMORY

    memory_access_unit memory_access_unit (memory_access_unit_if.DUT);

    ddr3_clock_domain ddr3_clock_domain (ddr3_clock_domain_if.DUT);

    mux reg_mux_m (reg_mux_m_if.DUT);

    mem_wb mem_wb (mem_wb_if.DUT);

    // ========================================
    //  WRITEBACK

    mux reg_mux_w (reg_mux_w_if.DUT);

    forwarding_unit forwarding_unit (forwarding_unit_if.DUT);

    // ========================================





    // ========================================
    //  WIRING CONNECTIONS
    // ========================================

    // Pipeline Enable
    assign mem_stall = memory_access_unit_if.mem_stall;
    assign pipeline_enable = !mem_stall;

    // ========================================
    //  INSTRUCTION FETCH

    // Program Counter
    assign program_counter_if.enable = pipeline_enable;
    assign program_counter_if.reset = cpu_reset;
    assign program_counter_if.write_data = pc_mux_if.data_out;

    // Instruction Memory
    assign instruction_memory_if.write_enable = 1'b0; // temporary
    assign instruction_memory_if.sz = 1'b0;
    assign instruction_memory_if.num_bytes = 2'b11;
    assign instruction_memory_if.addr = program_counter_if.read_data;
    assign instruction_memory_if.write_data = 32'd0; // temporary

    // Instr Mux
    assign instr_mux_if.data_in = {32'h00000013, instruction_memory_if.read_data};
    assign instr_mux_if.sel = stalling_unit_if.Instr_MUX;

    // Program Counter Address Adder
    assign pc_plus4_if.a = 32'd4;
    assign pc_plus4_if.b = program_counter_if.read_data;

    // PC Mux
    assign pc_mux_if.data_in = {jump_mux_if.data_out, jump_mux_if.data_out, program_counter_if.read_data, pc_plus4_if.s};
    assign pc_mux_if.sel = {FLUSH_E, stalling_unit_if.Instr_MUX};

    // IF_ID Register
    assign if_id_if.enable = pipeline_enable;
    assign if_id_if.FLUSH_E = FLUSH_E;
    assign if_id_if.Instr_F = instr_mux_if.data_out;
    assign if_id_if.PC_F = program_counter_if.read_data;
    assign if_id_if.PC_Plus_4_F = pc_plus4_if.s;

    // ========================================
    //  INSTRUCTION DECODE

    // Register File
    assign register_file_if.write_enable = !cpu_reset && pipeline_enable && mem_wb_if.REG_EN_W;
    assign register_file_if.rs1_addr = if_id_if.Instr_D[19:15];
    assign register_file_if.rs2_addr = if_id_if.Instr_D[24:20];
    assign register_file_if.write_addr = mem_wb_if.Instr_W[11:7];
    assign register_file_if.write_data = reg_mux_w_if.data_out;

    // Immediate Generator
    assign immediate_generator_if.instruction = if_id_if.Instr_D;

    // Control Unit
    assign control_unit_if.instr = if_id_if.Instr_D;

    // Stalling Unit
    assign stalling_unit_if.Instr_F = instruction_memory_if.read_data;
    assign stalling_unit_if.Instr_D = if_id_if.Instr_D;

    // ID_EX Register
    assign id_ex_if.enable = pipeline_enable;
    assign id_ex_if.FLUSH_E = FLUSH_E;
    assign id_ex_if.PC_D = if_id_if.PC_D;
    assign id_ex_if.Instr_D = if_id_if.Instr_D;
    assign id_ex_if.Imm_D = immediate_generator_if.immediate;
    assign id_ex_if.RS1_D = register_file_if.rs1;
    assign id_ex_if.RS2_D = register_file_if.rs2;
    assign id_ex_if.PC_Plus_4_D = if_id_if.PC_Plus_4_D;
    assign id_ex_if.REG_MUX_D = control_unit_if.regmux;
    assign id_ex_if.REG_EN_D = control_unit_if.reg_en;
    assign id_ex_if.WE_D = control_unit_if.we;
    assign id_ex_if.SZ_D = control_unit_if.sz;
    assign id_ex_if.NUM_BYTES_D = control_unit_if.num_bytes;
    assign id_ex_if.JUMP_D = control_unit_if.jump;
    assign id_ex_if.JALR_D = control_unit_if.jalr;
    assign id_ex_if.ALU_SEL_D = control_unit_if.alu_sel;
    assign id_ex_if.ALUMUX1_D = control_unit_if.alumux1;
    assign id_ex_if.ALUMUX2_D = control_unit_if.alumux2;
    assign id_ex_if.BR_EN_D = control_unit_if.br_en;
    assign id_ex_if.MUL_SEL_D = control_unit_if.mul_sel;

    // ========================================
    //  EXECUTE

    // Forwarding Mux 1
    assign forward_mux1_if.data_in = {reg_mux_w_if.data_out, reg_mux_m_if.data_out, id_ex_if.RS1_E};
    assign forward_mux1_if.sel = forwarding_unit_if.RS1_MUX;

    // Forwarding Mux 2
    assign forward_mux2_if.data_in = {reg_mux_w_if.data_out, reg_mux_m_if.data_out, id_ex_if.RS2_E};
    assign forward_mux2_if.sel = forwarding_unit_if.RS2_MUX;

    // ALU Mux 1
    assign alu_mux1_if.data_in = {forward_mux1_if.data_out, id_ex_if.PC_E};
    assign alu_mux1_if.sel = id_ex_if.ALUMUX1_E;

    // ALU Mux 2
    assign alu_mux2_if.data_in = {id_ex_if.Imm_E, forward_mux2_if.data_out};
    assign alu_mux2_if.sel = id_ex_if.ALUMUX2_E;

    // Arithmetic Logic Unit
    assign alu_if.a = alu_mux1_if.data_out;
    assign alu_if.b = alu_mux2_if.data_out;
    assign alu_if.sel = id_ex_if.ALU_SEL_E;

    // PC Address Adder
    assign pc_adder_if.a = id_ex_if.Imm_E;
    assign pc_adder_if.b = id_ex_if.PC_E;

    // Pipeline Register Flushing
    assign FLUSH_E = cpu_reset || (pipeline_enable && (id_ex_if.JUMP_E || (alu_if.s[0] && id_ex_if.BR_EN_E)));

    // Jump Mux
    assign jump_mux_if.data_in = {jalr_mux_if.data_out, pc_adder_if.s};
    assign jump_mux_if.sel = id_ex_if.JUMP_E;

    // Jalr Mux
    assign jalr_mux_if.data_in = {{alu_if.s[31:1], 1'b0}, alu_if.s};
    assign jalr_mux_if.sel = id_ex_if.JALR_E;

    // Multiply Unit
    assign mul_if.sel = id_ex_if.MUL_SEL_E;
    assign mul_if.rs1 = forward_mux1_if.data_out;
    assign mul_if.rs2 = forward_mux2_if.data_out;

    // EX_MEM Register
    assign ex_mem_if.enable = cpu_reset || pipeline_enable;
    assign ex_mem_if.Instr_E = id_ex_if.Instr_E;
    assign ex_mem_if.Imm_E = id_ex_if.Imm_E;
    assign ex_mem_if.ALU_E = alu_if.s;
    assign ex_mem_if.MUL_E = mul_if.data_out;
    assign ex_mem_if.RS2_E = forward_mux2_if.data_out;
    assign ex_mem_if.PC_Plus_4_E = id_ex_if.PC_Plus_4_E;
    assign ex_mem_if.REG_MUX_E = id_ex_if.REG_MUX_E;
    assign ex_mem_if.REG_EN_E = !cpu_reset && id_ex_if.REG_EN_E;
    assign ex_mem_if.WE_E = !cpu_reset && id_ex_if.WE_E;
    assign ex_mem_if.SZ_E = id_ex_if.SZ_E;
    assign ex_mem_if.NUM_BYTES_E = id_ex_if.NUM_BYTES_E;

    // ========================================
    //  MEMORY

    // Memory Access Unit
    assign memory_access_unit_if.reset_n = !cpu_reset;
    assign memory_access_unit_if.load = !cpu_reset && (ex_mem_if.Instr_M[6:0] == 7'b0000011);
    assign memory_access_unit_if.store = !cpu_reset && ex_mem_if.WE_M;
    assign memory_access_unit_if.addr = ex_mem_if.ALU_M;
    assign memory_access_unit_if.write_data = ex_mem_if.RS2_M;
    assign memory_access_unit_if.num_bytes = ex_mem_if.NUM_BYTES_M;
    assign memory_access_unit_if.sz = ex_mem_if.SZ_M;
    assign memory_access_unit_if.init_calib_complete = ddr3_clock_domain_if.cpu_init_calib_complete;
    assign memory_access_unit_if.req_ready = ddr3_clock_domain_if.cpu_req_ready;
    assign memory_access_unit_if.rsp_valid = ddr3_clock_domain_if.cpu_rsp_valid;
    assign memory_access_unit_if.rsp_rdata = ddr3_clock_domain_if.cpu_rsp_rdata;
    assign memory_access_unit_if.rsp_error = ddr3_clock_domain_if.cpu_rsp_error;

    // Clock Domain Bridge
    assign ddr3_clock_domain_if.cpu_reset_n = !cpu_reset;
    assign ddr3_clock_domain_if.cpu_req_valid = memory_access_unit_if.req_valid;
    assign ddr3_clock_domain_if.cpu_req_write = memory_access_unit_if.req_write;
    assign ddr3_clock_domain_if.cpu_req_word_addr = memory_access_unit_if.req_word_addr;
    assign ddr3_clock_domain_if.cpu_req_wdata = memory_access_unit_if.req_wdata;
    assign ddr3_clock_domain_if.cpu_req_wstrb = memory_access_unit_if.req_wstrb;
    assign ddr3_clock_domain_if.cpu_rsp_ready = memory_access_unit_if.rsp_ready;
    assign ddr3_clock_domain_if.ui_reset_n = ddr_reset_n && !reset;
    assign ddr3_clock_domain_if.ddr_init_calib_complete = init_calib_complete;
    assign ddr3_clock_domain_if.ddr_req_ready = req_ready;
    assign ddr3_clock_domain_if.ddr_rsp_valid = rsp_valid;
    assign ddr3_clock_domain_if.ddr_rsp_rdata = rsp_rdata;
    assign ddr3_clock_domain_if.ddr_rsp_error = rsp_error;

    // DDR3 Wrapper Port Connections (ui_clk domain)
    assign req_valid = ddr3_clock_domain_if.ddr_req_valid;
    assign req_write = ddr3_clock_domain_if.ddr_req_write;
    assign req_word_addr = ddr3_clock_domain_if.ddr_req_word_addr;
    assign req_wdata = ddr3_clock_domain_if.ddr_req_wdata;
    assign req_wstrb = ddr3_clock_domain_if.ddr_req_wstrb;
    assign rsp_ready = ddr3_clock_domain_if.ddr_rsp_ready;
    assign memory_error = memory_access_unit_if.error;

    // Register File Mux M
    assign reg_mux_m_if.data_in = {ex_mem_if.MUL_M, ex_mem_if.Imm_M, 32'd0, ex_mem_if.ALU_M, ex_mem_if.PC_Plus_4_M};
    assign reg_mux_m_if.sel = ex_mem_if.REG_MUX_M;

    // MEM_WB Register
    assign mem_wb_if.enable = cpu_reset || pipeline_enable;
    assign mem_wb_if.Instr_M = ex_mem_if.Instr_M;
    assign mem_wb_if.Imm_M = ex_mem_if.Imm_M;
    assign mem_wb_if.ALU_M = ex_mem_if.ALU_M;
    assign mem_wb_if.MEM_M = memory_access_unit_if.read_data;
    assign mem_wb_if.MUL_M = ex_mem_if.MUL_M;
    assign mem_wb_if.PC_Plus_4_M = ex_mem_if.PC_Plus_4_M;
    assign mem_wb_if.REG_MUX_M = ex_mem_if.REG_MUX_M;
    assign mem_wb_if.REG_EN_M = !cpu_reset && ex_mem_if.REG_EN_M;

    // ========================================
    //  WRITEBACK

    // Register File Mux W
    assign reg_mux_w_if.data_in = {mem_wb_if.MUL_W, mem_wb_if.Imm_W, mem_wb_if.MEM_W, mem_wb_if.ALU_W, mem_wb_if.PC_Plus_4_W};
    assign reg_mux_w_if.sel = mem_wb_if.REG_MUX_W;

    // Forwarding Unit
    assign forwarding_unit_if.Instr_E = id_ex_if.Instr_E;
    assign forwarding_unit_if.Instr_M = ex_mem_if.Instr_M;
    assign forwarding_unit_if.Instr_W = mem_wb_if.Instr_W;
    assign forwarding_unit_if.REG_EN_M = ex_mem_if.REG_EN_M;
    assign forwarding_unit_if.REG_EN_W = mem_wb_if.REG_EN_W;

    // ========================================

endmodule : cpu