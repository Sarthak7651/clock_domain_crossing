module tb_two_ff_sync;

  reg  din;
  reg  clk_a;
  reg  clk_b;
  reg  rstn;
  wire out;

  two_ff_sync dut (.din  (din),.clk_a(clk_a),.clk_b(clk_b),.rstn (rstn),.out  (out));

  // Clock generation (period 10 for clk_a, period 12 for clk_b)
  initial clk_a = 1'b0;
  always #5 clk_a = ~clk_a;

  initial clk_b = 1'b0;
  always #6 clk_b = ~clk_b;

  task initialize;
    begin
      din  = 1'b0;
      rstn = 1'b1;
    end
  endtask

  task apply_reset;
    begin
      @(negedge clk_a);
      rstn = 1'b0;
      @(negedge clk_a);
      @(negedge clk_a);
      rstn = 1'b1;
    end
  endtask

  task stimulus(input reg val);
    begin
      @(negedge clk_a);
      din = val;
      repeat (3) @(posedge clk_a);
    end
  endtask

  initial begin
    $monitor("t=%0t | rstn=%b din=%b clk_a=%b clk_b=%b out=%b",
             $time, rstn, din, clk_a, clk_b, out);
    initialize;
    apply_reset;
    stimulus(1'b1);
    stimulus(1'b0);
    stimulus(1'b1);
    stimulus(1'b0);
    #100;
    $finish;
  end

endmodule
