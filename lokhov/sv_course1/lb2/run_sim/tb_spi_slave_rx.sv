module tb_spi_slave_rx;

    // Параметры
    localparam INPUT_W     = 1;
    localparam OUTPUT_W    = 11;
    localparam CLK_PERIOD  = 7.6923;   // 130 MHz -> 7.6923 ns
    localparam SCK_PERIOD  = CLK_PERIOD * 5;  // 26 MHz -> 38.4615 ns
    localparam SCK_HALF    = SCK_PERIOD / 2;
    localparam DELAY       = OUTPUT_W / INPUT_W;  // = 11

    // Параметры тестирования
    localparam NUM_SINGLE_TESTS = 5;
    localparam NUM_BURST_TESTS  = 8;
    localparam PAUSE_CYCLES     = 100;

    // Сигналы
    logic i_clk;
    logic i_rst;                    // синхронный сброс (активный высокий)
    logic i_ssn;
    logic i_sck;
    logic i_mosi;
    logic [OUTPUT_W-1:0] o_rx_data;
    logic o_rx_valid;

    // Переменные для тестирования
    integer error_count;
    integer test_num;
    integer t;
    integer bit_idx;
    
    logic [OUTPUT_W-1:0] expected_data [0:50];
    integer expected_count;
    logic [OUTPUT_W-1:0] test_word;

    // Подключение тестируемого модуля (DUT)
    spi_slave_rx #(
        .INPUT_W (INPUT_W),
        .OUTPUT_W(OUTPUT_W)
    ) dut (
        .i_clk      (i_clk),
        .i_rst      (i_rst),
        .i_ssn      (i_ssn),
        .i_sck      (i_sck),
        .i_mosi     (i_mosi),
        .o_rx_data  (o_rx_data),
        .o_rx_valid (o_rx_valid)
    );

    // Генерация системной тактовой частоты
    initial begin
        i_clk = 1'b0;
        forever #(CLK_PERIOD/2) i_clk = ~i_clk;
    end

    // синхронный сброс
    initial begin
        i_rst = 1'b1;
        repeat(10) @(posedge i_clk);
        i_rst = 1'b0;
        $display("[СБРОС] Отпущен в момент %0t нс", $time);
    end

    //  сигнал SCK (CPOL=1: в покое = 1)
    initial begin
        i_sck = 1'b1;
        forever begin
            wait(i_ssn == 1'b0);           // ждём активации SSn
            #(SCK_HALF) i_sck = 1'b0;
            #(SCK_HALF) i_sck = 1'b1;
        end
    end

    // генерация случайных данных
    function [OUTPUT_W-1:0] generate_random_word;
        logic [31:0] rand_val;
        begin
            rand_val = $urandom();
            generate_random_word = rand_val & ((1 << OUTPUT_W) - 1);
        end
    endfunction

    // отправка слова по SPI 
    task send_word;
        input [OUTPUT_W-1:0] data;
        input string mode_name;
        begin
            $display("[%s] Отправка слова: 0x%0h", mode_name, data);
            
            // CPHA=1: первый бит выставляется сразу после SSn
            i_mosi = data[OUTPUT_W-1];
            
            // Остальные биты выставляются по переднему фронту SCK
            for (bit_idx = OUTPUT_W-2; bit_idx >= 0; bit_idx = bit_idx - 1) begin
                @(posedge i_sck);
                i_mosi = data[bit_idx];
            end
            
            // Последний такт для завершения
            @(posedge i_sck);
            i_mosi = 1'b0;
        end
    endtask

    //  проверка результата
    task check_result;
        input [OUTPUT_W-1:0] expected;
        input integer test_id;
        logic [OUTPUT_W-1:0] received;
        begin
            // wait(o_rx_valid == 1'b1);
            @(posedge i_clk);
            received = o_rx_data;
            if (received !== expected) begin
                $display("[ОШИБКА] Тест %0d: Ожидалось 0x%0h, Получено 0x%0h", 
                         test_id, expected, received);
                error_count = error_count + 1;
            end else begin
                $display("[УСПЕХ] Тест %0d: 0x%0h", test_id, received);
            end
        end
    endtask

    // 7. Основной процесс тестирования
    initial begin
        error_count = 0;
        test_num = 0;
        expected_count = 0;
        
        $display("==================================================");
        $display("ТЕСТОВОЕ ОКРУЖЕНИЕ ПРИЁМНИКА SPI - ВАРИАНТ 4");
        $display("==================================================");
        $display("Параметры:");
        $display("  INPUT_W  = %0d", INPUT_W);
        $display("  OUTPUT_W = %0d", OUTPUT_W);
        $display("  DELAY    = %0d", DELAY);
        $display("  i_clk    = 130 МГц (период = %0.4f нс)", CLK_PERIOD);
        $display("  i_sck    = 26 МГц (период = %0.4f нс)", SCK_PERIOD);
        $display("  Режим SPI = CPHA=1, CPOL=1 (захват по заднему фронту)");
        $display("  Сброс    = синхронный, активный высокий");
        $display("==================================================\n");
        i_ssn  = 1'b1;
        i_mosi = 1'b0;

        // окончание сброса
        @(negedge i_rst);
        repeat(5) @(posedge i_clk);

        // Передача одного слова 
        test_num = test_num + 1;
        $display("\n========== ТЕСТ %0d: ПЕРЕДАЧА ОДНОГО СЛОВА ==========", test_num);
        
        for (t = 0; t < NUM_SINGLE_TESTS; t = t + 1) begin
            test_word = generate_random_word();
            expected_data[expected_count] = test_word;
            
            @(negedge i_clk);
            i_ssn = 1'b0;
            
            send_word(test_word, "ОДИНОЧНЫЙ");
            
            @(negedge i_sck);
            i_ssn = 1'b1;
            repeat(2) @(posedge i_clk);
            
            check_result(test_word, expected_count);
            expected_count = expected_count + 1;
        end

        $display("[ТЕСТ %0d] Завершён, текущее количество ошибок: %0d", test_num, error_count);

        // Одиночный режим с паузой между словами 
        test_num = test_num + 1;
        $display("\n========== ТЕСТ %0d: ОДИНОЧНЫЙ РЕЖИМ С ПАУЗОЙ ==========", test_num);
        
        for (t = 0; t < NUM_SINGLE_TESTS; t = t + 1) begin
            test_word = generate_random_word();
            expected_data[expected_count] = test_word;
            
            @(negedge i_clk);
            i_ssn = 1'b0;
            
            send_word(test_word, "РЕЖИМ_ПАУЗЫ");
            
            @(negedge i_sck);
            i_ssn = 1'b1;
            
            repeat(PAUSE_CYCLES) @(posedge i_clk);
            
            check_result(test_word, expected_count);
            expected_count = expected_count + 1;
        end
        $display("[ТЕСТ %0d] Завершён, текущее количество ошибок: %0d", test_num, error_count);

        //  Пакетный режим - без паузы между словами 
        test_num = test_num + 1;
        $display("\n========== ТЕСТ %0d: ПАКЕТНЫЙ РЕЖИМ (БЕЗ ПАУЗЫ) ==========", test_num);
        
        @(negedge i_clk);
        i_ssn = 1'b0;
        
        for (t = 0; t < NUM_BURST_TESTS; t = t + 1) begin
            test_word = generate_random_word();
            expected_data[expected_count] = test_word;
            send_word(test_word, "ПАКЕТНЫЙ");
            expected_count = expected_count + 1;
        end
        
        @(negedge i_sck);
        i_ssn = 1'b1;
        
        for (t = NUM_SINGLE_TESTS * 2; t < expected_count; t = t + 1) begin
            check_result(expected_data[t], t);
        end
        $display("[ТЕСТ %0d] Завершён, текущее количество ошибок: %0d", test_num, error_count);

        // Итоговый отчёт
        $display("\n==================================================");
        $display("ТЕСТИРОВАНИЕ ЗАВЕРШЕНО");
        $display("Всего ошибок: %0d", error_count);
        if (error_count == 0) begin
            $display("РЕЗУЛЬТАТ: УСПЕШНО (PASS)");
        end else begin
            $display("РЕЗУЛЬТАТ: НЕУДАЧА (FAIL)");
        end
        $display("==================================================");
        $stop;
    end

    // Монитор для вывода в консоль
    always @(posedge i_clk) begin
        if (o_rx_valid) begin
            $display("[%0t нс] o_rx_valid = 1, выходные данные = 0x%0h", $time, o_rx_data);
        end
    end

endmodule