module universal_reg;

reg clk;
reg load;
reg enable;
reg [3:0] data;
reg [3:0] count;

initial begin
    clk = 0;
    load = 0;
    enable = 0;
    data = 4'b0000;
    count = 4'b0000;
    #20 load = 1; data = 4'b1010; // Load data
    #20 load = 0; enable = 1; // Start counting   
    #40 load = 1; data = 4'b1100; // Load new data
    #20 load = 0; enable = 0; // Stop loading and counting
    #40 enable = 1; // Start counting again
    #20 enable = 0; load = 1; data = 4'b1111; // Stop counting and load new data
    #20 load = 0; enable = 0; // Start counting again
end

always #5 clk = ~clk;

always @(posedge clk) begin
    if(load)
        count <= data;
    else if(enable)
        count <= count + 1;
    else
        count <= count; 
end

initial begin
    $monitor("Time=%0t Load=%b Enable=%b Data=%b Count=%b", $time, load, enable, data, count);
end

initial begin
    #200 $finish;
end

endmodule