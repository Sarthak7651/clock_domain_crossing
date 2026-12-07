//in this example we remove manual 2ff synchronizer and use xilinx primitive
/*
how to find primitive in vivado :-
open project -> go to language templet -> search for xpm(xilinx primitive) -> xpm_cdc(select which is suitable for your design)
*/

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

   // Xilinx-provided CDC single-bit synchronizer
    xpm_cdc_single #(
        .DEST_SYNC_FF(2),   // Number of sync stages in dest clk domain
        .INIT_SYNC_FF(0),   // No reset value for sync registers
        .SIM_ASSERT_CHK(1), // Enable simulation checks
        .SRC_INPUT_REG(0)  // Already registered in clkA domain
    ) xpm_cdc_inst (
        .dest_clk(clkB),
        .dest_out(signalB_sync),
        .src_clk(clkA),      
        .src_in(signalA)
    );

endmodule

//constraint
# Define clkA: 100 MHz = 10 ns period
create_clock -period 10.000 -name clkA [get_ports clkA]

# Define clkB: 50 MHz = 20 ns period
create_clock -period 20.000 -name clkB [get_ports clkB]

# Optional: set false paths between clk domains if no handshake is used
# This avoids reporting unrealistic timing violations
set_clock_groups -asynchronous -group clkA -group clkB

