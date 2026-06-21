module fifo #(
    parameter DATA_WIDTH = 12,
    parameter DEPTH = 256,
    parameter ADDR_WIDTH = 8
) (
    input  logic                    i_clk,
    input  logic                    i_rst_n,
    input  logic                    i_wr_en,
    input  logic [DATA_WIDTH-1:0]   i_wr_data,
    output logic                    o_full,
    input  logic                    i_rd_en,
    output logic [DATA_WIDTH-1:0]   o_rd_data,
    output logic                    o_empty
);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    logic [ADDR_WIDTH:0] wr_ptr, rd_ptr;
    logic [ADDR_WIDTH-1:0] wr_addr, rd_addr;
    
    assign wr_addr = wr_ptr[ADDR_WIDTH-1:0];
    assign rd_addr = rd_ptr[ADDR_WIDTH-1:0];
    
    assign o_full  = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) && 
                     (wr_addr == rd_addr);
    assign o_empty = (wr_ptr == rd_ptr);
    
    // Memory
    always_ff @(posedge i_clk) begin
        if (i_wr_en && !o_full)
            mem[wr_addr] <= i_wr_data;
    end
    
    logic [DATA_WIDTH-1:0] rd_data_reg;
    logic rd_data_valid;
    
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            rd_data_reg <= 0;
            rd_data_valid <= 0;
        end else begin
            if (i_rd_en && !o_empty) begin
                rd_data_reg <= mem[rd_addr];
                rd_data_valid <= 1;
            end else if (!o_empty && !rd_data_valid) begin
                rd_data_reg <= mem[rd_addr];
                rd_data_valid <= 1;
            end
        end
    end
    
    assign o_rd_data = rd_data_reg;
    
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
        end else begin
            if (i_wr_en && !o_full)
                wr_ptr <= wr_ptr + 1;
            if (i_rd_en && !o_empty)
                rd_ptr <= rd_ptr + 1;
        end
    end

endmodule