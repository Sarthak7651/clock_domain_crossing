module tb_two_ff_sync;

reg din,clk_a,clk_b,rst;

wire out;

  two_ff_sync dut (.din(din),.clk_a(clk_a),.clk_b(clk_b),.rst(rst),.out(out));

always
begin
    clk_a=1'b0;
    forever
        #5 clk_a = ~clk_a;
end

always
begin
    clk_b=1'b0;
    forever
        #6 clk_b = ~clk_b;
end

task initialize;
begin
  @(negedge clk_a)
    d=1'b0;
end
endtask

task reset;
begin
  @(negedge clk_a)
    rst=1'b1;
  @(negedge clk_a)
    rst=1'b0;
end
endtask

task stimulus(input i);
begin
  @(negedge clk_a)
    d=i;
  @(negedge clk_a);
  @(negedge clk_a);
end
endtask

initial
begin
    $monitor("d=%b,clkA=%b,clkB=%b,rst=%b,out=%b",d,clkA,clkB,rst,out);
    initialize;
    reset;
    stimulus(1'b1);
    stimulus(1'b0);
    stimulus(1'b1);
    stimulus(1'b0);
    #100;
    $finish;
end

endmodule
