module alu(
    input [7:0] oper_a,
    input [7:0] oper_b,
    input [3:0] alu_op, // Changed to 4-bit to match CPU instruction opcodes directly
    output reg [7:0] result,
    output reg zero,
    output reg carry,
    output reg borrow
);

always @(*) begin
    result = 0;
    carry = 0;
    borrow = 0;

    case (alu_op)
        4'b0001: // ADD
            {carry, result} = oper_a + oper_b;

        4'b0010: begin // SUB
            result = oper_a - oper_b;
            borrow = (oper_a < oper_b);
        end

        4'b0011: // AND
            result = oper_a & oper_b;

        4'b0100: // OR
            result = oper_a | oper_b;

        4'b0101: // XOR
            result = oper_a ^ oper_b;

        default: begin
            result = 0;
            carry = 0;
            borrow = 0;
        end
    endcase

    zero = (result == 0);
end
endmodule