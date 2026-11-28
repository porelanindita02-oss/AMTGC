`timescale 1ns/1ps
module junction_controller #(
    parameter COUNTER_WIDTH = 16,
    parameter GREEN_TIME = 10,
    parameter YELLOW_TIME = 3,
    parameter RED_TIME = 1,
    parameter PED_TIME = 5,
    parameter MIN_GREEN_TIME = GREEN_TIME,
    parameter MAX_GREEN_TIME = GREEN_TIME,
    parameter GREEN_EXTENSION = 1,
    parameter TRAFFIC_LEVEL_MAX = 7,
    parameter IS_SYNCED_JUNCTION = 0
) (
    input  wire clk,
    input  wire reset,
    input  wire emergency_override,
    input  wire ped_request,
    input  wire ped_grant,
    input  wire traffic_density,
    input  wire sync_start,
    output reg  ped_pending,
    output reg  ped_active,
    output reg  ns_green,
    output reg  ns_yellow,
    output reg  ew_green,
    output reg  ew_yellow,
    output reg  all_red,
    output reg  ns_start_pulse
);
    localparam [2:0] ST_NS_GREEN  = 3'd0,
                     ST_NS_YELLOW = 3'd1,
                     ST_RED_1     = 3'd2,
                     ST_EW_GREEN  = 3'd3,
                     ST_EW_YELLOW = 3'd4,
                     ST_RED_2     = 3'd5,
                     ST_PED       = 3'd6,
                     ST_WAIT_SYNC = 3'd7;

    reg [2:0] state, next_state;
    reg timer_start;
    reg [COUNTER_WIDTH-1:0] timer_target;
    wire timer_done, timer_busy;
    reg [COUNTER_WIDTH-1:0] sampled_green_time;
    reg [COUNTER_WIDTH-1:0] density_extension;

    generic_timer #(.COUNTER_WIDTH(COUNTER_WIDTH)) phase_timer (
        .clk(clk), .reset(reset), .start(timer_start),
        .count_target(timer_target), .done(timer_done), .busy(timer_busy)
    );

    // traffic_density is sampled once on entry to NS green and reused for EW.
    // This 1-bit input represents low/high traffic for a compact base design.
    always @* begin
        density_extension = traffic_density ? GREEN_EXTENSION : 0;
        if ((GREEN_TIME + density_extension) > MAX_GREEN_TIME)
            sampled_green_time = MAX_GREEN_TIME;
        else if ((GREEN_TIME + density_extension) < MIN_GREEN_TIME)
            sampled_green_time = MIN_GREEN_TIME;
        else
            sampled_green_time = GREEN_TIME + density_extension;
    end

    always @* begin
        ns_green = 1'b0; ns_yellow = 1'b0;
        ew_green = 1'b0; ew_yellow = 1'b0;
        all_red = 1'b0; ped_active = 1'b0;
        case (state)
            ST_NS_GREEN: ns_green = 1'b1;
            ST_NS_YELLOW: ns_yellow = 1'b1;
            ST_RED_1, ST_RED_2, ST_WAIT_SYNC: all_red = 1'b1;
            ST_EW_GREEN: ew_green = 1'b1;
            ST_EW_YELLOW: ew_yellow = 1'b1;
            ST_PED: begin all_red = 1'b1; ped_active = 1'b1; end
            default: all_red = 1'b1;
        endcase
    end

    always @* begin
        next_state = state;
        case (state)
            ST_NS_GREEN:  if (timer_done) next_state = ST_NS_YELLOW;
            ST_NS_YELLOW: if (timer_done) next_state = ST_RED_1;
            ST_RED_1:     if (timer_done) begin
                              if (ped_pending && ped_grant) next_state = ST_PED;
                              else next_state = ST_EW_GREEN;
                          end
            ST_EW_GREEN:  if (timer_done) next_state = ST_EW_YELLOW;
            ST_EW_YELLOW: if (timer_done) next_state = ST_RED_2;
            ST_RED_2:     if (timer_done) begin
                              if (ped_pending && ped_grant) next_state = ST_PED;
                              else if (IS_SYNCED_JUNCTION) next_state = ST_WAIT_SYNC;
                              else next_state = ST_NS_GREEN;
                          end
            ST_PED:       if (timer_done) begin
                              if (IS_SYNCED_JUNCTION) next_state = ST_WAIT_SYNC;
                              else next_state = ST_NS_GREEN;
                          end
            ST_WAIT_SYNC: if (sync_start) next_state = ST_NS_GREEN;
            default: next_state = ST_NS_GREEN;
        endcase
    end

    always @(posedge clk) begin
        if (reset) begin
            state <= IS_SYNCED_JUNCTION ? ST_WAIT_SYNC : ST_NS_GREEN;
            timer_start <= 1'b0;
            timer_target <= GREEN_TIME;
            ped_pending <= 1'b0;
            ns_start_pulse <= 1'b0;
        end else if (emergency_override) begin
            state <= ST_RED_1;
            timer_start <= 1'b1;
            timer_target <= RED_TIME;
            ns_start_pulse <= 1'b0;
        end else begin
            timer_start <= 1'b0;
            ns_start_pulse <= 1'b0;
            if (ped_request) ped_pending <= 1'b1;
            if (state != next_state) begin
                state <= next_state;
                case (next_state)
                    ST_NS_GREEN: begin
                        timer_target <= sampled_green_time;
                        timer_start <= 1'b1;
                        ns_start_pulse <= 1'b1;
                        ped_pending <= ped_pending && !ped_grant;
                    end
                    ST_NS_YELLOW, ST_EW_YELLOW: begin
                        timer_target <= YELLOW_TIME;
                        timer_start <= 1'b1;
                    end
                    ST_RED_1, ST_RED_2: begin
                        timer_target <= RED_TIME;
                        timer_start <= 1'b1;
                    end
                    ST_EW_GREEN: begin
                        timer_target <= sampled_green_time;
                        timer_start <= 1'b1;
                    end
                    ST_PED: begin
                        timer_target <= PED_TIME;
                        timer_start <= 1'b1;
                        ped_pending <= 1'b0;
                    end
                    default: begin
                        timer_target <= RED_TIME;
                    end
                endcase
            end
        end
    end
endmodule
