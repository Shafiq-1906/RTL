module data_memory(
    input clk,
    input we,
    input [7:0] addr, din,
    output reg [7:0] dout
);

    // Simple data memory (RAM) with 256 8-bit words
    reg [7:0] ram_array [0:255];

    always @(posedge clk) begin
        if (we) begin
            ram_array[addr] <= din;
        end
    end

    always @(*) begin
        dout = ram_array[addr];
    end
    
endmodule   