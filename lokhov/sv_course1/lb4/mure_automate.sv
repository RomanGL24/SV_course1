module mure_automate (
    input  logic       i_clk,
    input  logic       i_reset,      // active HIGH reset (после инверсии)
    output logic [7:0] o_leds
);

    // State enumeration (9 states)
    typedef enum logic [3:0] {
        S0, S1, S2, S3,
        S4, S5, S6, S7,
        S8
    } statetype;
    
    statetype state, nextstate;
    
    // Counter for 0.8 sec at 115 MHz (92,000,000 ticks)
    localparam COUNTER_MAX = 92_000_000;
    logic [26:0] counter;
    
    // state register with counter
     always_ff @(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            counter <= 0;
        end else if (counter == COUNTER_MAX - 1) begin
                counter <= 0;
            end else begin
                counter <= counter + 1;
            end
        end

    
    always_ff @(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            state <= S0;
        end else if (counter == COUNTER_MAX - 1) begin
            state <= nextstate; 
        end
    end
    
    
    // next state logic
    always_comb begin
        case (state)
            S0: nextstate = S1;
            S1: nextstate = S2;
            S2: nextstate = S3;
            S3: nextstate = S4;
            S4: nextstate = S5;
            S5: nextstate = S6;
            S6: nextstate = S7;
            S7: nextstate = S8;
            S8: nextstate = S0;
            default: nextstate = S0;
        endcase
    end
    
    // output logic 
    always_ff @(posedge i_clk) begin
        case (state)
            S0: o_leds = 8'b11110000;  // жжжжчччч
            S1: o_leds = 8'b01111000;  // чжжжжччч
            S2: o_leds = 8'b00111100;  // ччжжжжчч
            S3: o_leds = 8'b00011110;  // чччжжжжч
            S4: o_leds = 8'b00001111;  // ччччжжжж
            S5: o_leds = 8'b00011110;  // чччжжжжч
            S6: o_leds = 8'b00111100;  // ччжжжжчч
            S7: o_leds = 8'b01111000;  // чжжжжччч
            S8: o_leds = 8'b11111111;  // жжжжжжжж
            default: o_leds = 8'b00000000;
        endcase
    end

endmodule