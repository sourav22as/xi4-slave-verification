`ifndef monitor
`define monitor

class monitor extends uvm_monitor;
	`uvm_component_utils(monitor)
	
	virtual axi_if vif;
	axi_trx trx;

	uvm_analysis_port#(axi_trx)mon_scb;
	function new(string name="monitor", uvm_component parent=null);
		super.new(name,parent);
		mon_scb=new("mon_scb",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db#(virtual axi_if)::get(this,"","vif",vif))
			`uvm_error(get_name(),"virtual interface not set for monitor")
	endfunction

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		forever begin
		
			@(vif.monitor_cb);
			if((vif.monitor_cb.awvalid==1 && vif.monitor_cb.awready==1)||
				(vif.monitor_cb.wready==1 && vif.monitor_cb.wvalid==1)||
				(vif.monitor_cb.bready==1 && vif.monitor_cb.bvalid==1))begin
				trx = axi_trx::type_id::create("trx");
				trx.awvalid=vif.monitor_cb.awvalid;
				trx.awready=vif.monitor_cb.awready;
				trx.awaddr= vif.monitor_cb.awaddr;
				trx.awid=vif.monitor_cb.awid;
				trx.awsize=vif.monitor_cb.awsize;
				trx.awlen=vif.monitor_cb.awlen;
				$cast(trx.awburst,vif.monitor_cb.awburst);
			
			
				trx.wvalid=vif.monitor_cb.wvalid;
				trx.wready=vif.monitor_cb.wready;
				trx.w_data=vif.monitor_cb.wdata;
				trx.w_strb=vif.monitor_cb.wstrb;
				trx.wlast=vif.monitor_cb.wlast;
			
				
				trx.bvalid=vif.monitor_cb.bvalid;
				trx.bready=vif.monitor_cb.bready;
				trx.bresp=vif.monitor_cb.bresp;
				trx.bid=vif.monitor_cb.bid;
				mon_scb.write(trx);
			end
		
			if((vif.monitor_cb.arready==1 && vif.monitor_cb.arvalid==1)||(vif.monitor_cb.rready==1 && vif.monitor_cb.rvalid==1))begin
				trx = axi_trx::type_id::create("trx");
				trx.awlen=vif.monitor_cb.awlen;
				trx.awsize=vif.monitor_cb.awsize;
				trx.arvalid=vif.monitor_cb.arvalid;
				trx.arready=vif.monitor_cb.arready;
				trx.araddr=vif.monitor_cb.araddr;
				trx.arid=vif.monitor_cb.arid;
				trx.arlen=vif.monitor_cb.arlen;
				trx.arsize=vif.monitor_cb.arsize;
				$cast(trx.arburst,vif.monitor_cb.arburst);
				
				trx.rready=vif.monitor_cb.rready;
				trx.rvalid=vif.monitor_cb.rvalid;
				trx.r_data=vif.monitor_cb.rdata;
				trx.rid=vif.monitor_cb.rid;
				trx.rlast=vif.monitor_cb.rlast;
				trx.rresp=vif.monitor_cb.rresp;
				trx.rlast=vif.monitor_cb.rlast;
				mon_scb.write(trx);
				$display("time=%0t | rdata=%0h",$time,vif.monitor_cb.rdata);
			//	trx.print();
			end
				
		end
	endtask
endclass
`endif
