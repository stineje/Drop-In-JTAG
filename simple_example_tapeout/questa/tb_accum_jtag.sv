`timescale 1ns/1ps
module tb_accum_jtag;
  logic sysclk=0, sys_reset=1, tck=0, trst=1, tms=1, tdi=0;
  wire tdo, success, fail;
  top_accum dut(.*);
  always #2 sysclk = ~sysclk;
  int errors=0, checks=0, edges=0;
  logic [31:0] scan;
  logic [7:0] held;
  logic [8:0] sum;
  logic [28:0] expected;
  int baseline;
  bit done=0;

  always @(posedge dut.dbgclk) edges++;
  task automatic verify(input logic ok, input string label);
    checks++;
    if (ok !== 1'b1) begin
      errors++;
      $display("FAIL %0t %s", $time, label);
    end
  endtask

  // Each transaction begins and ends with TCK low. Sample before
  // the rising shift edge, after falling-edge output enables settle.
  task automatic tick(input bit mode, input bit data);
    tms=mode; tdi=data;
    #10 tck=1;
    #10 tck=0;
    #1;
    // 21 ns period deliberately moves TCK relative to sysclk.
  endtask

  // Enter from Run-Test/Idle and return there. Both paths shift LSB first.
  task automatic transfer(input bit ir, input int n, input logic [31:0] tx,
                          output logic [31:0] rx);
    rx='0;
    tick(1,0);
    if (ir) tick(1,0);
    tick(0,0); tick(0,0);
    for (int k=0; k<n; k++) begin
      rx[k]=tdo;
      tick(k==n-1,tx[k]);
    end
    tick(1,0); tick(0,0);
  endtask

  task automatic instruction(input logic [3:0] opcode);
    logic [31:0] captured;
    transfer(1,4,{28'b0,opcode},captured);
    verify(captured[1:0] === 2'b01, $sformatf("IR capture %h for opcode %h",captured,opcode));
  endtask

  initial begin
    #50000;
    if (!done) $fatal(1,"Timeout");
  end

  initial begin
    $timeformat(-9,1," ns",8);
    #1.25 trst=0;
    repeat(5) tick(1,0);
    verify({dut.acc_internal,success,fail} === 10'b0,"reset");
    trst=1; tick(0,0);
    @(negedge sysclk); #0.2 sys_reset=0;
    repeat(7) @(negedge sysclk);
    verify(dut.acc_internal === 8'h2a && !$isunknown(dut.jtag.clk_gate),
           "cold start: expected known debug clock enable and acc=2A after seven cycles");

    // Exercise the rest independently even if power-up clock gating failed.
    sys_reset=1;
    transfer(0,32,0,scan);
    verify(scan === 32'h1002ac05,$sformatf("reset IDCODE got %h",scan));
    instruction(4'hf);
    transfer(0,16,32'ha5c3,scan);
    verify(scan[15:0] === 16'h4b86,$sformatf("BYPASS got %h",scan));
    instruction(4'h1);
    transfer(0,32,0,scan);
    verify(scan === 32'h1002ac05,$sformatf("selected IDCODE got %h",scan));
    instruction(4'h6);
    instruction(4'h8);
    @(negedge sysclk); #0.2 sys_reset=0;
    for (int i=1; i<=130; i++) begin
      @(negedge sysclk);
      verify(dut.acc_internal === 8'(6*i),$sformatf("cycle %0d acc=%h",i,dut.acc_internal));
      verify(success === (i>=8) && fail === 1'b0,$sformatf("status cycle %0d",i));
    end

    instruction(4'h6);
    repeat(5) @(negedge sysclk);
    held=dut.acc_internal; baseline=edges;
    repeat(12) @(negedge sysclk);
    verify(edges==baseline && dut.acc_internal===held && !$isunknown(held),"HALT");
    instruction(4'h2);
    transfer(0,29,0,scan);
    sum={1'b0,held}+9'd6;
    expected={2'b00,8'h06,held,sum[7:0],(~held[7] & sum[7]),sum[8],(sum[7:0]==0)};
    verify(!$isunknown(scan) && scan[28:0]===expected,
           $sformatf("SAMPLE got %h expected %h",scan,expected));
    verify(edges==baseline,"clock remained halted during SAMPLE");
    baseline=edges;
    instruction(4'h7);
    repeat(10) @(negedge sysclk);
    verify(edges-baseline==1 && dut.acc_internal===sum[7:0],
           $sformatf("STEP expected one edge, got %0d",edges-baseline));
    instruction(4'h8);
    @(negedge sysclk);
    held=dut.acc_internal;
    repeat(4) @(negedge sysclk);
    verify(!$isunknown(held) && dut.acc_internal===(held+8'd24),"RESUME");
    instruction(4'h9);
    repeat(4) @(negedge sysclk);
    verify({dut.acc_internal,success,fail}===10'b0 && dut.dm_reset===1'b1,"debug RESET");
    done=1;
    if (errors != 0) $fatal(1,"REGRESSION FAILED: %0d of %0d checks",errors,checks);
    $display("REGRESSION PASSED: %0d checks",checks);
`ifndef QUESTA_SCRIPT
    $finish;
`endif
  end
endmodule
