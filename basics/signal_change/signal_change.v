module signal_change;

reg a;

initial begin

    a = 0;
    $display("Time=%0t a=%0d", $time, a);

    #10;
    a = 1;
    $display("Time=%0t a=%0d", $time, a);

    #10;
    a = 0;
    $display("Time=%0t a=%0d", $time, a);

    $finish;

end

endmodule