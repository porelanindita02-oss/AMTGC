`timescale 1ns/1ps
module generic_timer #(
    parameter COUNTER_WIDTH = 16
) (
    input  wire                  clk,
    input  wire                  reset,
    input  wire                  start,
    input  wire [COUNTER_WIDTH-1:0] count_target,
    output reg                   done,
    output reg                   busy
);
    reg [COUNTER_WIDTH-1:0] count;

    always @(posedge clk) begin
        if (reset) begin
            count <= {COUNTER_WIDTH{1'b0}};
            done  <= 1'b0;
            busy  <= 1'b0;
        end else begin
            done <= 1'b0;
            if (!busy && start) begin
                if (count_target == {COUNTER_WIDTH{1'b0}}) begin
                    done <= 1'b1;
                    busy <= 1'b0;
                    count <= {COUNTER_WIDTH{1'b0}};
                end else begin
                    count <= {{(COUNTER_WIDTH-1){1'b0}},1'b1};
                    busy <= 1'b1;
                    if (count_target == {{(COUNTER_WIDTH-1){1'b0}},1'b1}) begin
                        done <= 1'b1;
                        busy <= 1'b0;
                        count <= {COUNTER_WIDTH{1'b0}};
                    end
                end
            end else if (busy) begin
                if (count >= count_target) begin
                    done <= 1'b1;
                    busy <= 1'b0;
                    count <= {COUNTER_WIDTH{1'b0}};
                end else begin
                    count <= count + {{(COUNTER_WIDTH-1){1'b0}},1'b1};
                end
            end
        end
    end
endmodule
