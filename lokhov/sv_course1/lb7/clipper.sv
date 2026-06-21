// Для симметричного диапазона Q6.6: [-2047, 2047]
module clip #(
    parameter IN_WIDTH = 16,
    parameter OUT_WIDTH = 12,
    parameter MIN_VAL = -2047,
    parameter MAX_VAL = 2047
) (
    input  logic signed [IN_WIDTH-1:0] i_data,
    output logic signed [OUT_WIDTH-1:0] o_data
);
    logic signed [OUT_WIDTH-1:0] clipped;
    
    always_comb begin
        if (i_data > MAX_VAL)
            clipped = MAX_VAL;
        else if (i_data < MIN_VAL)
            clipped = MIN_VAL;
        else
            clipped = i_data[OUT_WIDTH-1:0];
    end
    
    assign o_data = clipped;
endmodule