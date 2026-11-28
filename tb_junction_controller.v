`timescale 1ns/1ps
module tb_junction_controller;
    reg clk=0, reset=1, emergency_override=0, ped_request=0, ped_grant=0;
    reg traffic_density=0, sync_start=0;
    wire ped_pending,ped_active,ns_green,ns_yellow,ew_green,ew_yellow,all_red,ns_start_pulse;
    junction_controller #(
        .COUNTER_WIDTH(8), .GREEN_TIME(4), .YELLOW_TIME(2),
        .RED_TIME(1), .PED_TIME(2), .MIN_GREEN_TIME(3),
        .MAX_GREEN_TIME(6), .GREEN_EXTENSION(2)
    ) dut(.*);
    always #5 clk=~clk;
    initial begin
        repeat(2) @(posedge clk); reset=0;
        repeat(3) @(posedge clk); ped_request=1;
        @(posedge clk); ped_request=0;
        repeat(80) @(posedge clk);
        $display("JUNCTION BASIC SEQUENCE COMPLETE - inspect waveform and review assertions.");
        $finish;
    end
    initial begin #2000; $display("TIMEOUT"); $finish; end
endmodule
