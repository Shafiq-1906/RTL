module dff;

reg clk;
reg d;
reg q;

initial clk = 0;

always #5 clk = ~clk;

always @(posedge clk)
begin
    q <= d;
end

initial begin

    d = 0;

    $monitor("Time=%0t clk=%0d d=%0d q=%0d",
             $time, clk, d, q);

    #12 d = 1;
    #10 d = 0;
    #10 d = 1;

    #20 $finish;

end

endmodule