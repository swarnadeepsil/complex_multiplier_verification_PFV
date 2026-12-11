`timescale 1ns / 1ps

module tb_mult_top();
    parameter N = 8;
    
    // Inputs
    reg [N-1:0] a;
    reg [N-1:0] b;
    reg vm;
    reg [N*N-1:0] vi_ppa;
    reg [2*N-1:0] vi_fsa_sum;
    reg [2*N-1:0] vi_fsa_carry;
    
    // Outputs
    wire [2*N-1:0] out;
    wire [N*N-1:0] vo_ppg;
    wire [2*N-1:0] vo_ppa_sum;
    wire [2*N-1:0] vo_ppa_carry;
    
    // Internal variables for expected results
    reg [2*N-1:0] expected_out;
    integer i;
    
    // Instantiate the Unit Under Test (UUT)
    mult_top #(N) uut (
        .a(a), 
        .b(b), 
        .vm(vm), 
        .vi_ppa(vi_ppa), 
        .vi_fsa_sum(vi_fsa_sum), 
        .vi_fsa_carry(vi_fsa_carry), 
        .out(out), 
        .vo_ppg(vo_ppg), 
        .vo_ppa_sum(vo_ppa_sum), 
        .vo_ppa_carry(vo_ppa_carry)
    );
    
    initial begin
        // Initialize Inputs
        a = 0;
        b = 0;
        vm = 0;
        vi_ppa = 0;
        vi_fsa_sum = 0;
        vi_fsa_carry = 0;
        
        // Wait for global reset
        #100;
        
        $display("=================================================");
        $display("   TESTING NORMAL MULTIPLICATION MODE (vm = 0)   ");
        $display("=================================================");
        vm = 0; // Ensure verification mode is off
        
        // Apply random test vectors for standard N x N multiplication
        for (i = 0; i < 5; i = i + 1) begin
            a = $urandom_range(0, 255);
            b = $urandom_range(0, 255);
            
            // Calculate expected output
            expected_out = a * b;
            
            // Wait for combinational logic to propagate
            #10;
            
            if (out === expected_out)
                $display("[PASS] a=%3d, b=%3d | Expected: %5d | Result: %5d", a, b, expected_out, out);
            else
                $display("[FAIL] a=%3d, b=%3d | Expected: %5d | Result: %5d", a, b, expected_out, out);
        end
        
        $display("\n=================================================");
        $display(" TESTING VERIFICATION MODE (vm = 1) - FSA BYPASS ");
        $display("=================================================");
        vm = 1; // Activate verification multiplexers
        
        // Inject random verification inputs (VI) to test the FSA isolation boundary
        for (i = 0; i < 3; i = i + 1) begin
            vi_fsa_sum = $urandom_range(0, 65535);
            vi_fsa_carry = $urandom_range(0, 65535);
            
            // Expected output for the FSA is the sum of its two verification inputs
            expected_out = vi_fsa_sum + vi_fsa_carry;
            
            #10;
            
            if (out === expected_out)
                $display("[PASS] vi_sum=%5d, vi_carry=%5d | Expected: %5d | Result: %5d", vi_fsa_sum, vi_fsa_carry, expected_out, out);
            else
                $display("[FAIL] vi_sum=%5d, vi_carry=%5d | Expected: %5d | Result: %5d", vi_fsa_sum, vi_fsa_carry, expected_out, out);
        end

        $display("=================================================\n");
        $finish;
    end
endmodule


// iverilog -g2012 -o build\mult_sim.out rtl\*.v rtl_testbench\*.v
// vvp build\mult_sim.out