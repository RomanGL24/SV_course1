# SDC constraints for Variant 4
# Clock: 100 MHz (period = 10 ns)
# Create base clock
create_clock -name i_clk -period 10.000 [get_ports i_clk]

# Derive PLL clocks (if used)
derive_pll_clocks

# Derive clock uncertainty
derive_clock_uncertainty