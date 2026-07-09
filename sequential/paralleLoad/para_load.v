module paralleLoad;

reg clk;
reg load;
reg [3:0] data;
reg [3:0] count;

initial begin
    clk = 0;
    load = 0;
    data = 4'b0000;
    count = 4'b0000;
    #20 load = 1; data = 4'b1010; // Load data
    #20 load = 0; // Stop loading
    #40 load = 1; data = 4'b1100; // Load new data
    #20 load = 0; // Stop loading
end 

always #5 clk = ~clk;

always @(posedge clk) begin
    if(load)
        count <= data;
    else
        count <= count; 
end

initial begin
    $monitor("Time=%0t Load=%b Data=%b Count=%d", $time, load, data, count);
end

initial begin
    #100 $finish;
end

endmodule