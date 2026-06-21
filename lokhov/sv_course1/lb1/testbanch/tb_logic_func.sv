`timescale 1ns / 1ps

module tb_logic_func;

    // Сигналы (используем reg и wire вместо logic)
    reg x1, x2, x3, x4;
    wire y;
    
    // Счётчики ошибок
    integer error_count;
    integer test_count;
    integer i;
    
    // Временные переменные
    reg y_expected;
    reg x1_exp, x2_exp, x3_exp, x4_exp;
    
    // Инстанс тестируемого модуля
    logic_func uut (
        .x1 (x1),
        .x2 (x2),
        .x3 (x3),
        .x4 (x4),
        .y  (y)
    );
    
    // Эталонная модель (функция)
    function model_y;
        input a, b, c, d;
        begin
            model_y = (a & ~b &  d) |
                      (~b & ~d)       |
                      (a &  c)        |
                      (b &  c);
        end
    endfunction
    
    // Основной тестовый блок
    initial begin
        // Инициализация счётчиков
        error_count = 0;
        test_count = 0;
        
        // Перебор всех 16 комбинаций
        for (i = 0; i < 16; i = i + 1) begin
            // Раскладываем i на биты
            x1 = (i >> 3) & 1;
            x2 = (i >> 2) & 1;
            x3 = (i >> 1) & 1;
            x4 = (i >> 0) & 1;
            
            // Ожидаемое значение
            y_expected = model_y(x1, x2, x3, x4);
            
            // Задержка для стабилизации
            #10;
            
            // Сравнение
            if (y !== y_expected) begin
                $display("  %b  %b  %b  %b |    %b    |    %b    |  ERROR", 
                         x1, x2, x3, x4, y, y_expected);
                error_count = error_count + 1;
            end else begin
                $display("  %b  %b  %b  %b |    %b    |    %b    |  OK", 
                         x1, x2, x3, x4, y, y_expected);
            end
            test_count = test_count + 1;
        end
        
        // Итоговый отчёт (теперь внутри initial блока)
        $display("==================================================");
        $display("Tests completed: %0d", test_count);
        $display("Errors: %0d", error_count);
        
        if (error_count == 0)
            $display("RESULT: PASSED");
        else
            $display("RESULT: FAILED");
        
        $finish;
    end
    
    // Мониторинг
    initial begin
        $monitor("Time=%0t | x1=%b x2=%b x3=%b x4=%b | y=%b", 
                 $time, x1, x2, x3, x4, y);
    end

endmodule