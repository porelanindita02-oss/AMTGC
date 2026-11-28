`timescale 1ns/1ps
module tb_amtgc_top;
    reg clk=0, reset=1, emergency_override=0;
    reg ped_req_a=0, ped_req_b=0;
    reg traffic_density_a=0, traffic_density_b=0;
    wire a_ns_green,a_ns_yellow,a_ew_green,a_ew_yellow,a_all_red;
    wire b_ns_green,b_ns_yellow,b_ew_green,b_ew_yellow,b_all_red;
    integer cycles=0;
    amtgc_top #(
        .COUNTER_WIDTH(8), .A_GREEN_TIME(5), .B_GREEN_TIME(5),
        .YELLOW_TIME(2), .RED_TIME(1), .PED_TIME(2),
        .GREEN_WAVE_DELAY(2), .MIN_GREEN_TIME(3),
        .MAX_GREEN_TIME(7), .GREEN_EXTENSION(1)
    ) dut(.*);
    always #5 clk=~clk;
    always @(posedge clk) begin
        if(!reset) begin
            cycles <= cycles+1;
            if ((a_ns_green && a_ew_green) || (b_ns_green && b_ew_green))
                $fatal(1,"Conflicting greens detected");
        end
    end
    initial begin
        repeat(2) @(posedge clk); reset=0;
        repeat(20) @(posedge clk);
        ped_req_a=1; ped_req_b=1;
        repeat(3) @(posedge clk); ped_req_a=0; ped_req_b=0;
        repeat(40) @(posedge clk);
        emergency_override=1;
        repeat(3) @(posedge clk);
        if (!(a_all_red && b_all_red))
            $display("WARNING: emergency all-red not yet observed at this sample");
        emergency_override=0;
        repeat(60) @(posedge clk);
        $display("Integration run completed after %0d cycles. Review waveforms and add full scoreboarding before sign-off.",cycles);
        $finish;
    end
    initial begin #5000; $display("TIMEOUT"); $finish; end
endmodule
