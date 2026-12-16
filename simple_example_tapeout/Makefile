.PHONY: check sim synth
check:
	shasum -a 256 -c SHA256SUMS
sim:
	mkdir -p build
	test -d work || vlib work
	vlog -sv -work work -f rtl.f tb_batch.sv
	vsim -c work.tb_top_accum -onfinish exit -l build/scan.log -do "run -all"
	grep -q "All checks PASSED" build/scan.log
synth:
	mkdir -p build
	yosys -l build/synth.log -p "read_verilog -sv -DSYNTHESIS -IJTAG-HDL $(shell grep '\.sv$$' rtl.f | xargs); hierarchy -check -top top_accum; synth -top top_accum; check -assert; stat; write_verilog -noattr build/top_accum.v"

.PHONY: regression
regression:
	vsim -c -do questa/run.do

.PHONY: verilator verilator-build
verilator-build:
	mkdir -p build
	verilator --binary -MAKEFLAGS "PYTHON3=python3 PYTHON=python3" -CFLAGS "-std=c++20" -Wno-fatal --timing --trace -j 4 --timescale 1ns/1ps --top-module tb_verilator --Mdir build/vobj -f rtl.f questa/tb_accum_jtag.sv verilator/tb_verilator.sv
verilator: verilator-build
	./build/vobj/Vtb_verilator $(ARGS)

.PHONY: seeds
seeds: verilator-build
	@set -e; for i in $$(seq 1 100); do ./build/vobj/Vtb_verilator +verilator+rand+reset+2 +verilator+seed+$$i > build/seed-$$i.log 2>&1 || { cat build/seed-$$i.log; exit 1; }; done
	@echo "100 seeds passed"

.PHONY: docs
docs:
	mkdir -p build/docs
	pdflatex -halt-on-error -interaction=nonstopmode -output-directory=build/docs docs/verification.tex
	cp build/docs/verification.pdf docs/verification.pdf
