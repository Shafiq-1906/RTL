module countBY2;

reg [3:0] count;
reg clk;

initial begin
	count = 0;
	clk = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
 	count <= count + 2;
end

initial begin
	$monitor("time: %0t counter: %d bin:%b", $time, count, count);
	#150;
	$finish;
end

endmodule
