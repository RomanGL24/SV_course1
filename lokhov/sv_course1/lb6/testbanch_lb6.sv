// testbench_detailed.sv - С выводом всех промежуточных значений

`timescale 1ns / 1ps

module tb_detailed();

    logic clk, rst_n, valid_in, valid_out;
    logic signed [11:0] d, b, e, c, q;
    
    arithmetic dut (
        .i_clk(clk), .i_rst_n(rst_n), .i_valid(valid_in),
        .i_d(d), .i_b(b), .i_e(e), .i_c(c),
        .o_Q(q), .o_valid(valid_out)
    );
    
    always #5 clk = ~clk;
    
    // Ручной расчет с пояснениями
    task manual_calculation;
        input signed [11:0] din, bin, ein, cin;
        
        real dr, br, er, cr;
        real d2_real, b9_real, numerator, q_real;
        integer q_scaled, q_rounded;
        
        dr = din / 64.0;
        br = bin / 64.0;
        er = ein / 64.0;
        cr = cin / 64.0;
        
        $display("\n=== MANUAL CALCULATION ===");
        $display("Inputs in real numbers:");
        $display("  d = %.4f (%d)", dr, din);
        $display("  b = %.4f (%d)", br, bin);
        $display("  e = %.4f (%d)", er, ein);
        $display("  c = %.4f (%d)", cr, cin);
        
        d2_real = dr * dr;
        b9_real = 9.0 * br;
        numerator = (er - d2_real) + (b9_real - 1.0);
        q_real = numerator / 3.2 - cr;
        
        $display("\nFormula steps:");
        $display("  d^2 = %.4f", d2_real);
        $display("  9*b = %.4f", b9_real);
        $display("  9*b - 1 = %.4f", b9_real - 1.0);
        $display("  e - d^2 = %.4f", er - d2_real);
        $display("  Numerator = (e-d^2) + (9b-1) = %.4f", numerator);
        $display("  Numerator / 3.2 = %.4f", numerator / 3.2);
        $display("  Q (real) = %.4f", q_real);
        
        q_scaled = integer'(q_real * 64.0);
        $display("\nScaled to Q6.6: %.4f * 64 = %d", q_real, q_scaled);
        
        if (q_scaled > 2047) begin
            $display("Clipped to MAX: 2047");
            q_scaled = 2047;
        end
        if (q_scaled < -2047) begin
            $display("Clipped to MIN: -2047");
            q_scaled = -2047;
        end
        
        $display("Final expected Q: %d (%.4f)", q_scaled, q_scaled/64.0);
    endtask
    
    initial begin
        $dumpfile("tb_detailed.vcd");
        $dumpvars(0, tb_detailed);
        
        clk = 0; rst_n = 0; valid_in = 0;
        d = 0; b = 0; e = 0; c = 0;
        
        #20 rst_n = 1;
        #10;
        
        // ТЕСТ 1: Все единицы
        $display("\n========== TEST 1: d=1.0, b=1.0, e=1.0, c=0 ==========");
        manual_calculation(64, 64, 64, 0);
        
        valid_in = 1;
        d = 64; b = 64; e = 64; c = 0;
        #10 valid_in = 0;
        
        repeat(12) @(posedge clk);
        
        if (valid_out) begin
            $display("\n=== RTL RESULT ===");
            $display("RTL output: %d (%.4f)", q, q/64.0);
        end
        
        #50;
        
        // ТЕСТ 2: Все нули
        $display("\n========== TEST 2: All zeros ==========");
        manual_calculation(0, 0, 0, 0);
        
        valid_in = 1;
        d = 0; b = 0; e = 0; c = 0;
        #10 valid_in = 0;
        
        repeat(12) @(posedge clk);
        
        if (valid_out) begin
            $display("\n=== RTL RESULT ===");
            $display("RTL output: %d (%.4f)", q, q/64.0);
        end
        
        #50;
        
        // ТЕСТ 3: Только e=1
        $display("\n========== TEST 3: e=1.0, others 0 ==========");
        manual_calculation(0, 0, 64, 0);
        
        valid_in = 1;
        d = 0; b = 0; e = 64; c = 0;
        #10 valid_in = 0;
        
        repeat(12) @(posedge clk);
        
        if (valid_out) begin
            $display("\n=== RTL RESULT ===");
            $display("RTL output: %d (%.4f)", q, q/64.0);
        end
        
        #100 $finish;
    end

endmodule