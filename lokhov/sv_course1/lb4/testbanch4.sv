module testbanch4();

    logic clk_50;
    logic key0, key1;
    logic [7:0] leds;
    
    top_module uut (
        .i_clk_50(clk_50),
        .i_key0(key0),
        .i_key1(key1),
        .o_leds(leds)
    );
    
    // clock generation period 20 ns
    initial begin
        clk_50 = 0;
        forever #10 clk_50 = ~clk_50;
    end
    
    initial begin
        key0 = 0;
        key1 = 1;   
        
        #50;
        key1 = 0;   
        #100;
        key1 = 1;   
        #200;
        

        $display("Testing FIXED mode...");
        #20000000;  
        
        $display("Switching to MORSE mode...");
        key0 = 1;
        #30000000;  
        

        $display("Switching back to FIXED mode...");
        key0 = 0;
        #10000000;
        
        $display("Test completed.");
        $finish;
    end
    
    initial begin
        $monitor("Time = %0t ns, KEY0=%b, KEY1=%b, LEDS=%b", 
                  $time, key0, key1, leds);
    end

endmodule