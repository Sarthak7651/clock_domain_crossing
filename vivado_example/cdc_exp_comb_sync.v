module cdc_demo
  (
    input clkA,
    input clkB,
    input rstA,
    input rstB,

    input a,
    input b,
    input [7:0] lutram_in,
    input sel,
    output y
  );

  //Register all input signals in clkA domain (source domain)
  reg a_cklA,b_clkA,sel_clkA;
  always @(posedge clka)
    begin
      a_clkA <= a;
      b_cklA <= b;
      sel_clkA < sel;
    end

  //=====CDC-10:combinational logic before sycnhronizer=====
  wire cdc10_comb = a_clkA & b_clkA;
  wire comb_f = cdc10_comb & 1'b1;

  /*
  //registered output of combinational ouptut
  reg comb_f_r;
  always @(posedge clkA)
  begin
  comb_f_r <= comb_f;
  end
*/
  reg sync1,sync2;
  always @(posedge clkB)
    begin
      sync1 <= comb_f; //First stage
      sync2 <= sync1;
    end
  assign y = sync2;
endmodule

//use previous constraints
    
  


      
