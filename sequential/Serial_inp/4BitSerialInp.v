module Bit_4ShiftSerialInput;

reg clk;
reg in;
reg [3:0] shift;

initial begin 
    clk = 0;
    shift = 4'b0000;
    in = 0;
    #10 in = 1; // Shift in 1
    #10 in = 0; // Shift in 0
    #10 in = 1; // Shift in 1
    #10 in = 0; // Shift in 0
end

always #5 clk = ~clk;

always @(posedge clk) begin
    shift <= {shift[2:0], in}; // Shift left and input new bit
end

initial begin
    $monitor("Time=%0t Input=%b Shift=%b", $time, in, shift);
end

initial begin
    #100 $finish;
end

endmodule

