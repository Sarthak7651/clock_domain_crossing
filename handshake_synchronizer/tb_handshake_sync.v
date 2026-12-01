`timescale 1ns/1ps

module handshake_sync_tb();

  reg  in;
  reg  clk_a;
  reg  clk_b;
  reg  rstn;
  wire out;

  handshake_sync dut (
    .in(in),
    .clk_a(clk_a),
    .clk_b(clk_b),
    .rstn(rstn),
    .out(out)
  );

  // Clock A: period = 10ns (#5 half-period)
  initial begin
    clk_a = 1'b0;
    forever #5 clk_a = ~clk_a;
  end

  // Clock B: period = 14ns (#7 half-period)
  initial begin
    clk_b = 1'b0;
    forever #7 clk_b = ~clk_b;
  end

  task initialize;
    begin
      @(negedge clk_a);
      in   = 1'b0;
      rstn = 1'b1;
    end
  endtask

  task reset;
    begin
      @(negedge clk_a);
      rstn = 1'b0;
      repeat (2) @(negedge clk_a);
      rstn = 1'b1;
    end
  endtask

  task stimulus;
    begin
      @(negedge clk_a);
      in = 1'b1;
      @(negedge clk_a);
      in = 1'b0;
    end
  endtask

  always @(posedge clk_b) begin
    if (out === 1'b1)
      $display("[%0t ns] OUT pulse detected on clk_b (in=%b, rstn=%b)", $time, in, rstn);
  end

  initial begin
    $monitor("[%0t ns] in=%b clk_a=%b clk_b=%b rstn=%b out=%b",
             $time, in, clk_a, clk_b, rstn, out);

    initialize;
    reset;

    stimulus;
    #200;
    stimulus;
    #200;

    $finish;
  end

endmodule
