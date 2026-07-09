module delays;

initial begin

    $display("Time=%0t : Start", $time);

    #10;
    $display("Time=%0t : 10 units later", $time);

    #20;
    $display("Time=%0t : 20 more units later", $time);

    $finish;

end

endmodule