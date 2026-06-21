library verilog;
use verilog.vl_types.all;
entity top_lr7 is
    generic(
        RAM_DATA_WIDTH  : integer := 48;
        FIFO_DATA_WIDTH : integer := 12;
        RAM_DEPTH       : integer := 256;
        RAM_ADDR_WIDTH  : integer := 8
    );
    port(
        i_clk_50        : in     vl_logic;
        i_key           : in     vl_logic_vector(1 downto 0);
        o_led           : out    vl_logic_vector(7 downto 0);
        o_gpio          : out    vl_logic_vector
    );
end top_lr7;
