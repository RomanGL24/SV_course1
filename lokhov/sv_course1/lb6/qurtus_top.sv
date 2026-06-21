// Верхний уровень для синтеза в Quartus
module top (
    input  logic        i_clk_50,      // 50 МГц внешний тактовый генератор
    input  logic        i_rst_n,       // Кнопка сброса
    input  logic [1:0]  i_key,         // Кнопки
    input  logic [3:0]  i_switch,      // DIP-переключатели
    output logic [7:0]  o_led,         // Светодиоды
    output logic [11:0] o_gpio         // GPIO для отладки
);

    // PLL для генерации 100 МГц из 50 МГц
    // (нужно сгенерировать IP-core ALTPLL в Quartus)
    logic clk_100;
    
    // Сигналы для тестирования
    logic signed [11:0] d, b, e, c, q;
    logic valid_in, valid_out;
    
    // Простая логика для генерации тестовых данных
    // (можно заменить на более сложную)
    logic [3:0] test_cnt;
    
    always_ff @(posedge clk_100 or negedge i_rst_n) begin
        if (!i_rst_n) begin
            test_cnt <= 0;
            valid_in <= 0;
            d <= 0;
            b <= 0;
            e <= 0;
            c <= 0;
        end else begin
            if (test_cnt < 10) begin
                valid_in <= 1;
                // Тестовые данные
                case (test_cnt)
                    0: begin d <= 64;  b <= 64;  e <= 128; c <= 64;  end
                    1: begin d <= 0;   b <= 0;   e <= 0;   c <= 0;   end
                    2: begin d <= -64; b <= 64;  e <= 0;   c <= -32; end
                    3: begin d <= 32;  b <= 48;  e <= 96;  c <= 16;  end
                    4: begin d <= 320; b <= 448; e <= 512; c <= 128; end
                    5: begin d <= -32; b <= -64; e <= 64;  c <= 32;  end
                    6: begin d <= 2047;b <= 2047;e <= 2047;c <= -2047;end
                    7: begin d <= -2047;b <= -2047;e <= -2047;c <= 2047;end
                    8: begin d <= 1;   b <= 2;   e <= 4;   c <= 1;   end
                    9: begin d <= 100; b <= 200; e <= 500; c <= 50;  end
                endcase
                test_cnt <= test_cnt + 1;
            end else begin
                valid_in <= 0;
            end
        end
    end
    
    // Инстанцирование арифметического устройства
    arithmetic u_arithmetic (
        .i_clk   (clk_100),
        .i_rst_n (i_rst_n),
        .i_valid (valid_in),
        .i_d     (d),
        .i_b     (b),
        .i_e     (e),
        .i_c     (c),
        .o_Q     (q),
        .o_valid (valid_out)
    );
    
    // Вывод на светодиоды (младшие 8 бит результата)
    assign o_led = q[7:0];
    
    // Вывод на GPIO для отладки
    assign o_gpio = q;

endmodule