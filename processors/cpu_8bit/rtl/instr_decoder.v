module instruction_decoder(
    input [15:0] instruction,
    output [3:0] opcode,
    output [2:0] rd,
    output [2:0] rs1,
    output [2:0] rs2,
    output [7:0] imm8,
    output [2:0] cond
);

    // Purely combinational wire routing (zero logic gate delay)
    assign opcode = instruction[15:12];
    assign rd     = instruction[11:9];
    assign rs1    = instruction[8:6];
    assign rs2    = instruction[5:3];
    assign imm8   = instruction[7:0];
    assign cond   = instruction[11:9];

endmodule