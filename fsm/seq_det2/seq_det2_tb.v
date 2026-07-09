module sequence_detector2_tb;

reg clk;
reg x;
wire y;

sequence_detector2 DUT(
    .clk(clk),
    .x(x),
    .y(y)
);

initial begin
    clk = 0;
end

always #5 clk = ~clk;

initial begin
    x = 0;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 0;
end

initial begin
    $monitor(
        "t=%0t clk=%b x=%b state=%b y=%b",
        $time, clk, x, DUT.state, y
    );
end

initial begin
    #100 $finish;
end

endmodule