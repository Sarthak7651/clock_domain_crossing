module toggle_sync
  (
    input in,
    input clk_a,
    input clk_b,
    input rstn,

    output out
  );

  reg q,qs1,qs2,q1,q2;

  always @(posedge clk_a or negedge rstn)
    begin
      if(!rstn)
        begin
          q <= 1'b0;
          q2 <= 1'b0;
        end
      else 
        begin
          q <= in ? !q : q;
          q2 <= q;
        end
    end

  always @(posedge clk_b or negedge rstn)
    begin
      if(!rstn)
        begin
          qs1 <= 1'b0;
          qs2 <= 1'b0;
          q1 <= 1'b0;
        end
      else 
        begin
          qs1 <= q2;
          qs2 <= qs1;
          q1 <= qs2;
        end
    end
  assign out = qs2 ^ q1;
endmodule
