library verilog;
use verilog.vl_types.all;
entity spi_counter is
    generic(
        OUTPUT_W        : integer := 11
    );
    port(
        i_clk           : in     vl_logic;
        i_rst           : in     vl_logic;
        i_shift_en      : in     vl_logic;
        i_ssn           : in     vl_logic;
        o_word_ready    : out    vl_logic
    );
end spi_counter;
