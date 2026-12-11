create_clock -name vclk -period 10

set_input_delay 2 -clock vclk [all_inputs]

set_output_delay 2 -clock vclk [all_outputs]