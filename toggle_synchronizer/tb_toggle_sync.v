`timescale 1ns/1ps

module toggle_sync_fts_clk_tb();

  reg  in, clkA, clkB, rst;
  wire out;

  toggle_sync_fts_clk dut (
    .in(in),
    .clkA(clkA),
    .clkB(clkB),
    .rst(rst),
    .out(out)
  );

  // Fast clock A (period = 4ns)
  initial begin
    clkA = 1'b0;
    forever #2 clkA = ~clkA;
  end

  // Slow clock B (period = 14ns)
  initial begin
    clkB = 1'b0;
    forever #7 clkB = ~clkB;
  end

  task initialize;
    begin
      @(negedge clkA);
      in  = 1'b0;
      rst = 1'b0;
    end
  endtask

  task reset;
    begin
      @(negedge clkA);
      rst = 1'b1;
      repeat (2) @(negedge clkA);
      rst = 1'b0;
    end
  endtask

  task stimulus;
    begin
      @(negedge clkA);
      in = 1'b1;
      @(negedge clkA);
      in = 1'b0;
    end
  endtask

  // Print whenever an input pulse is driven or an output pulse appears on clkB
  always @(posedge clkB) begin
    if (out === 1'b1)
      $display("[%0t ns] OUT pulse detected on clkB (in=%b, rst=%b)", $time, in, rst);
  end

  initial begin
    $monitor("[%0t ns] in=%b clkA=%b clkB=%b rst=%b out=%b",
             $time, in, clkA, clkB, rst, out);

    initialize;
    reset;

    stimulus;
    #60;
    stimulus;
    #60;
    stimulus;
    #60;
    stimulus;
    #100;

    $finish;
  end

endmodule
