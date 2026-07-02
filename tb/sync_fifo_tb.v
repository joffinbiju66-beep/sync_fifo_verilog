module fifo_tb;

localparam DATA_WIDTH = 8;
localparam DEPTH = 8;
localparam ADDR_WIDTH = 3;

reg clk;
reg reset;
reg wr_en;
reg rd_en;
reg [DATA_WIDTH-1:0] din;

wire [DATA_WIDTH-1:0] dout;
wire full;
wire empty;
wire overflow;
wire underflow;
wire [ADDR_WIDTH:0] data_count;
wire dout_valid;

integer i;
integer errors;

sync_fifo #(.DATA_WIDTH(DATA_WIDTH), 
.DEPTH(DEPTH), 
.ADDR_WIDTH(ADDR_WIDTH)) 
A1 (.clk(clk), .reset(reset), 
.wr_en(wr_en),
.rd_en(rd_en),
.din(din),
.dout(dout),
.full(full),
.empty(empty),
.overflow(overflow),
.underflow(underflow),
.data_count(data_count),
.dout_valid(dout_valid)
);

//clock generation
initial begin
	clk=0;
	forever #5 clk=~clk;
end

initial begin
	$dumpfile("fifo.vcd");
	$dumpvars(0,fifo_tb);
end

//test sequence
initial begin
	errors=0;
	
	reset=1;
	wr_en=0;
	rd_en=0;
	din=0;
	@(negedge clk);
	@(negedge clk);
	
	reset=0;
	
	@(posedge clk);
	#1;
	if(empty==1 && full==0 && overflow==0 && underflow==0 && data_count==0 && dout_valid==0) begin
		$display("PASS: RESET CHECK");
	end
	else begin
		$display("FAIL: RESET CHECK");
		errors=errors+1;
	end
	
	// Write 8'h11
	@(negedge clk);
	wr_en = 1;
	rd_en = 0;
	din = 8'h11;

	// Write 8'h22
	@(negedge clk);
	din = 8'h22;

	// Write 8'h33
	@(negedge clk);
	din = 8'h33;

	// Stop writing
	@(negedge clk);
	wr_en = 0;
	din = 0;

	// Check after writes
	@(posedge clk);
	#1;

	if(data_count == 3 && empty == 0 && full == 0 && underflow==0 && overflow == 0 && dout_valid==0) begin
		$display("PASS: WRITE 3 VALUES CHECK");
	end
	else begin
		$display("FAIL: WRITE 3 VALUES CHECK");
		errors=errors+1;
	end
    
	// Start reading
	@(negedge clk);
	wr_en = 0;
	rd_en = 1;

	// Read first value: expect 8'h11
	@(posedge clk);
	#1;
	if(dout_valid == 1 && dout == 8'h11 && data_count == 2) begin
		$display("PASS: READ 11 CHECK");
	end
	else begin
		$display("FAIL: READ 11 CHECK");
		errors=errors+1;
	end

	// Read second value: expect 8'h22
	@(posedge clk);
	#1;
	if(dout_valid == 1 && dout == 8'h22 && data_count == 1) begin
		$display("PASS: READ 22 CHECK");
	end
	else begin
		$display("FAIL: READ 22 CHECK");
		errors=errors+1;
	end

	// Read third value: expect 8'h33
	@(posedge clk);
	#1;
	if(dout_valid == 1 && dout == 8'h33 && data_count == 0 && empty == 1) begin
		$display("PASS: READ 33 CHECK");
	end
	else begin
		$display("FAIL: READ 33 CHECK");
		errors=errors+1;
	end

	// Extra read when FIFO is empty: expect underflow
	@(posedge clk);
	#1;

	if(underflow == 1 && dout_valid == 0 && data_count == 0 && empty == 1) begin
		$display("PASS: UNDERFLOW CHECK");
	end
	else begin
		$display("FAIL: UNDERFLOW CHECK");
		errors=errors+1;
	end

	// Stop reading
	@(negedge clk);
	rd_en = 0;

	@(negedge clk);
	
	// Fill FIFO completely
	@(negedge clk);
	wr_en = 1;
	rd_en = 0;

	for(i = 0; i < DEPTH; i = i + 1) begin
		din = i;
		@(negedge clk);
	end

	// Stop writing
	wr_en = 0;
	din = 0;

	// Check full
	@(posedge clk);
	#1;

	if(full == 1 && empty == 0 && data_count == DEPTH) begin
		$display("PASS: FULL CHECK");
	end
	else begin
		$display("FAIL: FULL CHECK");
		errors=errors+1;
	end

	// Try extra write when full: expect overflow
	@(negedge clk);
	wr_en = 1;
	din = 8'hAA;

	@(posedge clk);
	#1;

	if(overflow == 1 && full == 1 && data_count == DEPTH) begin
		$display("PASS: OVERFLOW CHECK");
	end
	else begin
		$display("FAIL: OVERFLOW CHECK");
		errors=errors+1;
	end

	// Full + simultaneous read/write
	// FIFO is currently full with values 0 to 7.
	// Oldest value expected is 0.
	@(negedge clk);
	wr_en = 1;
	rd_en = 1;
	din = 8'hBB;

	@(posedge clk);
	#1;

	if(dout_valid == 1 && dout == 8'h00 &&
	full == 1 && data_count == DEPTH && overflow == 0) begin
		$display("PASS: FULL SIMULTANEOUS READ/WRITE CHECK");
	end
	else begin
		$display("FAIL: FULL SIMULTANEOUS READ/WRITE CHECK");
		errors=errors+1;
	end

	// Now FIFO should contain: 1,2,3,4,5,6,7,BB
	@(negedge clk);
	wr_en = 0;
	rd_en = 1;

	for(i = 1; i < DEPTH; i = i + 1) begin  //read only  7 elements
		@(posedge clk);
	        #1;

		if(dout_valid == 1 && dout == i) begin
			$display("PASS: READ AFTER SIM RW CHECK: %0d", i);
		end
		else begin
			$display("FAIL: READ AFTER SIM RW CHECK: expected %0d, got %0h", i, dout);
			errors=errors+1;
		end
	end

	// Last value should be BB
	@(posedge clk);
	#1;

	if(dout_valid == 1 && dout == 8'hBB && data_count == 0 && empty == 1) begin
		$display("PASS: NEW WRITE DATA BB CHECK");
	end
	else begin
		$display("FAIL: NEW WRITE DATA BB CHECK");
		errors=errors+1;
	end
	
	//stopping all activity
	@(negedge clk);
	reset = 1;
	wr_en  = 0;
	rd_en  = 0;
	din    = 0;
	
	//checking for the total errors
	@(negedge clk);
	if(errors == 0) begin
		$display("ALL FIFO TESTS PASSED");
	end
	else begin
		$display("FIFO TEST FAILED: %0d errors", errors);
	end
	
	@(negedge clk);
	$finish;
end
endmodule
	







