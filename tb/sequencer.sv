`ifndef axi_sequencer
`define axi_sequencer
`include "tb_defines.sv"

class axi_sequencer extends uvm_sequencer#(axi_trx);

	`uvm_component_utils(axi_sequencer)

	function new(string name="axi_sequencer",uvm_component parent=null);
		super.new(name,parent);
	endfunction

	
endclass
`endif

