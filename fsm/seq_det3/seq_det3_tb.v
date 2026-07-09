module sequence_detector3_tb;

reg clk;
reg x;
wire y;

sequence_detector3 DUT(
    .x(x),
    .clk(clk),
    .y(y)
);

initial begin
    clk = 0;
end

always #5 clk = ~clk;

initial begin
    x <= 0;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 0;

    #250 $finish;
end

initial begin
    $monitor("Time : %0t state : %b x : %b y : %b ", $time, DUT.state, x, y);
end

endmodule