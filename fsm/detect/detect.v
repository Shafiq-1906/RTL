module detect;

reg clk;
reg in;
reg [2:0] state;

initial begin
    clk = 0;
    state = 0;

    // Generate 1 0 1 1
    in = 1;
    #20 in = 0;
    #20 in = 1;
    #20 in = 1;
end

always #10 clk = ~clk;

always @(posedge clk)
begin
    case(state)

        0:
            if(in)
                state <= 1;

        1:
            if(!in)
                state <= 2;

        2:
            if(in)
                state <= 3;

        3:
            if(in)
                state <= 4;

        4:
            state <= 0;

    endcase
end

always @(state)
begin
    $display("Time=%0t State=%0d", $time, state);

    if(state == 4)
        $display(">>> DETECTED 1011 <<<");
end

initial begin
    #120 $finish;
end

endmodule