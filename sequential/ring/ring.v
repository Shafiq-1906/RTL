module ringCounter;
reg [10:0] count;
reg clk;
initial begin
	clk = 0;
	count = 10'b1;
end
always #5 clk = ~clk;
always @(posedge clk)
begin
count <= {count[8:0], count[9]};
end
initial begin
	$monitor("Time : %0t Count : %b", $time, count);
	#100 $finish;
end
endmodule