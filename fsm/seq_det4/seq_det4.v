module sequence_detector4(
    input clk,
    input x,
    output reg y
);

reg [2:0] state;

initial begin
    y = 0;
    state = 3'b000;
end

always @(posedge clk) begin
    case(state)
    3'b000:
    begin
        if(x) state <= 3'b001;
        else state <= 3'b000;
        y <= 0;
    end
    3'b001:
    begin
        if(~x) state <= 3'b010;
        else state <= 3'b001;
        y <= 0;
    end
    3'b010:
    begin
        if(x) state <= 3'b011;
        else state <= 3'b000;
        y <= 0;
    end
    3'b011:
    begin
        if(x) state <= 3'b100;
        else state <= 3'b010;
        y <= 0;
    end
    3'b100:
    begin
        if(~x) state <= 3'b101;
        else state <= 3'b001;
        y <= 0;
    end
    3'b101:
    begin
        if(x) state <= 3'b110;
        else state <= 3'b000;
        y <= 0;
    end
    3'b110:
    begin
        y <= 1;
        if(x) state <= 3'b100;
        else state <= 3'b010;
    end
    endcase
end
endmodule