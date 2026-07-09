module traffic_light;

reg clk;
reg [1:0] state;

initial begin
    clk = 0;
    state = 0;      // Start at RED
end

always #10 clk = ~clk;

// FSM State Transitions
always @(posedge clk)
begin
    case(state)

        0: state <= 1;   // RED -> GREEN

        1: state <= 2;   // GREEN -> YELLOW

        2: state <= 0;   // YELLOW -> RED

        default: state <= 0;

    endcase
end

// Print light name whenever state changes
always @(state)
begin
    case(state)

        0: $display("Time=%0t RED", $time);

        1: $display("Time=%0t GREEN", $time);

        2: $display("Time=%0t YELLOW", $time);

    endcase
end

initial begin
    #500 $finish;
end

endmodule