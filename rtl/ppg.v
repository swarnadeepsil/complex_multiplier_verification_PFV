module ppg #(parameter N = 8) (
    input  [N-1:0] a,
    input  [N-1:0] b,
    output [N*N-1:0] pp
);
    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_a
            for (j = 0; j < N; j = j + 1) begin : gen_b
                assign pp[i*N + j] = a[i] & b[j];
            end
        end
    endgenerate
endmodule