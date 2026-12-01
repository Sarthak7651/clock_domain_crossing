module handshake_sync
  (
    input in,
    input clk_a,
    input clk_b,
    input rstn,
    output reg out
  );

  wire q; //ack mux output
  reg q1; //final output to convert output pulse
  reg ack; //assign to ack value
  reg valid; //valdi signal
  reg qs1,qs2; //sychronizer for clk_b
  reg qs3,qs4; //synchronizer for clk_a

  always @(posedge clk_a or negedge rstn)
    begin
      if(!rstn)
        begin
          valid <= 1'b0;
          qs3 <= 1'b0;
          qs4 <= 1'b0;
          ack <= 1'b0;
        end
      else 
        begin
          valid <= in ? 1'b1 : q;
          qs3 <= q1;
          qs4 <= qs3;
          ack <= qs4;
        end
    end

  assign q = ack ? 1'b0 : valid;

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
          qs1 <= valid;
          qs2 <= qs1;
          q1 <= qs2;
          out <= !q1 & qs2;
        end
    end
endmodule
          
