`ifndef test 
`define test
import axi_pkg::*;
class test extends uvm_test;

	`uvm_component_utils(test)

	function new(string name="test", uvm_component parent=null);
		super.new(name,parent);
	endfunction

	environment env;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		env=environment::type_id::create("env",this);
	endfunction

	
endclass


class axi_test extends test;

	`uvm_component_utils(axi_test)

	axi_sequence seq;

	function new(string name="axi_test", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq=axi_sequence::type_id::create("seq");
		seq.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass


class axi_test_direct_seq extends test;

	`uvm_component_utils(axi_test_direct_seq)

	axi_sequence_direct seq2;

	function new(string name="axi_test_direct_seq", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq2=axi_sequence_direct::type_id::create("seq2");
		seq2.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass


class axi_test_one_beat extends test;

	`uvm_component_utils(axi_test_one_beat)

	axi_sequence_one_beat seq3;

	function new(string name="axi_test_one_beat", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq3=axi_sequence_one_beat::type_id::create("seq3");
		seq3.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass

class axi_test_strb extends test;

	`uvm_component_utils(axi_test_strb)

	axi_sequence_strb seq4;

	function new(string name="axi_test_strb", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq4=axi_sequence_strb::type_id::create("seq4");
		seq4.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass


class axi_test_error extends test;

	`uvm_component_utils(axi_test_error)

	axi_sequence_error seq5;

	function new(string name="axi_test_error", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq5=axi_sequence_error::type_id::create("seq5");
		seq5.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass

class axi_test_boundary_addr extends test;

	`uvm_component_utils(axi_test_boundary_addr)

	axi_sequence_boundary_addr seq6;

	function new(string name="axi_test_boundary_addr", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq6=axi_sequence_boundary_addr::type_id::create("seq6");
		seq6.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass

class axi_test_zero_len extends test;

	`uvm_component_utils(axi_test_zero_len)

	axi_sequence_zero_len seq;

	function new(string name="axi_test_zero_len", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq=axi_sequence_zero_len::type_id::create("seq");
		seq.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass


class axi_test_concur_write_read extends test;

	`uvm_component_utils(axi_test_concur_write_read)

	axi_sequence_concur_write_read seq;

	function new(string name="axi_test_concur_write_read", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq=axi_sequence_concur_write_read::type_id::create("seq");
		seq.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass


class axi_test_fixed_len extends test;

	`uvm_component_utils(axi_test_fixed_len)

	axi_sequence_fixed_len seq;

	function new(string name="axi_test_fixed_len", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq=axi_sequence_fixed_len::type_id::create("seq");
		seq.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass


class axi_test_max_len extends test;

	`uvm_component_utils(axi_test_max_len)

	axi_sequence_max_len seq;

	function new(string name="axi_test_max_len", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq=axi_sequence_max_len::type_id::create("seq");
		seq.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass

class axi_test_full_cov extends test;

	`uvm_component_utils(axi_test_full_cov)

	axi_sequence_full_cov seq;

	function new(string name="axi_test_full_cov", uvm_component parent=null);
		super.new(name,parent);
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		phase.raise_objection(this);
		seq=axi_sequence_full_cov::type_id::create("seq");
		seq.start(env.agn.sqr);
		#100ns;
		phase.drop_objection(this);
		
	endtask
endclass

`endif
