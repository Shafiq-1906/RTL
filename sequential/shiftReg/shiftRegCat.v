module shift_register;

reg clk;
reg [3:0] count;

initial begin
	clk = 0;
	count = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
	count <= {count[2:0], 1'b1};
end

initial begin
	$monitor("Time : %0t Count : %b", $time, count);
	#100 $finish;

end

endmodule