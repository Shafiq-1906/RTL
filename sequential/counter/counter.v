module counter;

reg clk;
reg [3:0] count;

initial begin
    clk = 0;
    count = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
    count <= count + 1;
end

initial begin

    $monitor("Time=%0t Count=%0d",
             $time, count);

    #350 $finish;

end

endmodule