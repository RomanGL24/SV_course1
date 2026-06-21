module spi_shift_register #(
    parameter DELAY = 11
)(
    input  logic i_clk,
    input  logic i_rst,          // синхронный сброс (активный высокий)
    input  logic i_shift_en,     // сигнал от детектора фронтов
    input  logic i_mosi,         // входные данные (1 бит)
    output logic [DELAY-1:0] o_data  // накопленное слово
);

    logic [DELAY-1:0] shift_reg;

    always_ff @(posedge i_clk) begin
        if (i_rst) begin
            shift_reg <= '0;
        end else if (i_shift_en) begin
            shift_reg <= {shift_reg[DELAY-2:0], i_mosi};
        end
    end

    assign o_data = shift_reg;

endmodule