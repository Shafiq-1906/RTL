module sequence_detector1(
    input clk,
    input reset,
    input x,
    output reg y
);

parameter S0 = 2'b00,
          S1 = 2'b01,
          S2 = 2'b10,
          S3 = 2'b11;

reg [1:0] state;

always @(posedge clk)
begin
    if(reset)
    begin
        state <= S0;
        y <= 0;
    end
    else
    begin
        case(state)

            S0:
            begin
                if(~x)
                    state <= S1;
                else
                    state <= S0;

                y <= 0;
            end

            S1:
            begin
                if(x)
                    state <= S2;
                else
                    state <= S1;

                y <= 0;
            end

            S2:
            begin
                if(~x)
                    state <= S3;
                else
                    state <= S0;

                y <= 0;
            end

            S3:
            begin
                y <= 1;

                if(x)
                    state <= S2;
                else
                    state <= S1;
            end

            default:
            begin
                state <= S0;
                y <= 0;
            end

        endcase
    end
end

endmodule