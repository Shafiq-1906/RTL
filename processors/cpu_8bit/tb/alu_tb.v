module alu_tb;

reg [7:0] oper_a, oper_b;
reg [2:0] alu_op;
wire [7:0] result;
wire zero;
wire carry;
wire borrow;

alu dut(
    .oper_a(oper_a),
    .oper_b(oper_b),
    .alu_op(alu_op),
    .result(result),
    .zero(zero),
    .carry(carry),
    .borrow(borrow)
);

initial begin
    oper_a = 8'd5; oper_b = 8'd3; alu_op = 3'b000; #10;
    oper_a = 8'd5; oper_b = 8'd3; alu_op = 3'b001; #10;
    oper_a = 8'd3; oper_b = 8'd3; alu_op = 3'b001; #10;
    oper_a = 8'd5; oper_b = 8'd3; alu_op = 3'b010; #10;
    oper_a = 8'd5; oper_b = 8'd3; alu_op = 3'b011; #10;
    oper_a = 8'd5; oper_b = 8'd3; alu_op = 3'b100; #10;
    alu_op = 3'b111; #10;
end

initial begin
    $monitor("oper_a=%d oper_b=%d alu_op=%b result=%d zero=%b carry=%b borrow=%b",oper_a,oper_b,alu_op,result,zero,carry,borrow);
    #100 $finish;
end
endmodule
