`timescale 1ns/1ps
module tb_generic_timer;
    reg clk=0, reset=1, start=0;
    reg [7:0] target=0;
    wire done, busy;
    integer errors=0;
    generic_timer #(.COUNTER_WIDTH(8)) dut(
        .clk(clk), .reset(reset), .start(start),
        .count_target(target), .done(done), .busy(busy)
    );
    always #5 clk=~clk;
    initial begin
        repeat(2) @(posedge clk); reset=0;
        target=3; start=1; @(posedge clk); start=0;
        wait(done); @(posedge clk);
        target=5; start=1; @(posedge clk); start=0;
        wait(done); @(posedge clk);
        target=0; start=1; @(posedge clk); start=0;
        if (!done) begin errors=errors+1; $display("FAIL: zero target"); end
        if(errors==0) $display("TIMER TESTS PASS"); else $display("TIMER TESTS FAIL errors=%0d",errors);
        $finish;
    end
    initial begin #2000; $display("TIMEOUT"); $finish; end
endmodule
