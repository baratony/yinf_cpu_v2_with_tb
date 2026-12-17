`timescale 1ns / 10ps

module top_v3_tb ();

    wire [7:0] Out;
    reg clk = 0;

    localparam DUR = 10000;

    always begin
        #42
        clk = ~clk;
    end

    top_v3 uut (
        .clk(clk),
        .Out(Out)
    );

    initial begin
        $dumpvars(0, top_v3_tb);
        #(DUR) 

        $display("Test completed");
        $finish;
    end


endmodule