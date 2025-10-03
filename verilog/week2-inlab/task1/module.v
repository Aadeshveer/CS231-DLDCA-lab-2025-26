module dFlipFlop (
    input clk,
    input d,
    output reg q
);
    always @( posedge clk ) begin
        q = d;
    end

endmodule

module buffer (
    input d,
    output wire q
);
    assign q=d;

endmodule
