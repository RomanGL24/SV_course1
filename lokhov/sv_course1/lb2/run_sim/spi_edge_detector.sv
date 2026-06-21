module spi_edge_detector (
    input  logic i_clk,      // системная тактовая частота (130 MHz)
    input  logic i_rst,      // синхронный сброс (активный высокий)
    input  logic i_sck,      // сигнал SCK от master
    output logic o_edge      // импульс на 1 такт clk при заднем фронте SCK (CPHA=1)
);

    logic sck_ff;

    always_ff @(posedge i_clk) begin
        if (i_rst) begin
            sck_ff <= 1'b0;
        end else begin
            sck_ff <= i_sck;
        end
    end

    // Задний фронт: предыдущий SCK = 1, текущий = 0
    // Для режима CPHA=1, CPOL=1 захват данных происходит по заднему фронту
    assign o_edge = ~i_sck & sck_ff;

endmodule