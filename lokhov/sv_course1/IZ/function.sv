module task_logic (
    input logic a, b, c, d,
    output logic y
);
    
    logic or1_out, or2_out, or3_out, or4_out;
    logic and3_out;
    
    // OR 
    assign or1_out = a | b;
    assign or2_out = c | d;
    assign or3_out = c | a;
    assign or4_out = d | a;
    
    // AND3 
    assign and3_out = or1_out & or2_out & or3_out;
    
    // OR5 
    assign y = and3_out | or4_out;
    
endmodule