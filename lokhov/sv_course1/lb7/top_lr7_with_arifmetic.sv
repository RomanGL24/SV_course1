module top_lr7 #(
    parameter  RAM_DATA_WIDTH    = 48,
    parameter  FIFO_DATA_WIDTH   = 12,      // Результат Q - 12 бит
    parameter  RAM_DEPTH         = 256,
    parameter  RAM_ADDR_WIDTH    = 8,
    parameter  FIFO_DEPTH        = RAM_DEPTH,
    parameter  FIFO_ADDR_WIDTH   = RAM_ADDR_WIDTH,
    parameter  GPIO_WIDTH        = FIFO_DATA_WIDTH
) (
    input  logic                    i_clk_50,
    input  logic [1:0]              i_key,
    output logic [7:0]              o_led,
    output logic [GPIO_WIDTH-1:0]   o_gpio
);

    //////////////////////////////////////////////////////////////////////////////////
    // Сигналы
    //////////////////////////////////////////////////////////////////////////////////
    logic clk;
    logic rst;
    logic [RAM_DATA_WIDTH-1:0]  ram_rd_data;
    logic [RAM_ADDR_WIDTH-1:0]  ram_rd_addr;
    logic                       ram_rd_en;
    
    logic                       fifo_wr_en, fifo_full, fifo_empty, fifo_rd_en;
    logic [FIFO_DATA_WIDTH-1:0] fifo_rd_data;
    logic [FIFO_DATA_WIDTH-1:0] data_to_fifo;
    logic [7:0]                 rd_addr_cnt;
    
    logic start_work, start_work_rg;
    logic start_work_rize, start_work_fall;
    logic key0_sync, key1_sync;
    logic read_fifo;
    logic fifo_read_active;
    
    // Сигналы для арифметического модуля
    logic signed [11:0] d, b, e, c;
    logic signed [11:0] Q;
    logic valid_in, valid_out;
    logic arithmetic_busy;
    logic [1:0] state;

    //////////////////////////////////////////////////////////////////////////////////
    // PLL
    //////////////////////////////////////////////////////////////////////////////////
    qqq u_altpla (
        .inclk0 (i_clk_50),
        .c0     (clk)
    );

    //////////////////////////////////////////////////////////////////////////////////
    // Светодиоды
    //////////////////////////////////////////////////////////////////////////////////
    assign o_led = {4'h0, rst, start_work, fifo_empty, fifo_full};

    //////////////////////////////////////////////////////////////////////////////////
    // Обработка кнопок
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
        start_work_rg   <= start_work;
        start_work_rize <= start_work & ~start_work_rg;
        start_work_fall <= ~start_work & start_work_rg;
    end

    //////////////////////////////////////////////////////////////////////////////////
    // FSM: Управление чтением из RAM и арифметикой
    //////////////////////////////////////////////////////////////////////////////////
    always_ff @(posedge clk) begin
        if (rst) begin
            ram_rd_en      <= 0;
            state          <= 0;
            arithmetic_busy<= 0;
            valid_in       <= 0;
            fifo_wr_en     <= 0;
            data_to_fifo   <= 0;
            rd_addr_cnt    <= 0;
        end else begin
            case (state)
                0: begin // Ожидание старта
                    if (start_work_rize) begin
                        state          <= 1;
                        ram_rd_en      <= 1;
                        rd_addr_cnt    <= 0;
                        arithmetic_busy <= 1;
                        valid_in       <= 0;
                    end
                end
                
                1: begin // Чтение из RAM и подача в арифметику
                    if (ram_rd_en) begin
                        // Распаковка 48-битных данных на 4 операнда по 12 бит
                        // Формат: [47:36] - e, [35:24] - d, [23:12] - c, [11:0] - b
                        d <= ram_rd_data[11:0];      // b - младшие 12 бит
                        b <= ram_rd_data[23:12];     // c - следующие 12 бит
                        e <= ram_rd_data[35:24];     // d - следующие 12 бит
                        c <= ram_rd_data[47:36];     // e - старшие 12 бит
                        valid_in <= 1;
                        
                        if (rd_addr_cnt == RAM_DEPTH - 1) begin
                            ram_rd_en <= 0;
                            state <= 2;
                        end else begin
                            rd_addr_cnt <= rd_addr_cnt + 1;
                        end
                    end
                end
                
                2: begin // Ожидание завершения обработки арифметикой
                    valid_in <= 0;
                    if (valid_out) begin
                        arithmetic_busy <= 0;
                        state <= 3;
                        // Запись результата в FIFO
                        data_to_fifo <= Q;
                        fifo_wr_en <= 1;
                    end
                end
                
                3: begin // Завершение
                    fifo_wr_en <= 0;
                    state <= 0;
                end
            endcase
        end
    end

    //////////////////////////////////////////////////////////////////////////////////
    // Управление чтением из FIFO (по отпусканию KEY1)
    //////////////////////////////////////////////////////////////////////////////////
    always_ff @(posedge clk) begin
        if (rst || (fifo_empty && fifo_read_active)) begin
            fifo_read_active <= 0;
        end else if (read_fifo) begin
            fifo_read_active <= 1;
        end
    end

    assign read_fifo    = start_work_fall;
    assign ram_rd_addr  = rd_addr_cnt;
    assign fifo_rd_en   = fifo_read_active;

    //////////////////////////////////////////////////////////////////////////////////
    // Инстанцирование арифметического модуля (из ЛР №6)
    //////////////////////////////////////////////////////////////////////////////////
    arithmetic u_arithmetic (
        .i_clk   (clk),
        .i_rst_n (~rst),
        .i_valid (valid_in),
        .i_d     (d),
        .i_b     (b),
        .i_e     (e),
        .i_c     (c),
        .o_Q     (Q),
        .o_valid (valid_out)
    );

    //////////////////////////////////////////////////////////////////////////////////
    // Инстанцирование RAM
    //////////////////////////////////////////////////////////////////////////////////
    ram #(
        .DATA_WIDTH  (RAM_DATA_WIDTH),
        .DEPTH       (RAM_DEPTH),
        .ADDR_WIDTH  (RAM_ADDR_WIDTH)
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

    //////////////////////////////////////////////////////////////////////////////////
    // Инстанцирование FIFO (размерность 12 бит - результат Q)
    //////////////////////////////////////////////////////////////////////////////////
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

    //////////////////////////////////////////////////////////////////////////////////
    // Выход на GPIO
    //////////////////////////////////////////////////////////////////////////////////
    assign o_gpio = fifo_rd_data;

endmodule