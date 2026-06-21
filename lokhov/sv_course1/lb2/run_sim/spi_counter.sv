module spi_counter #(
    parameter OUTPUT_W = 11
)(
    input  logic i_clk,
    input  logic i_rst,          // синхронный сброс (активный высокий)
    input  logic i_shift_en,     // инкремент при каждом сдвиге
    input  logic i_ssn,          // сигнал выбора ведомого (активный низкий)
    output logic o_word_ready    // импульс при приеме OUTPUT_W бит
);

    logic [$clog2(OUTPUT_W)-1:0] count;

    always_ff @(posedge i_clk) begin
        if (i_rst) begin
            count <= '0;
        end else if (i_ssn) begin
            count <= '0;                    // сброс при неактивном SS (SSn = 1)
        end else if (i_shift_en) begin
            if (count == OUTPUT_W - 1) begin
                count <= '0;
            end else begin
                count <= count + 1;
            end
        end
    end
logic word_ready;
    assign word_ready = (count == OUTPUT_W - 1) & i_shift_en;

always_ff @(posedge i_clk) o_word_ready <= word_ready;

endmodule