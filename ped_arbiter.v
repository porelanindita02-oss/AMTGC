`timescale 1ns/1ps
module ped_arbiter (
    input  wire clk,
    input  wire reset,
    input  wire req_a,
    input  wire req_b,
    input  wire release_grant,
    output reg  grant_a,
    output reg  grant_b
);
    // Round-robin: after A is served, B wins the next simultaneous request,
    // and vice versa. A grant remains asserted until release_grant.
    reg last_served; // 0 = A, 1 = B

    always @(posedge clk) begin
        if (reset) begin
            grant_a <= 1'b0;
            grant_b <= 1'b0;
            last_served <= 1'b1; // A wins the first tie after reset
        end else if (grant_a || grant_b) begin
            if (release_grant) begin
                if (grant_a) last_served <= 1'b0;
                if (grant_b) last_served <= 1'b1;
                grant_a <= 1'b0;
                grant_b <= 1'b0;
            end
        end else begin
            case ({req_a, req_b})
                2'b10: grant_a <= 1'b1;
                2'b01: grant_b <= 1'b1;
                2'b11: begin
                    if (last_served == 1'b0) grant_b <= 1'b1;
                    else grant_a <= 1'b1;
                end
                default: begin
                    grant_a <= 1'b0;
                    grant_b <= 1'b0;
                end
            endcase
        end
    end
endmodule
