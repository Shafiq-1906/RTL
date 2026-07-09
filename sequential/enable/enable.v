module enable;

reg clk;
reg reset;
reg en;
reg [3:0] count;

initial begin
    clk = 0;
    reset = 1;
    en = 0;
    count = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
    if (reset)
        count <= 0;
    else if (en)
        count <= count + 1;
end

initial begin

    $monitor("T=%0t reset=%0d en=%0d count=%0d",
             $time, reset, en, count);

    #12 reset = 0;

    #10 en = 1;

    #30 en = 0;

    #20 en = 1;

    #30 $finish;

end

endmodule