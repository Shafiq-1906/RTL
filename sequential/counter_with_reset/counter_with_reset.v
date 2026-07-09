module counter_with_reset;

reg clk;
reg reset;
reg [3:0] count;

initial begin
    clk = 0;
    reset = 1;
    count = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
    if (reset)
        count <= 0;
    else
        count <= count + 1;
end

initial begin

    $monitor("Time=%0t  reset=%0d  count=%0d",
             $time, reset, count);

    #12 reset = 0;

    #50 reset = 1;

    #10 reset = 0;

    #30 $finish;

end

endmodule