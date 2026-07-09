module sequence_detector(
    input clk,
    input x,
    output reg y
);

reg [1:0] state;

initial begin
    state = 2'b00;
    y = 0;
end

always @(posedge clk)
begin
    case(state)

    2'b00:
    begin
        if(x)
            state <= 2'b01;
        y <= 0;
    end

    2'b01:
    begin
        if(~x)
            state <= 2'b10;
        else
            state <= 2'b01;
        y <= 0;
    end

    2'b10:
    begin
        if(x)
            state <= 2'b11;
        else
            state <= 2'b00;
        y <= 0;
    end

    2'b11:
    begin
        y <= 1;

        if(x)
            state <= 2'b01;
        else
            state <= 2'b10;
    end

    endcase
end

endmodule