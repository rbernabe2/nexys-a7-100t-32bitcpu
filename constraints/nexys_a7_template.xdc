# Nexys A7-100T constraint template.
# Uncomment and adapt these constraints when assigning ALU ports to board pins.
# The exact pin names depend on the selected Nexys A7 master XDC file.
#
# Example structure:
# set_property PACKAGE_PIN <PIN> [get_ports {a[0]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {a[0]}]
#
# Repeat for a[7:0], b[7:0], opcode[2:0], result[7:0], zero, carry, and overflow.
# For a clocked wrapper, also constrain the clock period, for example:
# create_clock -period 10.000 -name sys_clk [get_ports clk]
