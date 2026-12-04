//constraint
# Define clkA: 100 MHz = 10 ns period
create_clock -period 10.000 -name clkA [get_ports clkA]

# Define clkB: 50 MHz = 20 ns period
create_clock -period 20.000 -name clkB [get_ports clkB]

# Optional: set false paths between clk domains if no handshake is used
# This avoids reporting unrealistic timing violations
#set_clock_groups -asynchronous -group clkA -group clkB

#set_property PACKAGE_PIN E3 [get_ports clkA]
#set_property IOSTANDARD LVCMOS33 [get_ports clkA]
#set_property PACKAGE_PIN J15 [get_ports rst]
#set_property IOSTANDARD LVCMOS33 [get_ports rst]
#set_property PACKAGE_PIN L16 [get_ports trigger]
#set_property IOSTANDARD LVCMOS33 [get_ports trigger]
#set_property PACKAGE_PIN H17 [get_ports signalB_sync]
#set_property IOSTANDARD LVCMOS33 [get_ports signalB_sync]
#set_property PACKAGE_PIN D5 [get_ports clkB]
#set_property IOSTANDARD LVCMOS33 [get_ports clkB]
