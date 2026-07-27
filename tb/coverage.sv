`ifndef axi4_coverage
`define axi4_coverage

class axi4_coverage extends uvm_subscriber #(axi_trx);
    	`uvm_component_utils(axi4_coverage)

   	axi_trx trx;



    	// 1. Write Address Channel Coverage
    	covergroup cg_write_address;

        	// Burst type
        	cp_awburst: coverpoint trx.awburst {
            		bins fixed = {axi_trx::FIXED};
            		bins incr  = {axi_trx::INCR};
        	}

        	// Burst length
        	cp_awlen: coverpoint trx.awlen {
            		bins single    = {0};           // 1 beat
            		bins short     = {[1:3]};       // 2-4 beats
            		bins medium_    = {[4:7]};       // 5-8 beats
            		bins long_b    = {[8:14]};      // 9-15 beats
            		bins max_len   = {15};          // 16 beats
        	}

        	// Address range
        	cp_awaddr: coverpoint trx.awaddr {
            		bins first_reg  = {32'h0};              // register 0
           		bins last_reg   = {32'h3C};             // register 15
            		bins mid_range  = {[32'h4:32'h38]};     // middle registers
            		bins out_range  = {[32'h40:32'hFFFFFFFF]}; // out of range
        	}

        	// Transfer size
        	cp_awsize: coverpoint trx.awsize {
           		bins word = {3'b010};   // 4 bytes — only supported
        	}

        	// Cross burst type with length
        	cx_burst_len: cross cp_awburst, cp_awlen;

        	// Cross address with burst length
        	cx_addr_len: cross cp_awlen,cp_awaddr{ignore_bins addr_exclude= binsof(cp_awaddr.out_range);}

    	endgroup

    	// 2. Write Data Channel Coverage
    	covergroup cg_write_data;

        	// WSTRB patterns
        	cp_wstrb: coverpoint trx.w_strb {
            		
           		bins byte0_only  = {4'b0001};   
            		bins byte1_only  = {4'b0010};
            		bins byte2_only  = {4'b0100};
           		bins byte3_only  = {4'b1000};   
            		bins lower_half  = {4'b0011};   
            		bins upper_half  = {4'b1100};   
            		bins all_bytes   = {4'b1111}; 
        	}

        	// Data values — corner cases
        	cp_wdata: coverpoint trx.w_data {
            		bins zero        = {32'h0};
            		bins all_ones    = {32'hFFFFFFFF};
            		bins alternating = {[32'h00000001:32'hfffffffe]};
            		bins random      = default;
        	}

    	endgroup

    	// 3. Write Response Coverage
    	covergroup cg_write_response;

        	cp_bresp: coverpoint trx.bresp {
            		bins okay   = {2'b00};   // normal write
            		bins slverr = {2'b10};   // out of range write
        }

    	endgroup

    	// 4. Read Address Channel Coverage
    	covergroup cg_read_address;

        	cp_arburst: coverpoint trx.arburst {
            		bins fixed = {axi_trx::FIXED};
            		bins incr  = {axi_trx::INCR};
        	}

        	cp_arlen: coverpoint trx.arlen {
            		bins single  = {0};
            		bins short   = {[1:3]};
            		bins medium_  = {[4:7]};
            		bins long_b  = {[8:14]};
            		bins max_len = {15};
        	}

        	cp_araddr: coverpoint trx.araddr {
            		bins first_reg = {32'h0};
            		bins last_reg  = {32'h3C};
            		bins mid_range = {[32'h4:32'h38]};
            		bins out_range = {[32'h40:32'hFFFFFFFF]};
        	}

        	cp_arsize: coverpoint trx.arsize {
            		bins word = {3'b010};
        	}

        	cx_burst_len: cross cp_arburst, cp_arlen;
        	cx_addr_len:  cross cp_arlen,cp_araddr{ignore_bins addr_exclude= binsof(cp_araddr.out_range);}

    	endgroup

    	// 5. Read Response Coverage
    	covergroup cg_read_response;

        	cp_rresp: coverpoint trx.rresp {
            		bins okay   = {2'b00};
            		bins slverr = {2'b10};
        	}

    	endgroup

	function new(string name="axi4_coverage", uvm_component parent=null);
        	super.new(name, parent);
        	cg_write_address  = new();
        	cg_write_data     = new();
        	cg_write_response = new();
        	cg_read_address   = new();
        	cg_read_response  = new();
        
    	endfunction
   

    	function void build_phase(uvm_phase phase);
        	super.build_phase(phase);
   	endfunction

    	function void write(axi_trx t);
        	trx = t;

        	

        	if(trx.awvalid && trx.awready) begin
            		cg_write_address.sample();
        	end

        	if(trx.wvalid && trx.wready) begin
            		cg_write_data.sample();
        	end

        	if(trx.bvalid && trx.bready) begin
            		cg_write_response.sample();
            
        	end

        	// read path coverage
        	if(trx.arvalid && trx.arready) begin
            		cg_read_address.sample();
            
        	end

        	if(trx.rvalid && trx.rready) begin
            		cg_read_response.sample();
        	end

    	endfunction


endclass
`endif

