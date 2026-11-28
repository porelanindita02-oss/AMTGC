`timescale 1ns/1ps
module amtgc_top #(
    parameter COUNTER_WIDTH = 16,
    parameter A_GREEN_TIME = 10,
    parameter B_GREEN_TIME = 10,
    parameter YELLOW_TIME = 3,
    parameter RED_TIME = 1,
    parameter PED_TIME = 5,
    parameter GREEN_WAVE_DELAY = 2,
    parameter MIN_GREEN_TIME = 5,
    parameter MAX_GREEN_TIME = 20,
    parameter GREEN_EXTENSION = 1
) (
    input wire clk,
    input wire reset,
    input wire emergency_override,
    input wire ped_req_a,
    input wire ped_req_b,
    input wire traffic_density_a,
    input wire traffic_density_b,
    output wire a_ns_green, a_ns_yellow, a_ew_green, a_ew_yellow, a_all_red,
    output wire b_ns_green, b_ns_yellow, b_ew_green, b_ew_yellow, b_all_red
);
    wire req_a_pending, req_b_pending;
    wire grant_a, grant_b;
    wire ped_a_active, ped_b_active;
    wire a_ns_start;
    reg [COUNTER_WIDTH-1:0] wave_count;
    reg b_sync_start;
    reg wave_wait;

    ped_arbiter arb (
        .clk(clk), .reset(reset),
        .req_a(req_a_pending), .req_b(req_b_pending),
        .release_grant(ped_a_active || ped_b_active),
        .grant_a(grant_a), .grant_b(grant_b)
    );

    junction_controller #(
        .COUNTER_WIDTH(COUNTER_WIDTH), .GREEN_TIME(A_GREEN_TIME),
        .YELLOW_TIME(YELLOW_TIME), .RED_TIME(RED_TIME), .PED_TIME(PED_TIME),
        .MIN_GREEN_TIME(MIN_GREEN_TIME), .MAX_GREEN_TIME(MAX_GREEN_TIME),
        .GREEN_EXTENSION(GREEN_EXTENSION), .IS_SYNCED_JUNCTION(0)
    ) junction_a (
        .clk(clk), .reset(reset), .emergency_override(emergency_override),
        .ped_request(ped_req_a), .ped_grant(grant_a),
        .traffic_density(traffic_density_a), .sync_start(1'b0),
        .ped_pending(req_a_pending), .ped_active(ped_a_active),
        .ns_green(a_ns_green), .ns_yellow(a_ns_yellow),
        .ew_green(a_ew_green), .ew_yellow(a_ew_yellow),
        .all_red(a_all_red), .ns_start_pulse(a_ns_start)
    );

    junction_controller #(
        .COUNTER_WIDTH(COUNTER_WIDTH), .GREEN_TIME(B_GREEN_TIME),
        .YELLOW_TIME(YELLOW_TIME), .RED_TIME(RED_TIME), .PED_TIME(PED_TIME),
        .MIN_GREEN_TIME(MIN_GREEN_TIME), .MAX_GREEN_TIME(MAX_GREEN_TIME),
        .GREEN_EXTENSION(GREEN_EXTENSION), .IS_SYNCED_JUNCTION(1)
    ) junction_b (
        .clk(clk), .reset(reset), .emergency_override(emergency_override),
        .ped_request(ped_req_b), .ped_grant(grant_b),
        .traffic_density(traffic_density_b), .sync_start(b_sync_start),
        .ped_pending(req_b_pending), .ped_active(ped_b_active),
        .ns_green(b_ns_green), .ns_yellow(b_ns_yellow),
        .ew_green(b_ew_green), .ew_yellow(b_ew_yellow),
        .all_red(b_all_red), .ns_start_pulse()
    );

    // One-shot delay from A's NS-green entry to B's first NS-green entry.
    // For repeated-cycle phase locking, choose equal phase durations and
    // extend this synchronizer to re-arm on each A NS-start event.
    always @(posedge clk) begin
        if (reset || emergency_override) begin
            wave_count <= 0;
            b_sync_start <= 0;
            wave_wait <= 0;
        end else begin
            b_sync_start <= 0;
            if (a_ns_start && !wave_wait) begin
                wave_wait <= 1;
                wave_count <= 0;
            end else if (wave_wait) begin
                if (wave_count >= GREEN_WAVE_DELAY-1) begin
                    b_sync_start <= 1;
                    wave_wait <= 0;
                end else wave_count <= wave_count + 1'b1;
            end
        end
    end
endmodule
