module updownFSM;

reg dir;
reg [3:0] count;
reg clk;

initial begin
    clk = 0;
    count = 0;
    dir = 1; 
    #40 dir = 0;
    #40 dir = 0;
    #40 dir = 1;
    #40 dir = 1;
    #40 dir = 0;
    #40 dir = 1;
    #40 dir = 0;
end

always #5 clk = ~clk;

always @(posedge clk) begin
    if(dir)
        count <= count + 1;
    else
        count <= count - 1;
end

initial begin
    $monitor("Time=%0t Dir=%b Count=%d", $time, dir, count);
end

initial begin
    #100 $finish;
end

endmodule
