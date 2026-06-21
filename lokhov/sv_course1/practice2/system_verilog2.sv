 module system_verilog2(
    input logic i_clk,
    input logic i_arst,

     input logic [100 : 0] i_a,
     input logic i_b,
     input logic i_c,

     output logic o_y);
     logic [100 : 0] a_ff;
logic  y_ff;
always_ff @(posedge i_clk) begin
a_ff <= i_a;
//b_ff <= i_b;
//c_ff <= i_c;

 y_ff <= ^a_ff ;
 //y_ff <= ~a_ff & ~b_ff & ~c_ff | a_ff & ~b_ff & ~c_ff | a_ff & ~b_ff; 
end

assign o_y = y_ff;

 endmodule

// module system_verilog
// (
// input [3:0] d0, d1, d2, d3,
// input sel,
// output logic [3:0] y
// );

// always_comb     
// case (sel)
// 2'd0: y = d0;
// 2'd1: y = d1;
// 2'd2: y = d2;
// 2'd3: y = d3;
// endcase
// endmodule

//module system_verilog
//(
 //input [3:0] d0, d1,d2,d3,
 //input  sel,
 //output [3:0] y
//);
//logic [3:0] d [0:1];
//assign d [0] = d0;
//assign d [1] = d1;
//assign d [2] = d2;
//assign d [3] = d3;
//assign y = d [sel];
//endmodule

