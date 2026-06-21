`timescale 1ns/1ps
// Тактовая частота: 145 MHz (период ~6.896 ns)
module tb_ram();

    // Сигналы
    logic clk;
    logic rst_n;
    
    // Порт записи 0
    logic wr_en_0;
    logic [7:0] wr_addr_0;
    logic [47:0] wr_data_0;
    
    // Порт записи 1
    logic wr_en_1;
    logic [7:0] wr_addr_1;
    logic [47:0] wr_data_1;
    
    // Порт чтения
    logic rd_en;
    logic [7:0] rd_addr;
    logic [47:0] rd_data;
    
    // Инстанцирование RAM
    ram u_ram (
        .i_clk       (clk),
        .i_rst_n     (rst_n),
        .i_wr_en_0   (wr_en_0),
        .i_wr_addr_0 (wr_addr_0),
        .i_wr_data_0 (wr_data_0),
        .i_wr_en_1   (wr_en_1),
        .i_wr_addr_1 (wr_addr_1),
        .i_wr_data_1 (wr_data_1),
        .i_rd_en     (rd_en),
        .i_rd_addr   (rd_addr),
        .o_rd_data   (rd_data)
    );
    
    // Генерация тактового сигнала 145 MHz (период ~6.896 ns)
    always begin
        clk = 0;
        #3.448;
        clk = 1;
        #3.448;
    end
    
    // Переменные для отладки
    integer i;
    logic [47:0] expected_data;
    
    // Мониторинг чтения
    always @(posedge clk) begin
        if (rd_en) begin
            $display("  READ: addr=%3d, data=%h", rd_addr, rd_data);
        end
    end
    
    // Основной тест
    initial begin
        $display("\n");
        $display("╔══════════════════════════════════════════════════════════════╗");
        $display("║            RAM TESTBENCH (2 write ports, Old data)           ║");
        $display("║                    Frequency: 145 MHz                        ║");
        $display("╚══════════════════════════════════════════════════════════════╝");
        
        // Инициализация
        rst_n = 0;
        wr_en_0 = 0;
        wr_en_1 = 0;
        rd_en = 0;
        wr_addr_0 = 0;
        wr_addr_1 = 0;
        rd_addr = 0;
        wr_data_0 = 0;
        wr_data_1 = 0;
        
        // Сброс
        repeat(5) @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        
        $display("\n────────────────────────────────────────────────────────────────");
        $display("TEST 1: Write to port 0, then read back");
        $display("────────────────────────────────────────────────────────────────");
        
        // Запись в порт 0, адрес 10
        wr_en_0 = 1;
        wr_addr_0 = 10;
        wr_data_0 = 48'hABCD1234ABCD;
        @(posedge clk);
        wr_en_0 = 0;
        
        $display("  WRITE: addr=10, data=ABCD1234ABCD (port 0)");
        
        // Чтение из того же адреса
        rd_en = 1;
        rd_addr = 10;
        @(posedge clk);
        @(posedge clk);  // Old data: результат на следующем такте
        rd_en = 0;
        
        if (rd_data == 48'hABCD1234ABCD)
            $display("  ✓ PASS: Read data matches written data");
        else
            $display("  ✗ FAIL: Expected ABCD1234ABCD, got %h", rd_data);
        
        #100;
        
        $display("\n────────────────────────────────────────────────────────────────");
        $display("TEST 2: Write to port 1, then read back");
        $display("────────────────────────────────────────────────────────────────");
        
        // Запись в порт 1, адрес 20
        wr_en_1 = 1;
        wr_addr_1 = 20;
        wr_data_1 = 48'hDEADBEEFDEAD;
        @(posedge clk);
        wr_en_1 = 0;
        
        $display("  WRITE: addr=20, data=DEADBEEFDEAD (port 1)");
        
        // Чтение
        rd_en = 1;
        rd_addr = 20;
        @(posedge clk);
        @(posedge clk);
        rd_en = 0;
        
        if (rd_data == 48'hDEADBEEFDEAD)
            $display("  ✓ PASS: Read data matches written data");
        else
            $display("  ✗ FAIL: Expected DEADBEEFDEAD, got %h", rd_data);
        
        #100;
        
        $display("\n────────────────────────────────────────────────────────────────");
        $display("TEST 3: Read during Write (Old data behavior)");
        $display("────────────────────────────────────────────────────────────────");
        
        // Сначала записываем начальное значение
        wr_en_0 = 1;
        wr_addr_0 = 30;
        wr_data_0 = 48'h555555555555;
        @(posedge clk);
        wr_en_0 = 0;
        $display("  INIT: addr=30, data=555555555555");
        
        @(posedge clk);
        
        // Чтение и запись в одном такте (читаем СТАРОЕ значение)
        rd_en = 1;
        rd_addr = 30;
        wr_en_0 = 1;
        wr_addr_0 = 30;
        wr_data_0 = 48'hAAAAAAAAAAAA;
        @(posedge clk);
        
        $display("  DURING WRITE: read addr=30 = %h (should be OLD = 555555555555)", rd_data);
        
        if (rd_data == 48'h555555555555)
            $display("  ✓ PASS: Old data correctly returned");
        else
            $display("  ✗ FAIL: Expected OLD data 555555555555, got %h", rd_data);
        
        wr_en_0 = 0;
        rd_en = 0;
        @(posedge clk);
        
        // Чтение после записи (НОВОЕ значение)
        rd_en = 1;
        rd_addr = 30;
        @(posedge clk);
        @(posedge clk);
        rd_en = 0;
        
        $display("  AFTER WRITE: read addr=30 = %h (should be NEW = AAAAAAAAAAAA)", rd_data);
        
        if (rd_data == 48'hAAAAAAAAAAAA)
            $display("  ✓ PASS: New data correctly stored");
        else
            $display("  ✗ FAIL: Expected NEW data AAAAAAAAAAAA, got %h", rd_data);
        
        #100;
        
        $display("\n────────────────────────────────────────────────────────────────");
        $display("TEST 4: Both write ports (different addresses)");
        $display("────────────────────────────────────────────────────────────────");
        
        // Запись из двух портов в разные адреса
        wr_en_0 = 1;
        wr_addr_0 = 40;
        wr_data_0 = 48'h111111111111;
        
        wr_en_1 = 1;
        wr_addr_1 = 41;
        wr_data_1 = 48'h222222222222;
        @(posedge clk);
        wr_en_0 = 0;
        wr_en_1 = 0;
        
        $display("  WRITE: addr=40, data=111111111111 (port 0)");
        $display("  WRITE: addr=41, data=222222222222 (port 1)");
        
        // Чтение обоих адресов
        rd_en = 1;
        
        rd_addr = 40;
        @(posedge clk);
        @(posedge clk);
        $display("  READ addr40 = %h", rd_data);
        
        rd_addr = 41;
        @(posedge clk);
        @(posedge clk);
        $display("  READ addr41 = %h", rd_data);
        
        rd_en = 0;
        
        #100;
        
        $display("\n────────────────────────────────────────────────────────────────");
        $display("TEST 5: Sequential read of initialized memory (memfile.dat)");
        $display("────────────────────────────────────────────────────────────────");
        
        // Чтение первых 10 адресов из инициализированной памяти
        rd_en = 1;
        for (i = 0; i < 10; i++) begin
            rd_addr = i;
            @(posedge clk);
            @(posedge clk);
            $display("  addr[%2d] = %h", i, rd_data);
        end
        rd_en = 0;
        
        #100;
        
        $display("\n────────────────────────────────────────────────────────────────");
        $display("TEST 6: Write conflict (same address, different ports)");
        $display("────────────────────────────────────────────────────────────────");
        
        // Запись в один адрес из двух портов одновременно
        wr_en_0 = 1;
        wr_addr_0 = 50;
        wr_data_0 = 48'hFFFFFFFFFFFF;
        
        wr_en_1 = 1;
        wr_addr_1 = 50;
        wr_data_1 = 48'h000000000000;
        @(posedge clk);
        wr_en_0 = 0;
        wr_en_1 = 0;
        
        $display("  WRITE CONFLICT: addr=50, port0=FFFFFFFFFFFF, port1=000000000000");
        $display("  (Result is implementation-specific - last write wins)");
        
        // Чтение результата
        rd_en = 1;
        rd_addr = 50;
        @(posedge clk);
        @(posedge clk);
        rd_en = 0;
        
        $display("  READ result = %h", rd_data);
        
        #100;
        
        $display("\n════════════════════════════════════════════════════════════════");
        $display("                    ALL TESTS COMPLETED");
        $display("════════════════════════════════════════════════════════════════\n");
        
        $finish;
    end
    
    // Мониторинг времени
    initial begin
        $timeformat(-9, 3, " ns", 10);
        $display("Simulation start time: %t", $time);
    end
    
    // Дамп для просмотра
    initial begin
        $dumpfile("tb_ram.vcd");
        $dumpvars(0, tb_ram);
    end

endmodule