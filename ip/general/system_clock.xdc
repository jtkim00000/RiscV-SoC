# Physical Urbana oscillator: 100 MHz. Clock IP inputs use No Buffer.
create_clock -name sys_clk -period 10.000 [get_ports clk]

# The independent 100 MHz DDR differential clock enters top.sys_clk_p/n.
# MIG generates its own create_clock and C1/B1 LVDS_25 pin constraints.
# Do not duplicate that root clock here.
