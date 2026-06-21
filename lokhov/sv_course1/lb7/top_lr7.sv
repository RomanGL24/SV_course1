module top_lr7 #(

    parameter  RAM_DATA_WIDTH    = 48,
    parameter  FIFO_DATA_WIDTH   = RAM_DATA_WIDTH, // 12,

    parameter RAM_DEPTH         = 256,
    parameter RAM_ADDR_WIDTH    = 8,
    parameter FIFO_DEPTH        = RAM_DEPTH, // 256,
    parameter FIFO_ADDR_WIDTH   = RAM_ADDR_WIDTH, // 8
    parameter GPIO_WIDTH        = FIFO_DATA_WIDTH
) (
    input  logic                   i_clk_50,
    input  logic [1:0]             i_key,
    output logic [7:0]             o_led,
    output logic [GPIO_WIDTH-1:0]  o_gpio
);


//////////////////////////////////////////////////////////////////////////////////
// signals
//////////////////////////////////////////////////////////////////////////////////

logic clk;
logic rst;


logic [RAM_DATA_WIDTH-1:0] ram_rd_data;
logic [RAM_ADDR_WIDTH-1:0] ram_rd_addr;
logic        ram_rd_en;

logic fifo_wr_en, fifo_full, fifo_empty, fifo_rd_en;
logic [FIFO_DATA_WIDTH-1:0] fifo_rd_data;
logic [FIFO_DATA_WIDTH-1:0] data_to_fifo;

logic [7:0] rd_addr_cnt;
logic start_work, start_work_rg;
logic start_work_rize, start_work_fall;

logic key0_sync;
logic key1_sync;

logic read_fifo;
logic fifo_read_active;

//////////////////////////////////////////////////////////////////////////////////
// PLL 
//////////////////////////////////////////////////////////////////////////////////

 qqq u_altpla (
        .inclk0 (i_clk_50),
        .c0     (clk)
    );

//////////////////////////////////////////////////////////////////////////////////

assign o_led = {4'h0, rst, start_work, fifo_empty, fifo_full};

//////////////////////////////////////////////////////////////////////////////////


always_ff @(posedge clk) begin
    key0_sync <= ~i_key[0];
    rst <= key0_sync;
end

always_ff @(posedge clk) begin
    key1_sync <= ~i_key[1];
    start_work <= key1_sync;
end

always_ff @(posedge clk) begin
    start_work_rg <= start_work;

    start_work_rize <= start_work & ~start_work_rg;
    start_work_fall <= ~start_work & start_work_rg;
end

always_ff @(posedge clk) begin
    if (rst | (ram_rd_en && (rd_addr_cnt == RAM_DEPTH - 1))) begin
        ram_rd_en <= 0;
    end else if (start_work_rize) begin
        ram_rd_en <= 1;
    end
end

always_ff @(posedge clk) begin
    if (rst | (ram_rd_en && (rd_addr_cnt == RAM_DEPTH - 1))) begin
        rd_addr_cnt <= 0;
    end else if (ram_rd_en) begin
        rd_addr_cnt <= rd_addr_cnt + 1;
    end
end

assign read_fifo = start_work_fall;

always_ff @(posedge clk) begin
    if (rst | (fifo_empty && fifo_read_active)) begin
        fifo_read_active <= 0;
    end else if (read_fifo) begin
        fifo_read_active <= 1;
    end
end

assign fifo_rd_en = fifo_read_active;

assign ram_rd_addr = rd_addr_cnt;

assign data_to_fifo = ram_rd_data;

assign fifo_wr_en = ram_rd_en;

ram #(
    .DATA_WIDTH    (RAM_DATA_WIDTH),
    .DEPTH         (RAM_DEPTH),
    .ADDR_WIDTH    (RAM_ADDR_WIDTH)
) u_ram (
    .i_clk       (clk),
    .i_wr_en_0   (1'b0),
    .i_wr_addr_0 (8'b0),
    .i_wr_data_0 (48'b0),
    .i_wr_en_1   (1'b0),
    .i_wr_addr_1 (8'b0),
    .i_wr_data_1 (48'b0),
    .i_rd_addr   (ram_rd_addr),
    .o_rd_data   (ram_rd_data)
);

fifo #(
    .DATA_WIDTH  (FIFO_DATA_WIDTH),
    .DEPTH       (FIFO_DEPTH),
    .ADDR_WIDTH  (FIFO_ADDR_WIDTH)
) u_fifo (
    .i_clk     (clk),
    .rst       (rst),
    .i_wr_en   (fifo_wr_en),
    .i_wr_data (data_to_fifo),
    .o_full    (fifo_full),
    .i_rd_en   (fifo_rd_en),
    .o_rd_data (fifo_rd_data),
    .o_empty   (fifo_empty)
);

assign o_gpio = fifo_rd_data;

endmodule