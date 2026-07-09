module clock_gen;

reg clk;

initial clk = 0;

always #5 clk = ~clk;

initial begin
    $monitor("Time=%0t clk=%0d", $time, clk);

    #50;
    $finish;
end

endmodule