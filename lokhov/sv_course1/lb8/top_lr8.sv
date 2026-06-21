module top_lr8 (
    input  logic        i_clk_50,
    input  logic        i_rst_n,
    input  logic [1:0]  i_key,
    input  logic [3:0]  i_switch,
    output logic [7:0]  o_led,
    output logic [11:0] o_gpio
);

    // Используем 50 MHz напрямую (без PLL)
    logic clk;
    assign clk = i_clk_50;
    
    logic [47:0] ram_rd_data;
    logic [7:0]  ram_rd_addr;
    logic        ram_rd_en;
    
    logic signed [11:0] d, b, e, c, Q;
    logic valid_in, valid_out;
    
    logic fifo_wr_en, fifo_full, fifo_empty, fifo_rd_en;
    logic [11:0] fifo_rd_data;
    
    logic [7:0] rd_addr_cnt;
    logic start_work;
    
    // KEY[1] - старт чтения RAM
    logic key1_meta, key1_sync, key1_prev;
    always_ff @(posedge clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            key1_meta <= 0;
            key1_sync <= 0;
            key1_prev <= 0;
        end else begin
            key1_meta <= i_key[1];
            key1_sync <= key1_meta;
            key1_prev <= key1_sync;
        end
    end
    assign start_work = key1_sync & ~key1_prev;
    
    // Счётчик адресов RAM
    always_ff @(posedge clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            rd_addr_cnt <= 0;
            ram_rd_en <= 0;
        end else if (start_work) begin
            rd_addr_cnt <= 0;
            ram_rd_en <= 1;
        end else if (ram_rd_en && (rd_addr_cnt < 255)) begin
            rd_addr_cnt <= rd_addr_cnt + 1;
        end else if (ram_rd_en && (rd_addr_cnt == 255)) begin
            ram_rd_en <= 0;
        end
    end
    assign ram_rd_addr = rd_addr_cnt;
    
    // Разделение данных из RAM
    assign d = ram_rd_data[11:0];
    assign b = ram_rd_data[23:12];
    assign e = ram_rd_data[35:24];
    assign c = ram_rd_data[47:36];
    
    // Конвейер с формулой
    arithmetic u_arithmetic (
        .i_clk   (clk),
        .i_rst_n (i_rst_n),
        .i_valid (ram_rd_en),
        .i_d     (d),
        .i_b     (b),
        .i_e     (e),
        .i_c     (c),
        .o_Q     (Q),
        .o_valid (valid_out)
    );
    
    // Запись в FIFO
    assign fifo_wr_en = valid_out && !fifo_full;
    
    // FIFO
    fifo u_fifo (
        .i_clk     (clk),
        .i_rst_n   (i_rst_n),
        .i_wr_en   (fifo_wr_en),
        .i_wr_data (Q),
        .o_full    (fifo_full),
        .i_rd_en   (fifo_rd_en),
        .o_rd_data (fifo_rd_data),
        .o_empty   (fifo_empty)
    );
    
    // RAM
    ram u_ram (
        .i_clk       (clk),
        .i_rst_n     (i_rst_n),
        .i_wr_en_0   (1'b0),
        .i_wr_addr_0 (8'b0),
        .i_wr_data_0 (48'b0),
        .i_wr_en_1   (1'b0),
        .i_wr_addr_1 (8'b0),
        .i_wr_data_1 (48'b0),
        .i_rd_en     (ram_rd_en),
        .i_rd_addr   (ram_rd_addr),
        .o_rd_data   (ram_rd_data)
    );
    
    // KEY[0] - чтение FIFO
    logic key0_meta, key0_sync, key0_prev;
    logic read_fifo;
    always_ff @(posedge clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            key0_meta <= 0;
            key0_sync <= 0;
            key0_prev <= 0;
        end else begin
            key0_meta <= i_key[0];
            key0_sync <= key0_meta;
            key0_prev <= key0_sync;
        end
    end
    assign read_fifo = key0_sync & ~key0_prev;
    
    logic fifo_read_active;
    always_ff @(posedge clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            fifo_read_active <= 0;
        end else if (read_fifo) begin
            fifo_read_active <= 1;
        end else if (fifo_empty && fifo_read_active) begin
            fifo_read_active <= 0;
        end
    end
    assign fifo_rd_en = fifo_read_active && !fifo_empty;
    
    // Выходы
    assign o_led = {fifo_wr_en, ram_rd_en, fifo_empty, fifo_full, rd_addr_cnt[3:0]};
    assign o_gpio = fifo_rd_data;

endmodule