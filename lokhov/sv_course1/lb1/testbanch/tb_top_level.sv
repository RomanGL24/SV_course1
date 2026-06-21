`timescale 1ns / 1ps

module tb_top_level;

    reg [4:0] addr;
    reg [3:0] sel;
    wire [12:0] out;
    
    integer error_count;
    integer test_count;
    integer a, s, i;
    reg y_expected;
    reg x1_exp, x2_exp, x3_exp, x4_exp;
    reg check_ok;
    
    top_level uut (
        .addr(addr),
        .sel(sel),
        .out(out)
    );
    
    initial begin
        error_count = 0;
        test_count = 0;
        for (a = 0; a < 20; a = a + 1) begin
            for (s = 0; s < 13; s = s + 1) begin
                addr = a;
                sel = s;
                
                x1_exp = (a == 0);
                x2_exp = (a == 1);
                x3_exp = (a == 2);
                x4_exp = (a == 3);
                
                y_expected = (x1_exp & ~x2_exp & x4_exp) | 
                             (~x2_exp & ~x4_exp) | 
                             (x1_exp & x3_exp) | 
                             (x2_exp & x3_exp);
                
                #10;
                
                check_ok = (out[s] == y_expected);
                
                for (i = 0; i < 13; i = i + 1) begin
                    if (i != s && out[i] != 0) check_ok = 0;
                end
                
                if (check_ok == 0) begin
                    $display("ERROR: addr=%0d sel=%0d", a, s);
                    error_count = error_count + 1;
                end
                test_count = test_count + 1;
            end
        end
        
        $display("==================================================");
        $display("Tests: %0d, Errors: %0d", test_count, error_count);
        if (error_count == 0) $display("PASSED");
        else $display("FAILED");
        
        $finish;
    end

endmodule