module sequence_detector_tb;

reg clk;
reg x;
wire y;

// Instantiate DUT
sequence_detector DUT(
    .clk(clk),
    .x(x),
    .y(y)
);

// Clock generation
initial
    clk = 0;

always #5 clk = ~clk;

// Input stimulus
initial begin

    x = 0;

    #10 x = 1;
    #10 x = 0;
    #10 x = 1;  // 101 detected

    #10 x = 0;
    #10 x = 1;  // another 101

    #10 x = 1;
    #10 x = 0;
    #10 x = 1;  // another 101

    #20 $finish;
end


initial begin
    $dumpfile("seq_det.vcd");
    $dumpvars(0, sequence_detector_tb);
end


// Monitor values
initial begin
    $monitor(
        "Time=%0t clk=%b x=%b y=%b",
        $time, clk, x, y
    );
end

endmodule