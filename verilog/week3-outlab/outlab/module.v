module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
    wire [64*11-1:0] round_input;
    wire [64*11-1:0] keys;

    NextKey next_key(
        .currentKey(secretKey),
        .nextKey(keys[63:0])
    );
    AddRoundKey pre_round(
        .currentState(plaintext),
        .roundKey(secretKey),
        .nextState(round_input[63:0])
    );
    
    genvar i;
    generate
        for(i=0; i<10; i=i+1) begin
            NextKey next_key(
                .currentKey(keys[63+64*i:64*i]),
                .nextKey(keys[63+64*(i+1):64*(i+1)])
            );
        end
    endgenerate
    generate
        for(i=0; i<10; i=i+1) begin
            Round rounder(
                .currentState(round_input[63+64*i:64*i]),
                .roundKey(keys[63+64*i:64*i]),
                .nextState(round_input[63+64*(i+1):64*(i+1)])
            );
        end
    endgenerate
    assign ciphertext = round_input[63+64*10:64*10];
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire [63:0] substitutedState;
    wire [63:0] shiftedState;

    genvar i;
    generate
        for(i=0; i<64; i = i+4) begin
            SBox substituter(
                .in(currentState[i+3:i]),
                .out(substitutedState[i+3:i])
            );
        end
    endgenerate
    ShiftRows shifter(
        .currentState(substitutedState),
        .nextState(shiftedState)
    );
    AddRoundKey key_adder(
        .currentState(shiftedState),
        .roundKey(roundKey),
        .nextState(nextState)
    );
endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    assign out[3] = (~in[3] & ~in[2] & ~in[1] & in[0]) | (~in[3] & in[2] & ~in[0]) | (in[3] & in[2] & in[0]) | (in[3] & ~in[2] & ~in[1] & ~in[0]) | (in[2] & in[1] & in[0]) | (in[3] & in[1] & in[0]);
    assign out[2] = (~in[3] & ~in[1] & ~in[0]) | (in[3] & in[2] & ~in[1]) | (~in[3] & in[2] & ~in[0]) | (~in[2] & in[1] & in[0]) | (in[3] & ~in[2] & in[1]);
    assign out[1] = (~in[3] & ~in[2] & ~in[1]) | (in[3] & ~in[2] & ~in[0]) | (~in[1] & in[0]) | (~in[3] & in[2] & in[1] & ~in[0]);
    assign out[0] = (~in[3] & ~in[1] & in[0]) | (in[2] & ~in[0]) | (in[3] & in[2] & in[1]) | (in[3] & in[1] & ~in[0]);
endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey[63:0] = {currentKey[59:0], currentKey[63:60]};
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[63:48] = {currentState[51:48], currentState[63:52]};
    assign nextState[47:32] = {currentState[39:32], currentState[47:40]};
    assign nextState[31:16] = {currentState[27:16], currentState[31:28]};
    assign nextState[15:0] = currentState[15:0];
endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    assign nextState = currentState ^ roundKey;
endmodule
