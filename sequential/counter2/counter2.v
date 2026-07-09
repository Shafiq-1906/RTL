module free_running_counter(
    output reg [31:0] count
);

reg clk;
reg reset;

initial begin
    clk = 0;
    count = 0;
    reset = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
    if(reset)
        count <= 0;
    else
        count <= count + 1;
end

initial begin
    $monitor("Time=%0t Count=%0d (%b) Reset=%b",
              $time, count, count, reset);
    #5000 $finish;
end

endmodule