module mux_sync
  (
    input in,
    input en,
    input clk_a,
    input clk_b,
    input rstn,

    output reg out
  );

  reg q,qs1,qs2;
  wire y;

  always @(posedge clk_a or negedge rstn)
    begin
      if(!rstn)
        q <= 1'b0;
      else
        q <= en;
    end

  always @(posedge clk_b or negedge rstn)
    begin
      if(!rstn)
        begin
          qs1 <= 1'b0;
          qs2 <= 1'b0;
          out <= 1'b0;
        end
      else
        begin
          qs1 <= q;
          qs2 <= qs1;
          out <= y;
        end
    end
  assign y = qs2 ? in : out;
endmodule  
