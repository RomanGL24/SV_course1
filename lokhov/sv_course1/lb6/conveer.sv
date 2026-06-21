// Formula: Q = ((e - d^2) + (9*b - 1)) / 3.2 - c
// Format: Q6.6 (12-bit, 6 целых, 6 дробных)
// Symmetric range: [-2047, 2047]
module arithmetic (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_valid,
    input  logic signed [11:0] i_d,
    input  logic signed [11:0] i_b,
    input  logic signed [11:0] i_e,
    input  logic signed [11:0] i_c,
    output logic signed [11:0] o_Q,
    output logic        o_valid
);

    // Единый valid shift register (9 стадий -> 9 бит)

    logic [8:0] valid_pipe;

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n)
            valid_pipe <= 9'b0;
        else
            valid_pipe <= {valid_pipe[7:0], i_valid};
    end

    logic v0, v1, v2, v3, v4, v5, v6, v7, v8;

    always_comb begin
        v0 = valid_pipe[0];
        v1 = valid_pipe[1];
        v2 = valid_pipe[2];
        v3 = valid_pipe[3];
        v4 = valid_pipe[4];
        v5 = valid_pipe[5];
        v6 = valid_pipe[6];
        v7 = valid_pipe[7];
        v8 = valid_pipe[8];
    end

    // Стадия 0: Входные регистры
    logic signed [11:0] d_r, b_r, e_r, c_r;

    always_ff @(posedge i_clk) begin
        d_r <= i_d;
        b_r <= i_b;
        e_r <= i_e;
        c_r <= i_c;
    end

    // Стадия 1: d^2

    logic signed [23:0] d2;
    logic signed [11:0] b_r1, e_r1, c_r1;

    always_ff @(posedge i_clk) begin
        d2   <= d_r * d_r;
        b_r1 <= b_r;
        e_r1 <= e_r;
        c_r1 <= c_r;
    end

    // Стадия 2: b<<3 и b + (b<<3)
    logic signed [15:0] b_plus_shift;
    logic signed [23:0] d2_r1;
    logic signed [11:0] e_r2, c_r2;

    always_ff @(posedge i_clk) begin
        b_plus_shift <= (b_r1 <<< 3) + b_r1;
        d2_r1        <= d2;
        e_r2         <= e_r1;
        c_r2         <= c_r1;
    end


    // Стадия 3: (e - d^2) и (b+(b<<3)) - 1 (параллельно)
    logic signed [24:0] e_minus_d2;
    logic signed [15:0] b_term;
    logic signed [11:0] c_r3;

    always_ff @(posedge i_clk) begin
        e_minus_d2 <= {e_r2, 6'b0} - d2_r1;
        b_term     <= b_plus_shift - 16'sd64;
        c_r3       <= c_r2;
    end

    // Стадия 4: X = (e - d^2) + (b+(b<<3)-1)
   
    logic signed [24:0] X;
    logic signed [11:0] c_r4;

    always_ff @(posedge i_clk) begin
        X    <= e_minus_d2 + ({b_term, 6'b0});
        c_r4 <= c_r3;
    end

    // Стадия 5: Сдвиги X>>2, X>>4 и их суммирование 
    logic signed [28:0] X_shr2;
    logic signed [28:0] X_shr4;
    logic signed [29:0] X_sum_shr;
    logic signed [11:0] c_r5;

    always_ff @(posedge i_clk) begin
        X_sum_shr <= ({(X >>>2), 2'b0}) + (X >>> 4);
        c_r5      <= c_r4;
    end

    // Стадия 6: Вычитание c 
    logic signed [29:0] div_minus_c;

    always_ff @(posedge i_clk) begin
        div_minus_c <= X_sum_shr - ({c_r5, 10'b0});
    end

    // Стадия 7: Округление

    logic signed [11:0] Q_rounded;

    round #(
    .IN_WIDTH   (30),
    .FRAC_BITS  (14),  
    .OUT_WIDTH  (12)
) u_round (
    .i_data (div_minus_c),
    .o_data (Q_rounded)
);

    // Стадия 8: Клиппирование
    clip #(
        .IN_WIDTH   (12),
        .OUT_WIDTH  (12),
        .MIN_VAL    (-2047),
        .MAX_VAL    (2047)
    ) u_clip (
        .i_data (Q_rounded),
        .o_data (o_Q)
    );

   
    // Выходной valid 

    assign o_valid = valid_pipe[8];

endmodule