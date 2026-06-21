module practica_3 #(
    parameter WIO = 4
)
(
    input       i_clk,

    input  [WIO-1:0] i_a,
    input  [WIO-1:0] i_b,
    input            i_valid,
    
    output [WIO-1:0] o_sum,
    output o_overflow,
    output o_valid
);

    localparam RANGE_N = 'b1 << (WIO-1);

    localparam RANGE_P = RANGE_N -1;

    logic [3:0] sum_temp;

    //logic overflow;
    
    always_ff @(posedge i_clk) begin
        
        sum_temp <= i_a + i_b;

    end

    assign o_overflow = (~i_a[WIO-1] & ~i_b[WIO-1] & sum_temp[WIO-1]) | 
                        ( i_a[WIO-1] & i_b[WIO-1] & ~sum_temp[WIO-1]);

    assign o_sum = o_overflow ? (i_a[WIO-1] ? RANGE_N : RANGE_P) : sum_temp;

endmodule