module sequence_detector1_tb;

reg x;
reg clk;
reg reset;
wire y;

sequence_detector1 DUT(
    .clk(clk),
    .reset(reset),
    .x(x),
    .y(y)
);

initial begin
    clk = 0;
    x = 0;
    reset = 1;
end

always #5 clk = ~clk;

initial begin
    #10 reset = 0;

    #10 x <= 0;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 0;

    #30 $finish;
end

initial begin
    $monitor("Time=%0t clk=%b reset=%b x=%b state=%b y=%b",
             $time, clk, reset, x, DUT.state, y);
end

endmodule