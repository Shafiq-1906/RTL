module shift_registers;

reg [3:0] count;
reg clk;

initial begin
	clk = 0;
	count = 0;
end

always #5 clk = ~clk;

always @(posedge clk)
begin
	count[3] <= count[2];
	count[2] <= count[1];
	count[1] <= count[0];
	count[0] <= 1'b1;
end

initial begin
	$monitor("Time=%0t Count=%b", $time, count);

	 #100 $finish;

end

endmodule