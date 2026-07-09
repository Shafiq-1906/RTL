module register_file(
    input clk,
    input rst, // active-high synchronous reset
    input we,  // write enable
    
    input [2:0] rd_addr1, // read address 1
    input [2:0] rd_addr2, // read address 2

    input [2:0] wr_addr,  // write address
    input [7:0] wr_data,  // write data

    output [7:0] rd_data1,  // read data 1
    output [7:0] rd_data2   // read data 2
);

    reg [7:0] registers [0:7]; // 8 registers of 8 bits each
    integer i;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1) begin
                registers[i] <= 8'h00; // Synchronous reset of all registers to 8'h00
            end
        end else if (we) begin
            registers[wr_addr] <= wr_data; // Write data to the specified register
        end
    end

    // Asynchronous read from CPU specification
    assign rd_data1 = registers[rd_addr1]; // Read data from the specified register 1
    assign rd_data2 = registers[rd_addr2]; // Read data from the specified register 2

endmodule