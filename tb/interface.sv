`include "tb_defines.sv"

interface axi_if(
	input logic ACLK,
	input logic ARESETn
	);

//write address channel signals
logic [`ADDR_WIDTH-1:0]awaddr;
logic [`ID_WIDTH-1:0]awid;
logic [7:0]awlen;
logic [2:0]awsize;
logic [1:0]awburst;
logic awvalid;
logic awready;

//write channel
logic [`DATA_WIDTH-1:0]wdata;
logic [`DATA_WIDTH/8-1:0]wstrb;
logic wvalid;
logic wready;
logic wlast;

//write response channel
logic bready;
logic bvalid;
logic [1:0]bresp;
logic [`ID_WIDTH-1:0]bid;

//read address channel
logic [`ADDR_WIDTH-1:0]araddr;
logic [`ID_WIDTH-1:0]arid;
logic [7:0]arlen;
logic [2:0]arsize;
logic [1:0]arburst;
logic arvalid;
logic arready;

//read channel
logic [`DATA_WIDTH-1:0]rdata;
logic [`ID_WIDTH-1:0]rid;
logic [1:0]rresp;
logic rvalid ;
logic rready;
logic rlast;


//master clocking block 

clocking master_cb@(posedge ACLK);
	default input #1 output #1;
	
	//AW master drives
	output awid,awaddr,awlen,awsize,awburst,awvalid;
	//AW master samples
	input awready;

	//w master drives
	output wdata,wstrb,wvalid,wlast;
	//w master samples
	input wready;

	//B master drives
	output bready;
	//B master samples
	input bvalid,bresp,bid;

	//AR master drives
	output arid,araddr,arlen,arsize,arburst,arvalid;
	//AR master samples
	input arready;

	//R master drives
	output rready;
	//R master samples
	input rid,rdata,rresp,rvalid,rlast;


endclocking

//monitor clocking block
clocking monitor_cb@(posedge ACLK);
	default input #1;

	input awid, awaddr, awlen, awsize, awburst, awvalid, awready;
        input wdata, wstrb, wlast, wvalid, wready;
        input bid, bresp, bvalid, bready;
        input arid, araddr, arlen, arsize, arburst, arvalid, arready;
        input rid, rdata, rresp, rlast, rvalid, rready;

endclocking

//modeports

modport MASTER(clocking master_cb,input ACLK, ARESETn);

modport MONITOR(clocking monitor_cb,input ACLK,ARESETn);

modport SLAVE(
	input  awid, awaddr, awlen, awsize, awburst, awvalid,
        output awready,
        input  wdata, wstrb, wlast, wvalid,
        output wready,
        output bid, bresp, bvalid,
        input  bready,
        input  arid, araddr, arlen, arsize, arburst, arvalid,
        output arready,
        output rid, rdata, rresp, rlast, rvalid,
        input  rready,
        input  ACLK, ARESETn
       	);

endinterface
