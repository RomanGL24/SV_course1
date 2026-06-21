module ram #(
    parameter DATA_WIDTH = 48,
    parameter ADDR_WIDTH = 8,
    parameter DEPTH = 256
) (
    input  logic                       i_clk,
    input  logic                       i_rst_n,
    // Write port 0
    input  logic                       i_wr_en_0,
    input  logic [ADDR_WIDTH-1:0]      i_wr_addr_0,
    input  logic [DATA_WIDTH-1:0]      i_wr_data_0,
    // Write port 1
    input  logic                       i_wr_en_1,
    input  logic [ADDR_WIDTH-1:0]      i_wr_addr_1,
    input  logic [DATA_WIDTH-1:0]      i_wr_data_1,
    // Read port
    input  logic                       i_rd_en,
    input  logic [ADDR_WIDTH-1:0]      i_rd_addr,
    output logic [DATA_WIDTH-1:0]      o_rd_data
);

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    
    initial begin
        $readmemh("memfile.dat", mem);
    end
    
    logic [DATA_WIDTH-1:0] rd_data_reg;
    
    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            rd_data_reg <= 0;
        end else begin
            if (i_wr_en_0)
                mem[i_wr_addr_0] <= i_wr_data_0;
            if (i_wr_en_1)
                mem[i_wr_addr_1] <= i_wr_data_1;
            if (i_rd_en)
                rd_data_reg <= mem[i_rd_addr];
        end
    end
    
    assign o_rd_data = rd_data_reg;

endmodule