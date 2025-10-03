module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    // assign nextState[15:0] = {currentState[11:0], currentState[15:12]};
    // assign nextState[31:16] = {currentState[23:16], currentState[31:24]};
    // assign nextState[47:32] = {currentState[35:32], currentState[47:36]};
    // assign nextState[63:48] = currentState[63:48];
    assign nextState[63:48] = {currentState[51:48], currentState[63:52]};
    assign nextState[47:32] = {currentState[39:32], currentState[47:40]};
    assign nextState[31:16] = {currentState[27:16], currentState[31:28]};
    assign nextState[15:0] = currentState[15:0];

endmodule

