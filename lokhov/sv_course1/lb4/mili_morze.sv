module mili_morze (
    input  logic i_clk,
    input  logic i_reset,     
    input  logic i_en,        
    output logic o_led
);
    localparam DOT_TICKS    = 92_000_000;
    localparam DASH_TICKS   = DOT_TICKS * 3;
    localparam SYM_PAUSE    = DOT_TICKS;                                       //    . - - - . . - . . . -
    localparam LETTER_PAUSE = DOT_TICKS * 3;
    localparam WORD_PAUSE = DOT_TICKS * 7;

    typedef enum logic [4:0] {
        IDLE,
        J_DOT, J_PAUSE1, J_DASH1, J_PAUSE2, J_DASH2, J_PAUSE3, J_DASH3, PAUSE_J_U,
        U_DOT1, U_PAUSE1, U_DOT2, U_PAUSE2, U_DASH, U_PAUSE3, PAUSE_U_V,
        V_DOT1, V_PAUSE1, V_DOT2, V_PAUSE2, V_DOT3, V_PAUSE3, V_DASH, V_PAUSE4, PAUSE_V_END, WORD_PAUZ
    } statetype;
    
    statetype state, nextstate;
    logic [31:0] counter;
    logic [31:0] period;
    
    // state register  
    always_ff @(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            counter <= 0;
        end else  if (counter == 0) begin
                // if (period > 0) begin
                    counter <= period - 1;
                // end
            end else begin
                counter <= counter - 1;
            end
        end
    
    
    
    always_ff @(posedge i_clk, posedge i_reset) begin
        if (i_reset) begin
            state <= IDLE;
        end else if (counter == 0) begin
                state <= nextstate;
            end 
            end
        
    
    always_comb begin
        nextstate = state;
        period = 0;
        o_led = 1'b0;  
        
        case (state)
            IDLE: begin
                if (i_en) begin
                    nextstate = J_DOT;
                    period = DOT_TICKS;
                    o_led = 1'b0;
                end
            end
            
            J_DOT: begin
                nextstate = J_PAUSE1;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end

            J_PAUSE1: begin
                nextstate = J_DASH1;
                period = DASH_TICKS;
                o_led = 1'b0;
            end

            J_DASH1: begin
                nextstate = J_PAUSE2;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            
J_PAUSE2: begin
                nextstate = J_DASH2;
                period = DASH_TICKS;
                o_led = 1'b0;
end


            J_DASH2: begin
                nextstate = J_PAUSE3;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            
J_PAUSE3: begin
                nextstate = J_DASH3;
                period = DASH_TICKS;
                o_led = 1'b0;
end

            J_DASH3: begin
                nextstate = PAUSE_J_U;
                period = LETTER_PAUSE;
                o_led = 1'b1;
            end
            
            PAUSE_J_U: begin
                nextstate = U_DOT1;
                period = DOT_TICKS;
                o_led = 1'b0;
            end
           

            U_DOT1: begin
                nextstate = U_PAUSE2;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            U_PAUSE2: begin
                nextstate = U_DOT2;
                period = DOT_TICKS;
                o_led = 1'b0;
end
            U_DOT2: begin
                nextstate = U_PAUSE3;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            U_PAUSE3: begin
                nextstate = U_DASH;
                period = DASH_TICKS;
                o_led = 1'b0;
end
            U_DASH: begin
                nextstate = PAUSE_U_V;
                period = LETTER_PAUSE;
                o_led = 1'b1;
            end
            
            PAUSE_U_V: begin
                nextstate = V_DOT1;
                period = DOT_TICKS;
                o_led = 1'b0;
            end

            V_DOT1: begin
                nextstate = V_PAUSE2;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            V_PAUSE2: begin
                nextstate = V_DOT2;
                period = DOT_TICKS;
                o_led = 1'b0;
            end
            V_DOT2: begin
                nextstate = V_PAUSE3;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            V_PAUSE3: begin
                nextstate = V_DOT3;
                period = DOT_TICKS;
                o_led = 1'b0;
            end
            V_DOT3: begin
                nextstate = V_PAUSE4;
                period = SYM_PAUSE;
                o_led = 1'b1;
            end
            V_PAUSE4: begin
                nextstate = V_DASH;
                period = DASH_TICKS;
                o_led = 1'b0;
            end
            V_DASH: begin
                nextstate = WORD_PAUZ;
                period = WORD_PAUSE;
                o_led = 1'b1;
            end
            
            WORD_PAUZ: begin
                nextstate = J_DOT;
                period = DOT_TICKS;
                o_led = 1'b0;
            end

            default: begin
                nextstate = IDLE;
                o_led = 1'b0;
            end
        endcase
    end

endmodule