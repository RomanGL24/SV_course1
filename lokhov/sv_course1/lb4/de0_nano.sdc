create_clock -period 20.000 -name i_clk_50 [get_ports {i_clk_50}]
derive_pll_clocks
derive_clock_uncertainty