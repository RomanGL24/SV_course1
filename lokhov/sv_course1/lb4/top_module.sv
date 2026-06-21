module top_module (
    input  logic       i_clk_50,
    input  logic       i_key0,
    input  logic       i_key1,
    output logic [7:0] o_leds
);

    logic pll_clk;
    logic rst_n;
    logic [7:0] fixed_leds;
    logic morse_led;
    
    assign rst_n = ~i_key1;
    
    pll_115 u_pll (
        .areset(1'b0),      // PLL сброс отключен (или подключить к rst_n)
        .inclk0(i_clk_50),
        .c0(pll_clk),
        .locked()           // не используется, оставляем пустым
    );
    
    mure_automate u_fixed (
        .i_clk(pll_clk),
        .i_reset(rst_n),
        .o_leds(fixed_leds)
    );
    
    mili_morze u_morse (
        .i_clk(pll_clk),
        .i_reset(rst_n),
        .i_en(i_key0),
        .o_led(morse_led)
    );
    
    always_comb begin
        if (i_key0) begin
            o_leds = {7'b0000000, morse_led};
        end else begin
            o_leds = fixed_leds;
        end
    end

endmodule