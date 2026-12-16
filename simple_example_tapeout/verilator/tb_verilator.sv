`timescale 1ns/1ps
module tb_verilator;
  tb_accum_jtag regression();
  initial if ($test$plusargs("waves")) begin
    $dumpfile("build/accum.vcd");
    $dumpvars(0,tb_verilator);
  end
endmodule
