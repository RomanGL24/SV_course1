library verilog;
use verilog.vl_types.all;
entity spi_slave_rx is
    generic(
        INPUT_W         : integer := 1;
        OUTPUT_W        : integer := 11
    );
    port(
        i_clk           : in     vl_logic;
        i_arstn         : in     vl_logic;
        i_ssn           : in     vl_logic;
        i_sck           : in     vl_logic;
        i_mosi          : in     vl_logic;
        o_rx_data       : out    vl_logic_vector;
        o_rx_valid      : out    vl_logic
    );
end spi_slave_rx;
