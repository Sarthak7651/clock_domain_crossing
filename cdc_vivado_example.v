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

  always @(posedge clkB or posedge rst)
    begin
      if(rst)
         signalB_sync <= 1'b0;
      else
        signalB_sync <= signalA;
    end
endmodule

        
    
    
