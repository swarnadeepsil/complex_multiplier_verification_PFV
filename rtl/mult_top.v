module mult_top #(parameter N = 8) (
    input  [N-1:0] a, b,
    
    // Verification Control and Inputs
    input  vm,                               // Verification Mode (1 = Verify, 0 = Normal)
    input  [N*N-1:0] vi_ppa,                 // Verification Input for PPA
    input  [2*N-1:0] vi_fsa_sum,             // Verification Input for FSA (Sum)
    input  [2*N-1:0] vi_fsa_carry,           // Verification Input for FSA (Carry)
    
    // Primary and Verification Outputs
    output [2*N-1:0] out,                    // Primary Output
    output [N*N-1:0] vo_ppg,                 // Verification Output from PPG
    output [2*N-1:0] vo_ppa_sum,             // Verification Output from PPA (Sum)
    output [2*N-1:0] vo_ppa_carry            // Verification Output from PPA (Carry)
);

    // Internal wires
    wire [N*N-1:0] pp_int;
    wire [2*N-1:0] ppa_sum_int, ppa_carry_int;

    // 1. Partial Product Generator
    ppg #(N) u_ppg (
        .a(a), 
        .b(b), 
        .pp(pp_int)
    );
    assign vo_ppg = pp_int;

    // --- MUX BOUNDARY 1 ---
    wire [N*N-1:0] ppa_in = vm ? vi_ppa : pp_int;

    // 2. Partial Product Accumulator
    ppa #(N) u_ppa (
        .pp(ppa_in), 
        .sum_out(ppa_sum_int), 
        .carry_out(ppa_carry_int)
    );
    assign vo_ppa_sum = ppa_sum_int;
    assign vo_ppa_carry = ppa_carry_int;

    // --- MUX BOUNDARY 2 ---
    wire [2*N-1:0] fsa_in_sum   = vm ? vi_fsa_sum   : ppa_sum_int;
    wire [2*N-1:0] fsa_in_carry = vm ? vi_fsa_carry : ppa_carry_int;

    // 3. Final Stage Adder
    fsa #(2*N) u_fsa (
        .sum_in(fsa_in_sum), 
        .carry_in(fsa_in_carry), 
        .out(out)
    );

endmodule