module tb_pulse_sync;
  reg in;
  reg clk_a;
  reg clk_b;
  reg rstn;
  wire out;

  pulse_sync DUT (.in(in),.clk_a(clk_a),.clk_b(clk_b),.rstn(rstn),.out(out));

  always 
    begin
      clk_a = 1'b0;
      forever 
        #7 clk_a = ~clk_a;
    end

  always 
    begin
      clk_b = 1'b0;
      forever 
        #2 clk_b = ~clk_b;
    end

  task initialize;
    begin
      @(negedge clk_a)
      in   = 1'b0;
      rstn = 1'b1;
    end
  endtask

  task reset;
    begin
      @(negedge clk_a)
      rstn = 1'b0;
      @(negedge clk_a)
      rstn = 1'b1;
    end
  endtask

  task stimulus;
    begin
      @(negedge clk_a)
      in = 1'b1;
      @(negedge clk_a)
      in = 1'b0;
    end
  endtask

  initial
    begin
      $monitor("t=%0t in=%b clk_a=%b clk_b=%b rstn=%b out=%b",
               $time, in, clk_a, clk_b, rstn, out);
      initialize;
      reset;
      stimulus;
      #40;
      stimulus;
      #40;
      stimulus;
      #100;
      $finish;
    end
endmodule
