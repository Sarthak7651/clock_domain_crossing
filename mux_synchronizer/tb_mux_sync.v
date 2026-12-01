module tb_mux_sync;

  reg in, en, clk_a, clk_b, rstn;
  wire out;

  // 1. Fixed module name and port connections
  mux_sync dut (
    .in(in),
    .en(en),
    .clk_a(clk_a),
    .clk_b(clk_b),
    .rstn(rstn),
    .out(out)
  );

  // Clock A: 10ns period (100 MHz)
  initial begin
    clk_a = 1'b0;
    forever #5 clk_a = ~clk_a;
  end

  // Clock B: 16ns period (62.5 MHz)
  initial begin
    clk_b = 1'b0;
    forever #8 clk_b = ~clk_b;
  end

  task initialize;
    begin
      in   = 1'b0;
      en   = 1'b0;
      rstn = 1'b1;
    end
  endtask

  // 2. Fixed active-low reset polarity and duration
  task reset;
    begin
      @(negedge clk_a);
      rstn = 1'b0; // Assert active-low reset
      repeat(2) @(negedge clk_b); // Hold across slower clock domain
      rstn = 1'b1; // De-assert reset
    end
  endtask

  // 3. Combined data + enable pulse so 'in' is stable while 'en' propagates
  task send_data(input data_val);
    begin
      @(negedge clk_a);
      in = data_val;          // Set data first so it is stable
      @(negedge clk_a);
      en = 1'b1;              // Assert enable
      repeat(3) @(negedge clk_b); // Hold enable long enough for 2-FF sync in clk_b
      @(negedge clk_a);
      en = 1'b0;              // De-assert enable
      @(negedge clk_b);       // Wait for qs2 to go low before changing 'in'
    end
  endtask

  initial begin
    $monitor("time=%0t | rstn=%b | in=%b, en=%b | qs2=%b | out=%b", 
             $time, rstn, in, en, dut.qs2, out);
    
    initialize;
    reset;

    // Test transferring '1'
    send_data(1'b1);
    #50;

    // Test transferring '0'
    send_data(1'b0);
    #50;

    // Test transferring '1' again
    send_data(1'b1);
    #100;

    $finish;
  end

endmodule
