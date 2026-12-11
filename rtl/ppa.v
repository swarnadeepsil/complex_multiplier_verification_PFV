// module ppa #(parameter N = 8) (
//     input  [N*N-1:0] pp,
//     output [2*N-1:0] sum_out,
//     output [2*N-1:0] carry_out
// );
//     integer i, j;
//     reg [2*N-1:0] partial_sums [N-1:0];
    
//     always @(*) begin
//         // Reconstruct the shifted partial products from the flat vector
//         for (i = 0; i < N; i = i + 1) begin
//             partial_sums[i] = 0;
//             for (j = 0; j < N; j = j + 1) begin
//                 partial_sums[i][i+j] = pp[i*N + j];
//             end
//         end
//     end

//     // For a strict Carry-Save boundary, you can enforce structural CSAs here.
//     // A simplified RTL approach for synthesis relies on the synthesizer's CSA allocation:
//     wire [2*N-1:0] reduction_result = partial_sums[0] + partial_sums[1] + 
//                                       partial_sums[2] + partial_sums[3] + 
//                                       partial_sums[4] + partial_sums[5] + 
//                                       partial_sums[6] + partial_sums[7]; 
//                                       // Expand based on N

//     // Note: In a fully structural netlist, PPA outputs pure CS (Sum and Carry).
//     // For RTL simulation purposes, we split the reduction.
//     assign sum_out = reduction_result; 
//     assign carry_out = {2*N{1'b0}}; 
// endmodule


module ppa #(parameter N = 8) (
    input  [N*N-1:0] pp,
    output [2*N-1:0] sum_out, carry_out
);
    localparam W = 2*N;
    wire [N*W-1:0]     rows;
    wire [(N-2)*W-1:0] s, c;
    genvar i, j, k;
    generate
      for (i = 0; i < N; i = i + 1) begin : g_row
        for (j = 0; j < W; j = j + 1) begin : g_bit
          if (j >= i && j < i+N) assign rows[i*W+j] = pp[i*N + (j-i)];
          else                   assign rows[i*W+j] = 1'b0;
        end
      end
      for (k = 0; k < N-2; k = k + 1) begin : g_csa
        wire [W-1:0] x, y;
        if (k == 0) begin assign x = rows[0 +: W]; assign y = rows[W +: W]; end
        else        begin assign x = s[(k-1)*W +: W]; assign y = c[(k-1)*W +: W]; end
        wire [W-1:0] z = rows[(k+2)*W +: W];
        assign s[k*W +: W] = x ^ y ^ z;
        assign c[k*W +: W] = ((x & y) | (x & z) | (y & z)) << 1;
      end
    endgenerate
    assign sum_out   = s[(N-3)*W +: W];
    assign carry_out = c[(N-3)*W +: W];
endmodule