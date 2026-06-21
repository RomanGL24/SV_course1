module testabench_iz;
    
    logic i_clk;
    logic a, b, c, d;
    logic y;
    logic expected;  
    
    // Clock 
    always #5 i_clk = ~i_clk;  // 100 MHz clock
    
    function_with_register dut (
        .i_clk(i_clk),
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .y(y)
    );
    
    initial begin
        i_clk = 0;
        a = 0; b = 0; c = 0; d = 0;
        
        // Для ожидания сброса
        repeat(2) @(posedge i_clk);
        
        // Test all 16 combinations
        for (int i = 0; i < 16; i++) begin
            {a, b, c, d} = i;
            @(posedge i_clk);
            // y = (a|b)&(c|d)&(c|a) | (d|a)
            expected = ((a|b) & (c|d) & (c|a)) | (d|a);
            $display("a=%b b=%b c=%b d=%b -> y=%b (expected=%b)", 
                     a, b, c, d, y, expected);
        end
        
        #10;
        $finish;
    end
    
endmodule