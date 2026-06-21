module logic_func (
    input  logic x1,   // входная переменная x1
    input  logic x2,   // входная переменная x2
    input  logic x3,   // входная переменная x3
    input  logic x4,   // входная переменная x4
    output logic y     // выход функции
);
    assign y = ( x1 & ~x2 &  x4) |   // x1·¬x2·x4
               (~x2 & ~x4)       |   // ¬x2·¬x4
               ( x1 &  x3)       |   // x1·x3
               ( x2 &  x3);          // x2·x3

endmodule