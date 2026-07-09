// Mealy FSM
module sequence_detector5(
    input clk,
    input x,
    output reg y
);

reg [2:0] state;
reg [2:0] next_state;

// State Register
always @(posedge clk)
begin
    state <= next_state;
end

// Initial State
initial begin
    state = 3'b000;
end

// Next-State Logic
always @(*)
begin
    case(state)

    3'b000:
        if(x) next_state = 3'b001;
        else  next_state = 3'b000;

    3'b001:
        if(~x) next_state = 3'b010;
        else   next_state = 3'b001;

    3'b010:
        if(x) next_state = 3'b011;
        else  next_state = 3'b000;

    3'b011:
        if(x) next_state = 3'b100;
        else  next_state = 3'b010;

    3'b100:
        if(~x) next_state = 3'b101;
        else   next_state = 3'b001;

    3'b101:
        if(x) next_state = 3'b011;
        else  next_state = 3'b000;

    default:
        next_state = 3'b000;

    endcase
end

// Output Logic (Pure Mealy)
always @(*)
begin
    y = 0;

    if(state == 3'b101 && x)
        y = 1;
end

endmodule