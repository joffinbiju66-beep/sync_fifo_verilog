module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 8,
    parameter ADDR_WIDTH = 3
)(
    input wire clk,
    input wire reset,

    input wire wr_en,
    input wire rd_en,

    input wire [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout,

    output wire full,
    output wire empty,

    output reg overflow,
    output reg underflow,

    output wire [ADDR_WIDTH:0] data_count,

    output reg dout_valid
);

reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

reg [ADDR_WIDTH:0] count;
reg [ADDR_WIDTH-1:0] rd_ptr, wr_ptr;

wire write_do;
wire read_do;

assign data_count = count;

assign empty = (count == 0);
assign full  = (count == DEPTH);

assign read_do  = rd_en && !empty;
assign write_do = wr_en && (!full || read_do);  //to allow write and read simultaneously when count=8

always @(posedge clk) begin
    if(reset) begin
        count      <= 0;
        rd_ptr     <= 0;
        wr_ptr     <= 0;
        dout       <= 0;
        overflow   <= 0;
        underflow  <= 0;
        dout_valid <= 0;
    end
    else begin

        if(write_do) begin
            mem[wr_ptr] <= din;

            if(wr_ptr == DEPTH-1)
                wr_ptr <= 0;
            else
                wr_ptr <= wr_ptr + 1;
        end

        if(read_do) begin
            dout <= mem[rd_ptr];

            if(rd_ptr == DEPTH-1)
                rd_ptr <= 0;
            else
                rd_ptr <= rd_ptr + 1;
        end

        case({write_do, read_do})
            2'b10: count <= count + 1;  // write only
            2'b01: count <= count - 1;  // read only
            default: count <= count;    // both or neither
        endcase

        overflow  <= wr_en && !write_do;
        underflow <= rd_en && !read_do;

        dout_valid <= read_do;
    end
end

endmodule
