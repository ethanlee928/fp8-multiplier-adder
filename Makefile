all: compile sim

compile-add:
	vcs tb_fp8_add.v fp8_add.v -debug_all -full64 -kdb

compile-mul: 
	vcs tb_fp8_mul.v fp8_mul.v -debug_all -full64 -kdb

sim:
	./simv -gui

clean:
	rm -r csrc DVEfiles simv.daidir *.vpd simv *.key novas* verdi* *.fsdb
