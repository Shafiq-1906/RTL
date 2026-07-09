module sequence_detector4_tb;

reg clk;
reg x;
wire y;

sequence_detector4 DUT(
    .clk(clk),
    .x(x),
    .y(y)
);

initial begin
    clk = 0;
    x = 0; 
end

always #5 clk = ~clk; 

initial begin
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;
    #10 x <= 0;
    #10 x <= 1;
    #10 x <= 1;

    #100 $finish;
end

initial begin
    $monitor("Time : %0t CLK : %b State : %b x : %b y : %b", $time, clk, DUT.state, x, y);
end
endmodule
