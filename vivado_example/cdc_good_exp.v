//the previous bad is without synchronizer in this ckt we use 2ff synchronizer for a safe CDC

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
  (*ASYNC_REG = "TRUE"*) reg sync_ff1,sync_ff2;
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
