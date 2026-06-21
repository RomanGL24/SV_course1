module spi_slave_rx #(
    parameter INPUT_W = 1,
    parameter OUTPUT_W = 11
)(
    input  logic i_clk,          // 130 MHz
    input  logic i_rst,          // синхронный сброс (активный высокий)
    input  logic i_ssn,          // Slave Select (активный низкий)
    input  logic i_sck,          // SPI clock (26 MHz, CPOL=1)
    input  logic i_mosi,         // входные данные (1 бит)
    output logic [OUTPUT_W-1:0] o_rx_data,   // принятое слово
    output logic o_rx_valid                  // валидность данных на выходе
);

    localparam DELAY = OUTPUT_W / INPUT_W;   // = 11

    logic shift_en;
    logic word_ready;
    logic [DELAY-1:0] shift_reg_data;

    // Детектор заднего фронта SCK (для CPHA=1, CPOL=1)
    spi_edge_detector edge_detector_inst (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_sck(i_sck),
        .o_edge(shift_en)
    );

    // Сдвиговый регистр
    spi_shift_register #(
        .DELAY(DELAY)
    ) shift_reg_inst (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_shift_en(shift_en),
        .i_mosi(i_mosi),
        .o_data(shift_reg_data)
    );

    // Счетчик бит
    spi_counter #(
        .OUTPUT_W(OUTPUT_W)
    ) bit_counter_inst (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_shift_en(shift_en),
        .i_ssn(i_ssn),
        .o_word_ready(word_ready)
    );

    // Выходной регистр с валидностью
    always_ff @(posedge i_clk) begin
        if (i_rst) begin
            o_rx_data <= '0;
            o_rx_valid <= 1'b0;
        end else if (word_ready) begin
            o_rx_data <= shift_reg_data;
            o_rx_valid <= 1'b1;
        end else begin
            o_rx_valid <= 1'b0;
        end
    end

endmodule