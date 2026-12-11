module fsa #(parameter W = 16) (
    input  [W-1:0] sum_in,
    input  [W-1:0] carry_in,
    output [W-1:0] out
);
    assign out = sum_in + carry_in;
endmodule