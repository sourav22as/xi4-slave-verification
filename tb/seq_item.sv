`ifndef axi_trx
`define axi_trx
`include "tb_defines.sv"
class axi_trx extends uvm_sequence_item;


	typedef enum logic [1:0]{FIXED=2'b00, INCR=2'b01, WRAP=2'b10}burst_type;

	typedef enum {WRITE, READ, WRITE_READ, CONC_WRITE_READ} txn_type_e;
	rand txn_type_e txn_type;

	rand logic [`ADDR_WIDTH-1:0]awaddr;
	rand logic [`ID_WIDTH-1:0]awid;
	rand logic [7:0]awlen;
	rand logic [2:0]awsize;
	rand burst_type awburst;
	logic awvalid;
	logic awready;
	


	rand logic [`DATA_WIDTH-1:0]wdata[];
	rand logic [`DATA_WIDTH/8-1:0]wstrb[];
	rand logic [`DATA_WIDTH-1:0]w_data;
	rand logic [`DATA_WIDTH/8-1:0]w_strb;
	logic wvalid;
	logic wready;
	logic wlast;

	logic bready;
	logic bvalid;
	logic [1:0]bresp;
	logic [`ID_WIDTH-1:0]bid;

	rand logic [`ADDR_WIDTH-1:0]araddr;
	rand logic [`ID_WIDTH-1:0]arid;
	rand logic [7:0]arlen;
	rand logic [2:0]arsize;
	rand burst_type arburst;
	logic arvalid;
	logic arready;

	logic [`DATA_WIDTH-1:0]rdata[];
	logic [`DATA_WIDTH-1:0]r_data;
	logic [`ID_WIDTH-1:0]rid;
	logic [1:0]rresp;
	logic rvalid;
	logic rready;
	logic rlast;

	
	`uvm_object_utils_begin(axi_trx)
		`uvm_field_enum(burst_type,awburst,UVM_ALL_ON)
		`uvm_field_int(awid,UVM_ALL_ON)
		`uvm_field_int(awsize,UVM_ALL_ON)
		`uvm_field_int(awlen,UVM_ALL_ON)
		`uvm_field_int(awaddr,UVM_ALL_ON)
		`uvm_field_int(awvalid,UVM_ALL_ON)
		`uvm_field_int(awready,UVM_ALL_ON)

		`uvm_field_array_int(wdata,UVM_ALL_ON)
		`uvm_field_int(w_data,UVM_ALL_ON)
		`uvm_field_array_int(wstrb,UVM_ALL_ON)
		`uvm_field_int(w_strb,UVM_ALL_ON)
		`uvm_field_int(wlast,UVM_ALL_ON)
		`uvm_field_int(wready,UVM_ALL_ON)
		`uvm_field_int(wvalid,UVM_ALL_ON)

		`uvm_field_int(bready,UVM_ALL_ON)
		`uvm_field_int(bvalid,UVM_ALL_ON)
		`uvm_field_int(bresp,UVM_ALL_ON)
		`uvm_field_int(bid,UVM_ALL_ON)

		`uvm_field_int(araddr,UVM_ALL_ON)
		`uvm_field_int(arid,UVM_ALL_ON)
		`uvm_field_int(arsize,UVM_ALL_ON)
		`uvm_field_int(arlen,UVM_ALL_ON)
		`uvm_field_enum(burst_type,awburst,UVM_ALL_ON)
		`uvm_field_int(arvalid,UVM_ALL_ON)
		`uvm_field_int(arready,UVM_ALL_ON)


		`uvm_field_array_int(rdata,UVM_ALL_ON)
		`uvm_field_int(r_data,UVM_ALL_ON)
		`uvm_field_int(rid,UVM_ALL_ON)
		`uvm_field_int(rresp,UVM_ALL_ON)
		`uvm_field_int(rready,UVM_ALL_ON)
		`uvm_field_int(rvalid,UVM_ALL_ON)
		`uvm_field_int(rlast,UVM_ALL_ON)

	`uvm_object_utils_end

	function new(string name="apb_trx");
		super.new(name);
	endfunction

	constraint wite_addr { soft awaddr  inside {[0:`NUM_REG*4-1]};
				awaddr[1:0]==2'b00;
//				araddr==awaddr;
				}

	constraint addr_overflow{
		if(awburst==INCR)
			soft int'(awaddr>>2)+awlen<`NUM_REG;
//		int'(araddr>>2)+arlen<`NUM_REG;
		}
      	constraint write_size{awsize==3'b010;}
	constraint write_len{awlen<`NUM_REG;}


  	
	constraint wdata_wstrb_size{wdata.size()==awlen+1;
			wstrb.size()==awlen+1;}
	constraint write_strobe{foreach(wstrb[i]){
					wstrb[i] inside {0,1,2,3,4,8,12,15};}
					}
				

	constraint read_addr{soft araddr  inside{[0:`NUM_REG*4]};
				araddr[1:0]==2'b00;}
//	constraint read_addr{araddr==awaddr;}
	constraint read_size{arsize==3'b010;}
	constraint read_len{arlen < `NUM_REG;}
	

	
endclass

`endif
