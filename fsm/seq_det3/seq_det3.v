module sequence_detector3 (
    input clk,
    input x,
    output reg y
);

reg [2:0] state;

initial begin
    state = 3'b000;
    y = 0;
end

always @(posedge clk)
begin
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
        if(~x) state <= 3'b011;
        else state <= 3'b000;
        y <= 0;
    end
    3'b011:
    begin 
        if(x) state <= 3'b100;
        else state <= 3'b000;
        y <= 0 ;
    end
    3'b100:
    begin 
        y <= 1;
        if(x) state <= 3'b001;
        else state <= 3'b001;
    end
    endcase
end
endmodule

