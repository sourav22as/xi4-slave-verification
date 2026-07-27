module axi_slave#(
	parameter DATA_WIDTH= 32,
	parameter ADDR_WIDTH=32,
	parameter ID_WIDTH   = 4,
    	parameter NUM_REG   = 16
)(
	//global signal
	input logic ACLK,
	input logic ARESETn,

	// write address channel
	input logic [ID_WIDTH-1:0]awid,
	input logic [ADDR_WIDTH-1:0]awaddr,
	input logic [2:0]awsize,
	input logic [7:0]awlen,
	input logic [1:0]awburst,
	input logic awvalid,
	output logic awready,	

	//write data channel
	input logic [DATA_WIDTH-1:0]wdata,
	input logic [DATA_WIDTH/8-1:0]wstrb,
	input logic wlast,
	input logic wvalid,
	output logic wready,

	//write respose channel
	input logic bready,
	output logic bvalid,
	output logic [ID_WIDTH-1:0]bid,
	output logic [1:0]bresp,

	//read address channel
	input logic [ADDR_WIDTH-1:0] araddr,
	input logic [ID_WIDTH-1:0] arid,
	input logic [7:0]arlen,
	input logic [2:0]arsize,
	input logic [1:0]arburst,
	input logic arvalid,
	output logic arready,

	//read data channel
	output logic [DATA_WIDTH-1:0]rdata,
	output logic [ID_WIDTH-1:0]rid,
	output logic [1:0]rresp,
	output logic rvalid,
	output logic rlast,
	input logic rready

);

// register file 

logic [DATA_WIDTH-1:0] reg_file[0:NUM_REG-1];

// write path internal rigister
logic [ADDR_WIDTH-1:0] aw_addr;
logic [ID_WIDTH-1:0] aw_id;
logic [7:0] aw_len;
logic [2:0] aw_size;
logic [1:0] aw_burst;
logic [7:0] w_beat_count;
logic [ADDR_WIDTH-1:0] w_addr_cur;
logic aw_error_r;


//read path internal register
logic [ADDR_WIDTH-1:0] ar_addr;
logic [ID_WIDTH-1:0] ar_id;
logic [7:0] ar_len;
logic [2:0] ar_size;
logic [1:0] ar_burst;
logic [7:0] r_beat_count;
logic [ADDR_WIDTH-1:0] r_addr_cur;
logic ar_error_r;

//wrtie address FSM
typedef enum logic [1:0]{
	AW_IDLE=2'b00,
	AW_ACTIVE=2'b01
	}aw_state_t;

typedef enum logic [1:0]{
	W_IDLE=2'b00,
	W_ACTIVE=2'b01,
	W_DONE=2'b10
	}w_state_t;

typedef enum logic[1:0]{
	B_IDLE=2'b00,
	B_VALID=2'b01
	}b_state_t;

typedef enum logic [1:0]{
	AR_IDLE=2'b00,
	AR_ACTIVE=2'b01
	}ar_state_t;

typedef enum logic [1:0]{
	R_IDLE=2'b00,
	R_ACTIVE=2'b01
	}r_state_t;

    aw_state_t  aw_state;
    w_state_t   w_state;
    b_state_t   b_state;
    ar_state_t  ar_state;
    r_state_t   r_state;



function automatic logic addr_valid (input logic [ADDR_WIDTH-1:0]addr);
	return (addr[ADDR_WIDTH-1:2]<NUM_REG) && (addr[1:0]==2'b00);
endfunction



always_ff @(posedge ACLK or negedge ARESETn)begin
	if(!ARESETn)begin
		aw_state<=AW_IDLE;
		aw_addr<=0;
		aw_id<=0;
		aw_len<=0;
		aw_size<=0;
		aw_burst<=0;
		aw_error_r<=0;
		awready<=0;
	end
	else begin
		case(aw_state)
			AW_IDLE:begin
				awready<=1'b1;
				if(awvalid && awready)begin
					aw_addr<=awaddr;
					aw_id<=awid;
					aw_size<=awsize;
					aw_len<=awlen;
					aw_burst<=awburst;
					aw_error_r<=!addr_valid(awaddr);
					awready<=1'b0;
					aw_state<=AW_ACTIVE;
				end
			end
			AW_ACTIVE:begin
				if(w_state==W_DONE)begin
					aw_state<=AW_IDLE;
					awready<=0;
				end
			end
		endcase
	
	end
end

always_ff @(posedge ACLK or negedge ARESETn )begin
	if(!ARESETn)begin
		w_state<=W_IDLE;
		w_beat_count<=0;
		w_addr_cur<=0;
		wready<=1'b0;

	end
	else begin
		case(w_state)
			W_IDLE:begin
				wready<=1'b0;
				if(aw_state==AW_ACTIVE)begin
					w_addr_cur<=aw_addr;
					w_beat_count<=0;
					wready<=1'b1;
					w_state<=W_ACTIVE;
				end
			end
			W_ACTIVE: begin
				if(wvalid && wready)begin
					if(!aw_error_r && addr_valid(w_addr_cur))begin
						for(int i=0; i<DATA_WIDTH/8;i++)begin
							reg_file[w_addr_cur[ADDR_WIDTH-1:2]][i*8+:8]<=(wstrb[i])?wdata[i*8+:8]:0;
						end
					end
					if(aw_burst==2'b01)begin
						w_addr_cur<=w_addr_cur+(1<<aw_size);
					end

					w_beat_count<=w_beat_count+1;
					if(wlast)begin
						wready<=1'b0;
						w_state<=W_DONE;
					end
				end
			end
			W_DONE:begin
				if(b_state== B_VALID && bready)begin
					w_state<=W_IDLE;
				end
			end
		endcase	
	end

end


always_ff @(posedge ACLK or negedge ARESETn)begin
	if(!ARESETn)begin
		b_state<=B_IDLE;
		bvalid<=0;
		bid<=0;
		bresp<=0;

	end
	else begin
		case(b_state)
			B_IDLE:begin
			//	$display("slave reg=%p",reg_file);
				bvalid<=1'b0;
				if(w_state==W_DONE)begin
					bid<=aw_id;
					bresp<=aw_error_r?2'b10:2'b00;
					bvalid<=1'b1;
					b_state<=B_VALID;	
				end
			end
			B_VALID:begin
				if(bready)begin
					bvalid<=1'b0;
					b_state<=B_IDLE;
				end
			end
		endcase
	end
end

always_ff @(posedge ACLK or negedge ARESETn)begin
	if(!ARESETn)begin
		ar_id<=0;
		ar_addr<=0;
		ar_len<=0;
		ar_size<=0;
		ar_burst<=0;
		ar_error_r<=0;
		arready<=0;
		ar_state<=AR_IDLE;
	end
	else begin
		case(ar_state)
		
			AR_IDLE:begin
				arready<=1'b1;
				if(arvalid && arready)begin
					ar_id<=arid;
					ar_addr<=araddr;
					ar_len<=arlen;
					ar_size<=arsize;
					ar_burst<=arburst;
					ar_error_r<=!addr_valid(araddr);
					arready<=1'b0;
					ar_state<=AR_ACTIVE;
				end
			end
			AR_ACTIVE:begin
				if(r_state==R_IDLE)begin
					ar_state<=AR_IDLE;
					

				end
			end
		endcase
	end
end

always_ff @(posedge ACLK or negedge ARESETn)begin
	if(!ARESETn)begin
		r_beat_count<=0;
		r_addr_cur<=0;
		rdata<=0;
		rid<=0;
		rvalid<=0;
		rresp<=0;
		rlast<=0;
		r_state<=R_IDLE;
		
		for(int i=0;i<NUM_REG;i++)begin
			reg_file[i]<='0;
		end	
	end
	else begin
		case(r_state)
		R_IDLE:begin
			rvalid<=0;
			rlast<=0;
			if(ar_state==AR_ACTIVE)begin
				r_addr_cur<=ar_addr;
				r_beat_count<=0;
				r_state<=R_ACTIVE;
			end
			
		end

		R_ACTIVE: begin
			rvalid <= 1'b1;
   			rid    <= ar_id;
    			rlast  <= (r_beat_count == ar_len-1)?1:(arlen==0)?1:0;


    			if(ar_error_r || !addr_valid(r_addr_cur)) begin
       				rdata <= '0;
        			rresp <= 2'b10;
    			end else begin
        			rdata <= reg_file[r_addr_cur[ADDR_WIDTH-1:2]];
       				rresp <= 2'b00;

    			end

   			if(rvalid && rready) begin
				if(ar_burst == 2'b00)begin
					r_beat_count <= r_beat_count + 1;
					
					rdata <= reg_file[(r_addr_cur)>> 2];
					
					if(ar_len==0)begin
						rlast<=1'b0;
						r_state <= R_IDLE;
						rvalid  <= 1'b0;
					end
					else if(r_beat_count == ar_len) begin
						rvalid  <= 1'b0;
           					r_state <= R_IDLE;
        				end	

				end

				else if(ar_burst == 2'b01)begin
					r_beat_count <= r_beat_count + 1;
					r_addr_cur <= r_addr_cur + (1 << ar_size);
            				rdata <= reg_file[(r_addr_cur + (1 << ar_size)) >> 2];
					$display("count=%0d length=%0d rlast=%d",r_beat_count,ar_len,rlast);
					
					if(ar_len==0)begin
						rlast<=1'b0;
						r_state <= R_IDLE;
						rvalid  <= 1'b0;
					end
					else if(r_beat_count == ar_len) begin
						rvalid  <= 1'b0;
           					r_state <= R_IDLE;
        				end
		       			
				end
        			
    			end
			
		end
		endcase
	end

end
endmodule


