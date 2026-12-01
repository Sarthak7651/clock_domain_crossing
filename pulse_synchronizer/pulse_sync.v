module pulse_sync
  (
    input in,
    input clk_a,
    input clk_b,
    input rstn,

    output reg out
  );

  reg q,qs1,qs2,q1;

  always @(posedge clk_a or negedge rstn)
    begin
      if(!rstn)
        q <= 1'b0;
      else 
        q <= in;
    end

  always @(posedge clk_b or negedge rstn)
    begin
      if(!rstn)
        begin
          qs1 <= 1'b0;
          qs2 <= 1'b0;
          q1 <= 1'b0;
          out <= 1'b0;
        end
      else 
        begin
          qs1 <= q;
          qs2 <= qs1;
          q1 <= qs2;
          out <= ~q1 & qs2;
        end
    end
endmodule
