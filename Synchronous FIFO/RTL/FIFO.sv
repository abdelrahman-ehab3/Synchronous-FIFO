////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_if.DUT v_if);

localparam max_fifo_addr = $clog2(v_if.FIFO_DEPTH);

reg [v_if.FIFO_WIDTH-1:0] mem [v_if.FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge v_if.clk or negedge v_if.rst_n) begin
	if (!v_if.rst_n) begin
		wr_ptr <= 0;
	end
	else if (v_if.wr_en && count < v_if.FIFO_DEPTH) begin
		mem[wr_ptr] <= v_if.data_in;
		v_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		v_if.wr_ack <= 0; 
		if (v_if.full & v_if.wr_en)
			v_if.overflow <= 1;
		else
			v_if.overflow <= 0;
	end
end

always @(posedge v_if.clk or negedge v_if.rst_n) begin
	if (!v_if.rst_n) begin
		rd_ptr <= 0;
	end
	else if (v_if.rd_en && count != 0) begin
		v_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
end

always @(posedge v_if.clk or negedge v_if.rst_n) begin
	if (!v_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({v_if.wr_en, v_if.rd_en} == 2'b10) && !v_if.full) 
			count <= count + 1;
		else if ( ({v_if.wr_en, v_if.rd_en} == 2'b01) && !v_if.empty)
			count <= count - 1;
		else if({v_if.wr_en , v_if.rd_en} == 2'b11)begin //bug 3
			if(v_if.empty) count <= count +1;
			else if(v_if.full) count <= count -1;
		end
	end
end

always @(posedge v_if.clk or negedge v_if.rst_n) begin //bug 2 sol
    if (!v_if.rst_n)
        v_if.underflow <= 0;
    else if (v_if.rd_en && v_if.empty)
        v_if.underflow <= 1;
    else
        v_if.underflow <= 0;
end

assign v_if.full = (count == v_if.FIFO_DEPTH)? 1 : 0;
assign v_if.empty = (count == 0)? 1 : 0;
// assign v_if.underflow = (v_if.empty && v_if.rd_en)? 1 : 0;   bug 2
assign v_if.almostfull = (count == v_if.FIFO_DEPTH-1)? 1 : 0; //bug 1
assign v_if.almostempty = (count == 1)? 1 : 0;

`ifdef SIM
	//a.Reset Behaviour
	property Reset_Behaviour;
		@(posedge v_if.clk)
		!v_if.rst_n |-> (wr_ptr == 0 && rd_ptr == 0 && count == 0);
	endproperty
	Reset_Behaviour_p : assert property (Reset_Behaviour);

	//b.Write Acknowledge
	property Write_Acknowledge;
		@(posedge v_if.clk) disable iff(!v_if.rst_n)
		(v_if.wr_en && !v_if.full) |=> v_if.wr_ack;
	endproperty
	Write_Acknowledge_p : assert property (Write_Acknowledge);

	//c.Overflow Detection
	property Overflow_Detection;
		@(posedge v_if.clk) disable iff(!v_if.rst_n)
		(v_if.wr_en && v_if.full) |=> v_if.overflow;
	endproperty
	Overflow_Detection_p : assert property (Overflow_Detection);

	//d.Underflow Detection
	property Underflow_Detection;
		@(posedge v_if.clk) disable iff(!v_if.rst_n)
		(v_if.rd_en && v_if.empty) |=> v_if.underflow;
	endproperty
	Underflow_Detection_p : assert property (Underflow_Detection);

	//e.Empty Flag Assertion
	property Empty_Flag_Assertion;
		@(posedge v_if.clk)
		(count == 0) |-> v_if.empty;
	endproperty
	Empty_Flag_Assertion_p : assert property (Empty_Flag_Assertion);

	//f.Full Flag Assertion
	property Full_Flag_Assertion;
		@(posedge v_if.clk)
		(count == v_if.FIFO_DEPTH) |-> v_if.full;
	endproperty
	Full_Flag_Assertion_p : assert property (Full_Flag_Assertion);

	//g.Almost Full Condition
	property Almost_Full_Condition;
		@(posedge v_if.clk)
		(count == v_if.FIFO_DEPTH-1) |-> v_if.almostfull;
	endproperty
	Almost_Full_Condition_p : assert property (Almost_Full_Condition);

	//h.Almost Empty Condition
	property Almost_Empty_Condition;
		@(posedge v_if.clk)
		(count == 1) |-> v_if.almostempty;
	endproperty
	Almost_Empty_Condition_p : assert property (Almost_Empty_Condition);

	//i.Pointer Wraparound
	property Pointer_Wraparound_wr;
		@(posedge v_if.clk) disable iff(!v_if.rst_n)
		(wr_ptr == v_if.FIFO_DEPTH-1 && v_if.wr_en && !v_if.full) |=> (wr_ptr == 0);
	endproperty
	Pointer_Wraparound_wr_p : assert property (Pointer_Wraparound_wr);

	property Pointer_Wraparound_rd;
		@(posedge v_if.clk) disable iff(!v_if.rst_n)
		(rd_ptr == v_if.FIFO_DEPTH-1 && v_if.rd_en && !v_if.empty) |=> (rd_ptr == 0);
	endproperty
	Pointer_Wraparound_rd_p : assert property (Pointer_Wraparound_rd);

	//j.Pointer threshold
	property Pointer_threshold;
		@(posedge v_if.clk)
		(rd_ptr < v_if.FIFO_DEPTH && wr_ptr < v_if.FIFO_DEPTH && count <= v_if.FIFO_DEPTH);
	endproperty
	Pointer_threshold_p : assert property (Pointer_threshold);
`endif
endmodule