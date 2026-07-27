`ifndef axi_sequence
`define axi_sequence
`include "tb_defines.sv"

class axi_sequence extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence)

	function new(string name="axi_sequence");
		super.new(name);
	endfunction

	task body();
		axi_trx trx;
		repeat(5)begin
			trx=axi_trx::type_id::create("trx");
			start_item(trx);
			assert(trx.randomize() with{ awburst == axi_trx::INCR;
					txn_type == axi_trx::WRITE_READ;
					arburst == axi_trx::INCR;
					awaddr==araddr;
					awlen==arlen;
					});
			for(integer i = 0; i <= trx.awlen; i++)
        			trx.wstrb[i] = 4'b1111;
			finish_item(trx);
			trx.print();
		end
	endtask
	
endclass

class axi_sequence_direct extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_direct)

	function new(string name="axi_sequence_direct");
		super.new(name);
	endfunction
	
	int count=1;
	task body();
    		axi_trx trx, trx2;

    		// Write transaction
    		trx = axi_trx::type_id::create("trx");
   		start_item(trx);
    		if(!trx.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::INCR;
        		awaddr   == 32'd0;
        		awlen    == 15;
    		})
        	`uvm_fatal("RAND", "write randomize failed")

   		for(integer i = 0; i <= trx.awlen; i++)begin
        		trx.wdata[i] = i + 10;
			trx.wstrb[i] = 4'b1111;
		end

    		finish_item(trx);

    		// Read transaction — same address
    		trx2 = axi_trx::type_id::create("trx2");
    		start_item(trx2);
    		if(!trx2.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::INCR;
        		araddr   == 32'd0;
        		arlen    == 15;
    		})
        	`uvm_fatal("RAND", "read randomize failed")

    		finish_item(trx2);   
	endtask
	
endclass

class axi_sequence_one_beat extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_one_beat)

	function new(string name="axi_sequence_one_beat");
		super.new(name);
	endfunction

	task body();
    		axi_trx trx, trx2;

    		// Write transaction
    		trx = axi_trx::type_id::create("trx");
   		start_item(trx);
    		if(!trx.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::FIXED;
			awaddr   == 32'd4;
        		awlen    == 0;
    		})
		`uvm_fatal("RAND", "write randomize failed")
		for(integer i = 0; i <= trx.awlen; i++)begin
        		trx.wstrb[i] = 4'b1111;
		end
        	

   		
    		finish_item(trx);

    		// Read transaction — same address
    		trx2 = axi_trx::type_id::create("trx2");
    		start_item(trx2);
    		if(!trx2.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::FIXED;
        		araddr   == 32'd4;
        		arlen    == 0;
    		})
        	`uvm_fatal("RAND", "read randomize failed")

    		finish_item(trx2);   
	endtask
	
endclass


class axi_sequence_max_len extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_max_len)

	function new(string name="axi_sequence_max_len");
		super.new(name);
	endfunction

	task body();
    		axi_trx trx, trx2, trx3,trx4, trx5,trx6, trx7;

    		// Write transaction
    		trx = axi_trx::type_id::create("trx");
   		start_item(trx);
    		if(!trx.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::INCR;
			awaddr   == 32'd0;
        		awlen    == 8'd15;
    		})
        	`uvm_fatal("RAND", "write randomize failed")

   		
    		finish_item(trx);

    		// Read transaction — same address
    		trx2 = axi_trx::type_id::create("trx2");
    		start_item(trx2);
    		if(!trx2.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::INCR;
        		araddr   == 32'd0;
        		arlen    == 8'd15;
    		})
        	`uvm_fatal("RAND", "read randomize failed")

    		finish_item(trx2); 

			

    		// Write transaction
    		trx3 = axi_trx::type_id::create("trx3");
   		start_item(trx3);
    		if(!trx3.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::INCR;
			awaddr   == 32'h3c;
        		awlen    == 8'd15;
    		})
        	`uvm_fatal("RAND", "write randomize failed")

   		
    		finish_item(trx3);

    		// Read transaction — same address
    		trx4 = axi_trx::type_id::create("trx4");
    		start_item(trx4);
    		if(!trx4.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::INCR;
        		araddr   == 32'h3c;
        		arlen    == 8'd15;
    		})
        	`uvm_fatal("RAND", "read randomize failed")
		finish_item(trx4);


			// Write transaction

    		trx5 = axi_trx::type_id::create("trx5");
   		start_item(trx5);
    		if(!trx5.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::FIXED;
			awaddr   == 32'h3c;
        		awlen    == 8'd15;
    		})
        	`uvm_fatal("RAND", "write randomize failed")

   		
    		finish_item(trx5);

    		// Read transaction — same address
    		trx6 = axi_trx::type_id::create("trx6");
    		start_item(trx6);
    		if(!trx6.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::FIXED;
        		araddr   == 32'h3c;
        		arlen    == 8'd15;
    		})
        	`uvm_fatal("RAND", "read randomize failed")
    		finish_item(trx6);


		trx7=axi_trx::type_id::create("trx7");
		start_item(trx7);
		assert(trx7.randomize() with{ awburst == axi_trx::FIXED;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::FIXED;
				awaddr==32'h4;
				awaddr==araddr;
				awlen== 8'd15;
				awlen==arlen;
				});
		for(integer i = 0; i <= trx7.awlen; i++)
        		trx7.wstrb[i] = 4'b1111;
		finish_item(trx7);	
	endtask
	
endclass

class axi_sequence_error extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_error)

	function new(string name="axi_sequence_error");
		super.new(name);
	endfunction

	task body();
    		axi_trx trx, trx2;

    		// Write transaction
    		trx = axi_trx::type_id::create("trx");
   		start_item(trx);
    		if(!trx.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::FIXED;
			awlen    == 1'b0;
			awaddr > 32'h3c;
    		})
		`uvm_fatal("RAND", "write randomize failed")
		for(integer i = 0; i <= trx.awlen; i++)begin
        		trx.wstrb[i] = 4'b1111;
		end
        	

   		
    		finish_item(trx);
		 trx.print();
    		// Read transaction — same address
    		trx2 = axi_trx::type_id::create("trx2");
    		start_item(trx2);
    		if(!trx2.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::FIXED;
        		arlen    == 1'b0;
			araddr > 32'h3c;
    		})		
        	`uvm_fatal("RAND", "read randomize failed")

    		finish_item(trx2); 
	        trx.print();	
	endtask
	
endclass



class axi_sequence_boundary_addr extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_boundary_addr)

	function new(string name="axi_sequence_boundary_addr");
		super.new(name);
	endfunction

	task body();
    		axi_trx trx, trx2,trx3,trx4;

    		// Write transaction
    		trx = axi_trx::type_id::create("trx");
   		start_item(trx);
    		if(!trx.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::FIXED;
			awaddr   == 32'd0;
        		awlen    == 0;
			
    		})
		`uvm_fatal("RAND", "write randomize failed")
		for(integer i = 0; i <= trx.awlen; i++)begin
        		trx.wstrb[i] = 4'b1111;
			trx.wdata[i]='0;
		end
        	   		
    		finish_item(trx);

    		// Read transaction — same address
    		trx2 = axi_trx::type_id::create("trx2");
    		start_item(trx2);
    		if(!trx2.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::FIXED;
        		araddr   == 32'd0;
        		arlen    == 0;
    		})
        	`uvm_fatal("RAND", "read randomize failed")
    		finish_item(trx2); 


		// Write transaction
    		trx3 = axi_trx::type_id::create("trx");
   		start_item(trx3);
    		if(!trx3.randomize() with {
        		txn_type == axi_trx::WRITE;
			awburst == axi_trx::FIXED;
			awaddr   == 32'h3c;
        		awlen    == 0;
    		})
		`uvm_fatal("RAND", "write randomize failed")
		for(integer i = 0; i <= trx.awlen; i++)begin
        		trx3.wstrb[i] = 4'b1111;
			trx3.wdata[i]=32'hffffffff;
		end
        	   		
    		finish_item(trx3);

    		// Read transaction — same address
    		trx4 = axi_trx::type_id::create("trx2");
    		start_item(trx4);
    		if(!trx4.randomize() with {
        		txn_type == axi_trx::READ;
			arburst == axi_trx::FIXED;
        		araddr   == 32'h3c;
        		arlen    == 0;
    		})
        	`uvm_fatal("RAND", "read randomize failed")
    		finish_item(trx4); 	
	endtask
	
endclass


class axi_sequence_zero_len extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_zero_len)

	function new(string name="axi_sequence_zero_len");
		super.new(name);
	endfunction

	task body();
		axi_trx trx;
		repeat(6)begin
			trx=axi_trx::type_id::create("trx");
			start_item(trx);
			assert(trx.randomize() with{ awburst == axi_trx::INCR;
					txn_type == axi_trx::WRITE_READ;
					arburst == axi_trx::INCR;
					awaddr==araddr;
					awlen==0;
					arlen==0;
					});
			for(integer i = 0; i <= trx.awlen; i++)
        			trx.wstrb[i] = 4'b1111;
			finish_item(trx);
			trx.print();
		end
	endtask
	
endclass

class axi_sequence_concur_write_read extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_concur_write_read)

	function new(string name="axi_sequence_concur_write_read");
		super.new(name);
	endfunction

	task body();
		axi_trx trx;
		repeat(6)begin
			trx=axi_trx::type_id::create("trx");
			start_item(trx);
			assert(trx.randomize() with{ awburst == axi_trx::INCR;
					txn_type == axi_trx::CONC_WRITE_READ;
					arburst == axi_trx::INCR;
					awaddr==araddr;
					awlen==arlen;
					});
			for(integer i = 0; i <= trx.awlen; i++)
        			trx.wstrb[i] = 4'b1111;
			finish_item(trx);
			trx.print();
		end
	endtask
	
endclass


class axi_sequence_strb extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_strb)

	function new(string name="axi_sequence_strb");
		super.new(name);
	endfunction

	task body();
		axi_trx trx;
		repeat(9)begin
			trx=axi_trx::type_id::create("trx");
			start_item(trx);
			assert(trx.randomize() with{ awburst == axi_trx::INCR;
					txn_type == axi_trx::CONC_WRITE_READ;
					arburst == axi_trx::INCR;
					awaddr==araddr;
					awlen==arlen;
					});
			
			finish_item(trx);
			trx.print();
		end
	endtask
	
endclass

class axi_sequence_fixed_len extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_fixed_len)

	function new(string name="axi_sequence_fixed_len");
		super.new(name);
	endfunction

	task body();
		axi_trx trx;
		repeat(6)begin
			trx=axi_trx::type_id::create("trx");
			start_item(trx);
			assert(trx.randomize() with{ awburst == axi_trx::FIXED;
					txn_type == axi_trx::WRITE_READ;
					arburst == axi_trx::FIXED;
					awaddr==araddr;
					awlen==arlen;
					});
			for(integer i = 0; i <= trx.awlen; i++)
        			trx.wstrb[i] = 4'b1111;
			finish_item(trx);
			trx.print();
		end
	endtask
	
endclass
// sequence to cover all the bins that didn't hit
class axi_sequence_full_cov extends uvm_sequence#(axi_trx);

	`uvm_object_utils(axi_sequence_full_cov)

	function new(string name="axi_sequence_full_cov");
		super.new(name);
	endfunction

	task body();
		axi_trx trx,trx2,trx3,trx4, trx5,trx6;
		
		trx=axi_trx::type_id::create("trx");
		start_item(trx);
		assert(trx.randomize() with{ awburst == axi_trx::FIXED;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::FIXED;
				awaddr==32'd0;
				awaddr==araddr;
				awlen==8'd1;
				awlen==arlen;
				})
		else `uvm_fatal("RAND", "read randomize failed")
		for(integer i = 0; i <= trx.awlen; i++)
        		trx.wstrb[i] = 4'b1111;
		finish_item(trx);

		trx2=axi_trx::type_id::create("trx2");
		start_item(trx2);
		assert(trx2.randomize() with{ awburst == axi_trx::FIXED;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::FIXED;
				awaddr==32'h3c;
				awaddr==araddr;
				awlen==8'd1;
				awlen==arlen;
				})
		else `uvm_fatal("RAND", "read randomize failed")
		for(integer i = 0; i <= trx2.awlen; i++)
        		trx2.wstrb[i] = 4'b1111;
		finish_item(trx2);

		trx3=axi_trx::type_id::create("trx3");
		start_item(trx3);
		assert(trx3.randomize() with{ awburst == axi_trx::FIXED;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::FIXED;
				awaddr==32'h3c;
				awaddr==araddr;
				awlen==8'd6;
				awlen==arlen;
				})
		else `uvm_fatal("RAND", "read randomize failed")
		for(integer i = 0; i <= trx3.awlen; i++)
        		trx3.wstrb[i] = 4'b1111;
		finish_item(trx3);	

		trx4=axi_trx::type_id::create("trx4");
		start_item(trx4);
		assert(trx4.randomize() with{ awburst == axi_trx::INCR;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::INCR;
				awaddr==32'h0;
				awaddr==araddr;
				awlen==8'd7;
				awlen==arlen;
				})
		else `uvm_fatal("RAND", "read randomize failed")
		for(integer i = 0; i <= trx4.awlen; i++)
        		trx4.wstrb[i] = 4'b1111;
		finish_item(trx4);

		trx5=axi_trx::type_id::create("trx5");
		start_item(trx5);
		assert(trx5.randomize() with{ awburst == axi_trx::FIXED;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::FIXED;
				awaddr==32'h04;
				awaddr==araddr;
				awlen==8'd6;
				awlen==arlen;
				})
		else `uvm_fatal("RAND", "read randomize failed")
		for(integer i = 0; i <= trx5.awlen; i++)
        		trx5.wstrb[i] = 4'b1111;
		finish_item(trx5);	

		trx6=axi_trx::type_id::create("trx6");
		start_item(trx6);
		assert(trx6.randomize() with{ awburst == axi_trx::FIXED;
				txn_type == axi_trx::WRITE_READ;
				arburst == axi_trx::FIXED;
				awaddr==32'h0;
				awaddr==araddr;
				awlen==8'd4;
				awlen==arlen;
				})
		else `uvm_fatal("RAND", "read randomize failed")		
		for(integer i = 0; i <= trx6.awlen; i++)
        		trx6.wstrb[i] = 4'b1111;
		finish_item(trx6);	
	endtask
	
endclass

`endif

