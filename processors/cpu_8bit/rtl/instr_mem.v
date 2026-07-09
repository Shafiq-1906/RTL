module instruction_memory(
    input [7:0] addr,
    output reg [15:0] instruction
);

    // Simple instruction memory (ROM) with 256 16-bit instructions
    reg [15:0] rom_array [0:255];

    initial begin
        $readmemh("program.hex", rom_array);
    end

    always @(*) begin
        instruction = rom_array[addr];
    end

endmodule