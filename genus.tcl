# ==============================================================================
# Cadence Genus Synthesis Script for Hierarchical Multiplier Verification
# ==============================================================================

# 1. Initialization and Library Setup
# Pointing to a standard cell library (e.g., SkyWater 130nm timing library)
set_db library {/home/user02/Desktop/EE25M113_genus/tsl18fs120_scl_ss.lib}

# Set top-level module name
set DESIGN mult_top
set N_WIDTH 8

# 2. Read RTL
read_hdl  [list \
    rtl/ppg.v \
    rtl/ppa.v \
    rtl/fsa.v \
    rtl/mult_top.v \
]

# 3. Elaborate Design
elaborate $DESIGN -parameters $N_WIDTH
check_design -unresolved

# 4. Apply Constraints (Combinational Design)
# Even for purely combinational designs, setting max delay constrains the synthesizer 
# to optimize the reduction tree (PPA) and final stage adder (FSA) effectively.
set_time_unit -nanoseconds
set_db /designs/$DESIGN .external_delay_max 2.0
# Define a virtual clock to constrain input-to-output paths
create_clock -name vclk -period 10.0
set_input_delay  0.5 -clock vclk [all_inputs]
set_output_delay 0.5 -clock vclk [all_outputs]

# 5. Synthesis Flow
# a. Generic Synthesis (technology-independent)
syn_generic

# b. Mapping to Target Technology (SkyWater 130nm)
syn_map

# c. Optimization
syn_opt

# 6. Flattening the Netlist
# We explicitly ungroup all hierarchies to generate the completely flat structural 
# netlist required by the Python parser, relying entirely on the VM multiplexers 
# for isolation rather than hierarchical instance boundaries.
ungroup -all -flatten

# Remove assign statements and tie-offs to simplify Python parsing
set_db / .hdl_preserve_assigns false
set_db /designs/$DESIGN .remove_assigns true

# 7. Export Structural Netlist and Reports
write_hdl -equation > ${DESIGN}_flattened_sky130.v
write_reports -min_max timing > ${DESIGN}_timing.rpt
write_reports -area > ${DESIGN}_area.rpt
write_reports -gates > ${DESIGN}_gates.rpt

puts "Synthesis complete. Structural netlist written to ${DESIGN}_flattened_sky130.v"