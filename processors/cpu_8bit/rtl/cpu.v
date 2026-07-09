module cpu(
    input clk,
    input rst,

    // Instruction Memory (ROM) Bus Interface
    output [7:0] instr_addr,    // Connects PC output to ROM address input
    input [15:0] instruction,   // Reads 16-bit instruction from ROM output

    // Data Memory (RAM) Bus Interface
    output mem_we,              // Write Enable to RAM
    output [7:0] mem_addr,      // Address to RAM
    output [7:0] mem_din,       // Write Data to RAM
    input [7:0] mem_dout        // Read Data from RAM
);

    // --- 1. Internal Wire/Register Declarations ---
    
    // PC - CU - ROM - Instruction Register (IR)
    wire [7:0] pc_out, pc_in;
    wire pc_we;
    wire [2:0] state;           // Connects CU state output to IR load enable
    reg [15:0] ir;              // Instruction Register (holds fetched instruction stable)
    
    // CU - in / Instruction Decoder - out
    wire [3:0] opcode;
    wire [2:0] rd, rs1, rs2, cond;
    wire [7:0] imm_val;

    // ALU - CU in/out
    wire [3:0] alu_oper;
    wire [7:0] alu_oper_a, alu_oper_b;
    wire [7:0] alu_result;
    wire alu_carry, alu_borrow;

    // Register File - CU in/out
    wire [2:0] reg_rd_addr1, reg_rd_addr2, reg_wr_addr;
    wire [7:0] reg_rd_data1, reg_rd_data2, reg_wr_data;
    wire reg_we;

    // --- 2. Instruction Register (IR) Logic ---
    // At the end of the FETCH state, we snapshot the instruction from ROM.
    // This keeps the instruction stable during DECODE, EXECUTE, MEMORY, and WRITEBACK.
    always @(posedge clk) begin
        if (rst) begin
            ir <= 16'h0000;      // Synchronous reset to NOP
        end else if (state == 3'b000) begin // 3'b000 is the FETCH state
            ir <= instruction;  // Snap the instruction word
        end
    end

    // --- 3. Sub-Module Instantiations ---
    
    // 3.1 Program Counter (PC)
    program_counter program_counter (
        .clk(clk),
        .rst(rst),
        .pc_in(pc_in),
        .pc_write(pc_we),       // Changed from pc_we to pc_write to match pc.v
        .pc_out(pc_out)
    );

    // 3.2 Instruction Decoder (ID)
    instruction_decoder instr_decoder (
        .instruction(ir),       // Decodes from the saved IR instead of direct ROM bus
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .imm8(imm_val),         // Map decoder's imm8 output to internal imm_val wire
        .cond(cond)
    );

    // 3.3 Control Unit (CU)
    control_unit cu (
        .clk(clk),
        .rst(rst),
        .state(state),          // Wire FSM state output to trigger the IR logic
        .pc_din(pc_in),
        .pc_we(pc_we),
        .pc_dout(pc_out),
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .imm_val(imm_val),      // Receives decoder imm_val
        .addr(imm_val),         // Receives decoder imm_val as memory address
        .cond(cond),
        .alu_oper(alu_oper),
        .alu_oper_a(alu_oper_a),
        .alu_oper_b(alu_oper_b),
        .alu_result(alu_result),
        .alu_carry(alu_carry),
        .alu_borrow(alu_borrow),
        .reg_we(reg_we),
        .reg_rd_addr1(reg_rd_addr1),
        .reg_rd_addr2(reg_rd_addr2),
        .reg_wr_addr(reg_wr_addr),
        .reg_wr_data(reg_wr_data),
        .reg_rd_data1(reg_rd_data1),
        .reg_rd_data2(reg_rd_data2),
        .mem_we(mem_we),
        .mem_addr(mem_addr),
        .mem_din(mem_din),
        .mem_dout(mem_dout)
     );

    // 3.4 Register File (RegFile)
    register_file reg_file (
        .clk(clk),
        .rst(rst),
        .we(reg_we),
        .rd_addr1(reg_rd_addr1),
        .rd_addr2(reg_rd_addr2),
        .wr_addr(reg_wr_addr),
        .wr_data(reg_wr_data),
        .rd_data1(reg_rd_data1),
        .rd_data2(reg_rd_data2)
    );

    // 3.5 ALU
    alu arithmetic_logic_unit (
        .oper_a(alu_oper_a),
        .oper_b(alu_oper_b),
        .alu_op(alu_oper),
        .result(alu_result),
        .zero(),
        .carry(alu_carry),
        .borrow(alu_borrow)
    );

    // --- 4. ROM Address Routing ---
    assign instr_addr = pc_out;

endmodule