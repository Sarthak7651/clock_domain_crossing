//the previous bad example is without synchronizer in this ckt we use 2ff synchronizer for a safe CDC

module cdc_example
  (
    input clkA,
    input clkB,
    input rst,
    input trigger,//input in clkA domain
    output reg signalB_sync //output safely in clkB domain
  );

  //source ff in clkA domain
  reg signalA;
  always @(posedge clkA or posedge rst) 
    begin
      if(rst)
        signalA <= 1'b0;
      else
        signalA <= trigger;
    end

  /*always @(posedge clkB or posedge rst)
    begin
      if(rst)
         signalB_sync <= 1'b0;
      else
        signalB_sync <= signalA;
    end*/

  //two stage synchronizer in clkB domain
  (*ASYNC_REG = "TRUE"*) reg sync_ff1,sync_ff2; //async reg atribute,check by removing this also
  always @(posedge clkB or posedge rst)
    begin
      if(rst)
        begin
          sync_ff1 <= 1'b0;
          sync_ff2 <= 1'b0;
          signalB_sync <= 1'b0;
        end
      else
        begin
          sync_ff1 <= signalA;
          sync_ff2 <= sync_ff1;
          signalB_sync <= sync_ff2;
        end
    end
endmodule

//constraint
# Define clkA: 100 MHz = 10 ns period
create_clock -period 10.000 -name clkA [get_ports clkA]

# Define clkB: 50 MHz = 20 ns period
create_clock -period 20.000 -name clkB [get_ports clkB]

# Optional: set false path to ignore normal timning analysis between clkA and clkB
# (but do NOT use this if you want CDC tool to analyze crossings!)
set_clock_groups -asynchronous -group clkA -group clkB

set_property PACKAGE_PIN E3 [get_ports clkA]
set_property IOSTANDARD LVCMOS33 [get_ports clkA]
set_property PACKAGE_PIN J15 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]
set_property PACKAGE_PIN L16 [get_ports trigger]
set_property IOSTANDARD LVCMOS33 [get_ports trigger]
set_property PACKAGE_PIN H17 [get_ports signalB_sync]
set_property IOSTANDARD LVCMOS33 [get_ports signalB_sync]
set_property PACKAGE_PIN D5 [get_ports clkB]
set_property IOSTANDARD LVCMOS33 [get_ports clkB]
