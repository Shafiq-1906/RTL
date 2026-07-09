module register_file_tb;
    reg clk;
    reg rst;
    reg we;

    reg [2:0] rd_addr1, rd_addr2;

    reg [2:0] wr_addr;
    reg [7:0] wr_data;

    wire [7:0] rd_data1, rd_data2;
    
    register_file dut (
        .clk(clk),
        .rst(rst),
        .we(we),
        .rd_addr1(rd_addr1),
        .rd_addr2(rd_addr2),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .rd_data1(rd_data1),
        .rd_data2(rd_data2)
    );

    always #5 clk = ~clk; // Clock generation: 10 time units period

    initial begin
        clk = 0;
        rst = 1; // Assert reset
        we = 0;
        rd_addr1 = 3'b000;
        rd_addr2 = 3'b001;
        wr_addr = 3'b000;
        wr_data = 8'h10;

        #10; // Wait one clock cycle
        rst = 0; // Deassert reset

        // Write data to register 0
        we = 1; // Enable write
        #10; // Wait for one clock cycle
        we = 0; // Disable write

        rd_addr1 = 3'b000;
        rd_addr2 = 3'b001;

        #10; // Wait for one clock cycle
        we = 1;
        wr_addr = 3'b001;
        wr_data = 8'h24; // Write data to register 1
        #10;
        
        rd_addr1 = 3'b000;
        rd_addr2 = 3'b001;
        we = 0;
        #10;

        // Test reset behavior again to verify synchronous clear
        rst = 1;
        #10;
        rst = 0;
        #10;
    end

    initial begin
        $monitor("Time: %0t  rst: %b  we: %b  clk: %b  wr_addr: %0d  wr_data: %h  rd_addr1: %0d  rd_addr2: %0d  rd_data1: %h  rd_data2: %h", $time, rst, we, clk, wr_addr, wr_data, rd_addr1, rd_addr2, rd_data1, rd_data2);
        #70;
        $finish;
    end

endmodule