// Description: Округление к ближайшему целому (round half-up)
module round #(
    parameter IN_WIDTH = 30,
    parameter FRAC_BITS = 16,
    parameter OUT_WIDTH = 12
) (
    input  logic signed [IN_WIDTH-1:0] i_data,
    output logic signed [OUT_WIDTH-1:0] o_data
);
    logic signed [IN_WIDTH-FRAC_BITS-1:0] int_part_full;
    logic [FRAC_BITS-1:0] frac_part;
    logic add_one;
    logic sign_bit;

    assign int_part_full = i_data[IN_WIDTH-1:FRAC_BITS];
    assign frac_part = i_data[FRAC_BITS-1:0];
    assign sign_bit = i_data[IN_WIDTH-1];

    // round half-up: добавляем 1, если дробная часть >= 0.5
    always_comb begin
        if (frac_part[FRAC_BITS-1]) begin
            if (sign_bit) // Отрицательное число
                add_one = 0;
            else
                add_one = 1;
        end else
            add_one = 0;
        
        // Берем только нужные младшие биты целой части
        o_data = int_part_full[OUT_WIDTH-1:0] + add_one;
    end
endmodule