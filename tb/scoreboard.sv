`ifndef scoreboard
`define scoreboard
class scoreboard extends uvm_scoreboard;
	`uvm_component_utils(scoreboard)

	uvm_analysis_imp#(axi_trx,scoreboard)sb_mon;

	axi_trx trx_sc,trx_rc;

	axi_trx write_data_q[$];
	axi_trx read_data_q[$];
	
	logic [`DATA_WIDTH-1:0] ref_reg[0:`NUM_REG-1];

	function new(string name="scoreboard", uvm_component parent);
		super.new(name,parent);
		sb_mon=new("sb_mon",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		trx_sc=axi_trx::type_id::create("trx_sc");
		foreach(ref_reg[i])
			ref_reg[i]=0;
	endfunction

	

	logic [`ADDR_WIDTH-1:0]addr_curt;
	int indx,indx_cm;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		forever begin
			wait(read_data_q.size()!=0);
			trx_rc=read_data_q.pop_front();
		//	trx.print();
			compare(trx_rc);
		end
	
	endtask
		
	int count_len=0;
	int j=0;
	int burst;
	function void write(axi_trx trx);
		if(trx.awvalid==1 && trx.awready==1)begin
			this.trx_sc=trx;
		end
		
		if(trx.wvalid==1 && trx.wready==1)begin
			write_data_q.push_back(trx);
			write_reg(trx);			
		end
	//	trx.print();
		
		if(trx.arvalid==1 && trx.arready==1) begin
			burst=trx.arburst;
			indx_cm = int'(trx.araddr >> 2);
        			$display("AR captured: araddr=%0h indx_cm=%0d", trx.araddr, indx_cm);
			if(trx.araddr>=64)begin
				`uvm_error(get_name,$sformatf("address out of bound araddr=%0h",trx.araddr))
			end
		end

		if(trx.rvalid==1 && trx.rready==1)begin
			read_data_q.push_back(trx);
		end
	endfunction

	virtual function void write_reg(axi_trx trx);
		if(trx_sc.awaddr>=64)begin
			`uvm_error(get_name,$sformatf("address out of bound awaddr=%0h",trx_sc.awaddr))
		end
		else begin
			if(count_len==0 || trx_sc.awburst==axi_trx::FIXED)begin
				addr_curt=trx_sc.awaddr;
				indx=int'(addr_curt>>2);
				$display(" | index=%0d | addr_curt=%0d",indx,addr_curt);
		 	end
			foreach(trx.w_strb[i])begin
				ref_reg[indx][i*8+:8]=(trx.w_strb[i])?trx.w_data[i*8+:8]:0;

			end
		
			$display("reg=%p",ref_reg);
			if(count_len==trx_sc.awlen  || trx_sc.awburst==axi_trx::FIXED)
				count_len=0;
			else begin
				count_len=count_len+1;
			//	indx=indx+(1<<trx_sc.awsize);
				if(trx_sc.awburst == axi_trx::INCR)
				indx=indx+1;
			//	$display(" | index=%0d | awsize=%0d",indx,trx_sc.awsize);
			end
			$display(" count=%0d |  addr_curt=%0d | index=%0d | awlen=%0d ",count_len,addr_curt,indx,trx.awlen);
		end
		
	endfunction



	function void compare(axi_trx trx);
		 if(indx_cm >= `NUM_REG) begin
       			 // out of range read — expect SLVERR
        		if(trx.rresp == 2'b10)
            			`uvm_info(get_name(), $sformatf("PASS: SLVERR correct for out-of-range read idx=%0d", indx_cm), UVM_MEDIUM)
        		else
            		`uvm_error(get_name(), $sformatf("FAIL: expected SLVERR for idx=%0d but got rresp=%0b", indx_cm, trx.rresp))
    		end 
		else begin
        		if(ref_reg[indx_cm] === trx.r_data)
            			`uvm_info(get_name(), $sformatf("DATA MATCHED idx=%0d expct=%0h rcvd=%0h",indx_cm, ref_reg[indx_cm], trx.r_data), UVM_NONE)
        		else
            			`uvm_error(get_name(), $sformatf("DATA MISMATCH idx=%0d expct=%0h rcvd=%0h",indx_cm, ref_reg[indx_cm], trx.r_data))
   		end
		if(burst==axi_trx::INCR)
			indx_cm = indx_cm + 1;
		
			
	endfunction

endclass
`endif
