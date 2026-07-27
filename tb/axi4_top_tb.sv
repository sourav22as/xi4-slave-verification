`include "uvm_macros.svh"
`include "package.sv"
import uvm_pkg::*;
import axi_pkg::*;

`include "tb_defines.sv"
`include "interface.sv"
`include "axi_slave.sv"


module axi_top_tb;

logic clk;
logic rst_n;

		

initial clk=0;

always #5 clk=~clk;

axi_if intf(.ACLK    (clk),
        .ARESETn (rst_n));

axi_slave #(.DATA_WIDTH(`DATA_WIDTH),
	.ADDR_WIDTH(`ADDR_WIDTH),
	.ID_WIDTH(`ID_WIDTH),
	.NUM_REG(`NUM_REG)
	)
	dut(.ACLK(intf.ACLK),
		.ARESETn(intf.ARESETn),
		.awid(intf.awid),
		.awaddr(intf.awaddr),
		.awsize(intf.awsize),
		.awlen(intf.awlen),
		.awburst(intf.awburst),
		.awvalid(intf.awvalid),
		.awready(intf.awready),

		.wdata(intf.wdata),
		.wstrb(intf.wstrb),
		.wvalid(intf.wvalid),
		.wready(intf.wready),
		.wlast(intf.wlast),

		.bready(intf.bready),
		.bvalid(intf.bvalid),
		.bresp(intf.bresp),
		.bid(intf.bid),

		.araddr(intf.araddr),
		.arid(intf.arid),
		.arsize(intf.arsize),
		.arlen(intf.arlen),
		.arburst(intf.arburst),
		.arvalid(intf.arvalid),
		.arready(intf.arready),

		.rdata(intf.rdata),
		.rid(intf.rid),
		.rresp(intf.rresp),
		.rvalid(intf.rvalid),
		.rready(intf.rready),
		.rlast(intf.rlast)		
		) ;

	initial begin
		rst_n=0;
		#30;
		rst_n=1;
	end

	initial begin
		run_test();
	end
	initial begin
		uvm_config_db#(virtual axi_if)::set(null,"*","vif",intf);
	end

	// =========================================================
    	// Timeout watchdog — kills sim if stuck
    	// =========================================================
    initial begin
        #1_000_000;
        `uvm_fatal("TIMEOUT", "Simulation exceeded 1ms — check for deadlock")
    end
endmodule
