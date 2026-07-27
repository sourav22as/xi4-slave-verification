`ifndef environment
`define environment

class environment extends uvm_env;

	`uvm_component_utils(environment)

	function new(string name="environment", uvm_component parent=null);
		super.new(name,parent);

	endfunction

	scoreboard scb;
	agent agn;
	axi4_coverage cov;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		scb=scoreboard::type_id::create("scb",this);
		agn=agent::type_id::create("agn",this);
		cov = axi4_coverage::type_id::create("cov", this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		agn.mon.mon_scb.connect(scb.sb_mon);
		agn.mon.mon_scb.connect(cov.analysis_export);
	endfunction
endclass
`endif

