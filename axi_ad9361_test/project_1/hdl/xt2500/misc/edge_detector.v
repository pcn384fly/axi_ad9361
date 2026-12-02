module edge_detector #(
    parameter WIDTH = 1
)(
    input clk,
    input [WIDTH-1:0] signal_in,
    output [WIDTH-1:0] edge_detect_pulse
);
    /* Moore */
    reg [WIDTH - 1 : 0] next_state_0, next_state_1;
    wire [WIDTH - 1 : 0] cs0, cs1, ns0, ns1;

    assign cs0 = next_state_0;
    assign cs1 = next_state_1;
    assign ns0 = signal_in;
    assign ns1 = signal_in & cs0;

    always @(posedge clk ) begin
        next_state_0 <= ns0;
    end

    always @(posedge clk ) begin
        next_state_1 <= ns1;
    end

    assign edge_detect_pulse = (~cs1) & cs0;

endmodule
