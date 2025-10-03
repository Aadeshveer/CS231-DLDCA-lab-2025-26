module getNextState (
    input [2:0] currentState,
    output [2:0] nextState
);
    wire b0, b1, b2;
    assign b0 = currentState[2] ^ (currentState[1] & currentState[0]);
    assign b1 = currentState[1] ^ currentState[0];
    assign b2 = ~ currentState[0];
    assign nextState = {b0, b1, b2};
endmodule

module threeBitCounter (
    input clk,
    input reset,
    output reg [2:0] count  
);
    wire [2:0] out;
    getNextState ctr(count, out);
    always @( posedge clk ) begin
        if(reset == 1'b1) begin
            count <= 3'b000;
        end else begin
            count <= out;
        end
    end

endmodule

module counterToLights (
    input [2:0] count,
    output [2:0] rgb
);
    assign rgb[2] = (~count[1] & ~count[0]) | (~count[2] & count[1] & count[0]) | (count[2] & ~count[1]);
    assign rgb[1] = (~count[2] & ~count[1]) | (~count[2] & ~count[0]) | (~count[1] & ~count[0]);
    assign rgb[0] = (~count[2] & ~count[0]) | (~count[0] & count[1]) | (count[2] & ~count[1] & count[0]);

endmodule

module rgbLighter (
    input clk,
    input reset,
    output [2:0] rgb
);
    wire [0:2] ctr;
    // wire [0:2] out;
    counterToLights mapper(ctr, rgb);
    threeBitCounter counter(clk, reset, ctr);
    // rgb = out;
endmodule
