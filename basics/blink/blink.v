module blink;

reg clk;
reg blink;

initial begin
    clk = 0;
    blink = 0;
end

always #5 clk <= ~clk;

always @(posedge clk)
begin
    blink <= ~blink;
end

initial begin
    $monitor("Time=%0t Blink=%0d",
             $time, blink);

    #50;
    $finish;
end

endmodule