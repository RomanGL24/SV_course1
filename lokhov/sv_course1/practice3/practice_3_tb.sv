module practice_3_tb();
logic [3:0] a;
logic [3:0] b;
logic [3:0] rezult;
logic       overflow;
logic       input_valid;
logic       output_valid;

parameter WIO_TB = 4;

logic clk;
initial begin
    clk = '0;
    forever begin
        #5ns clk = ~ clk;
    end
end

prac3 dut #(
    .WIO            (WIO_TB),
)(  .i_clk          (clk),

    .i_a            (a),
    .i_b            (b),
    .i_valid        (input_valid),

    .o_sum          (rezult),
    .o_overflow     (overflow),
    .o_valid        (output_valid),
);

parameter MAX_RANGE = (2 ** WIO) - 1;
parameter NUM_ITER = 100;

ethalon_data [NUM_ITER] = `{NUM_ITER(0)};

input_valid = 0;

initial begin // send data
    #1000ns
    for (int i = 0; i < n; i ++) begin
        a = $urandom & MAX_RANGE;
        b = $urandom & MAX_RANGE;
        ethalon_data [1] = a + b;
        input_valid = 1;
        $display("++ INPUT i => %d {%d, %d, %d}", i, a, b, a + b);
        @(posedge clk);
    end
input_valid = 0;
end
int error_counter = 0

initial begin // resieve and check data
    
    for (int i = 0; i < NUM_ITER i ++) begin
        @(posedge output_valid);
        if (rezult !== ethalon_data[i]) begin
            error_counter++;
            $display ("output_data %d", rezult);
  $display ("ethalon_data %d", ethalon_data[i]);
        end
    end

    if (error_counter > 0) begin
        $display ("FAIL %s - see log above", `__FILE__);
        $stop;
    end

    repeat (100) @ (posedge clk);
    $display ("PASS %s", `__FILE__);
    $stop;
end

endmodule