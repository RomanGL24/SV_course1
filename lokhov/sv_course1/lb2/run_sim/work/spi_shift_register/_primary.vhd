library verilog;
use verilog.vl_types.all;
entity spi_shift_register is
    generic(
        DELAY           : integer := 11
    );
    port(
        i_clk           : in     vl_logic;
        i_rst           : in     vl_logic;
        i_shift_en      : in     vl_logic;
        i_mosi          : in     vl_logic;
        o_data          : out    vl_logic_vector
    );
end spi_shift_register;
