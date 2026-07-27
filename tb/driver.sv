`ifndef driver
`define driver

class driver extends uvm_driver#(axi_trx);
	`uvm_component_utils(driver)

	function new(string name="driver",uvm_component parent=null);
		super.new(name,parent);
	endfunction

	virtual axi_if vif;

	axi_trx trx;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		trx=axi_trx::type_id::create("trx");
		if(!uvm_config_db#(virtual axi_if)::get(this,"","vif",vif))
			`uvm_error(get_name,"virtual interface not set for diver")
	endfunction


	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		reset_signals();

		@(posedge vif.ARESETn);
		
	  
		forever begin
        		seq_item_port.get_next_item(req);
        
        		case(req.txn_type)
            		axi_trx::WRITE: begin
                		fork
                    		write_address(req);
                    		write_data_resp(req);
                		join
            		end
            		axi_trx::READ: begin
                		read_address_data(req);
            		end
            		axi_trx::WRITE_READ: begin
                	// write first, then read
                	fork
                    		write_address(req);
                    		write_data_resp(req);
                	join
                	read_address_data(req);
            		end
			axi_trx::CONC_WRITE_READ: begin
                	// write first, then read
                	fork
			begin
                    		write_address(req);
                    		write_data_resp(req);
			end
				read_address_data(req);
                	join
                
            		end
        		endcase
        
        	seq_item_port.item_done();
    		end
	endtask
		


// =========================================================//
// Reset all master-driven signals                          //
// =========================================================//
    task reset_signals();
        vif.master_cb.awvalid <= 0;
        vif.master_cb.awid    <= 0;
        vif.master_cb.awaddr  <= 0;
        vif.master_cb.awlen   <= 0;
        vif.master_cb.awsize  <= 0;
        vif.master_cb.awburst <= 0;

        vif.master_cb.wvalid  <= 0;
        vif.master_cb.wdata   <= 0;
        vif.master_cb.wstrb   <= 0;
        vif.master_cb.wlast   <= 0;

        vif.master_cb.bready  <= 0;

        vif.master_cb.arvalid <= 0;
    	vif.master_cb.arid    <= 0;
        vif.master_cb.araddr  <= 0;
        vif.master_cb.arlen   <= 0;
        vif.master_cb.arsize  <= 0;
        vif.master_cb.arburst <= 0;

        vif.master_cb.rready  <= 0;
    endtask






//======================================================//
//                write address bus                     //
//======================================================//
	task write_address(axi_trx trx);

		@(posedge vif.ACLK)
			vif.master_cb.awid<=trx.awid;
			vif.master_cb.awaddr<=trx.awaddr;
			vif.master_cb.awlen<=trx.awlen;
			vif.master_cb.awsize<=trx.awsize;
			vif.master_cb.awburst<=trx.awburst;
			vif.master_cb.awvalid<=1'b1;
			@(posedge vif.ACLK iff vif.master_cb.awready);
			vif.master_cb.awid<=1'b0;
			vif.master_cb.awaddr<=1'b0;
			vif.master_cb.awvalid<=1'b0;


	endtask

//=====================================================//
//                write data bus and write reponse     //
//=====================================================//

	task write_data_resp(axi_trx trx);	
		
		for(int i=0;i<=trx.awlen+1;i++) begin
			@(posedge vif.ACLK iff vif.master_cb.wready)
			vif.master_cb.wvalid<=1'b1;
			vif.master_cb.wdata<=trx.wdata[i];
			vif.master_cb.wstrb<=trx.wstrb[i];
			vif.master_cb.wlast<=(i==trx.awlen);
			
		end
		vif.master_cb.wvalid<=1'b0;
		vif.master_cb.wlast<=1'b0;

		//write respose bus		
		vif.master_cb.bready<=1'b1;
		@(posedge vif.ACLK iff vif.master_cb.bvalid);
		
		if(vif.master_cb.bresp!=2'b00)
			`uvm_error("BRESP_ERR",$sformatf("write got non_oksy BRESP:%b",vif.master_cb.bresp))
		vif.master_cb.bready<=1'b0;		
	endtask


//=====================================================//
//                read address and data                //
//=====================================================//

	task read_address_data(axi_trx trx);
	
		@(posedge vif.ACLK)
		vif.master_cb.arid<=trx.arid;
		vif.master_cb.araddr<=trx.araddr;
		vif.master_cb.arlen<=trx.arlen;
		vif.master_cb.arsize<=trx.arsize;
		vif.master_cb.arburst<=trx.arburst;
		vif.master_cb.arvalid<=1'b1;
		@(posedge vif.ACLK iff vif.master_cb.arready)
//		wait(vif.master_cb.arready==1'b1 )
		vif.master_cb.arid<=1'b0;
		vif.master_cb.araddr<=1'b0;
		vif.master_cb.arvalid<=1'b0;

		vif.master_cb.rready<=1'b1;
		for(int i=0;i<=trx.arlen;i++)begin
			@(posedge vif.ACLK iff vif.master_cb.rvalid);
			if(vif.master_cb.rresp==2'b10)
				`uvm_error("RRESP_ERR", $sformatf("Read beat %0d got non-OKAY RRESP: %0b", i,vif.master_cb.rresp))
			if (i == trx.arlen && !vif.master_cb.rlast && vif.master_cb.rresp==2'b00 )
                        `uvm_error("RLAST_ERR", "RLAST not asserted on last beat")
		end

		vif.rready<=1'b0;
		
	endtask



endclass


`endif
