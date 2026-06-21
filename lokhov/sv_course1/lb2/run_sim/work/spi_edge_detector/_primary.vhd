library verilog;
use verilog.vl_types.all;
entity spi_edge_detector is
    port(
        i_clk           : in     vl_logic;
        i_rst           : in     vl_logic;
        i_sck           : in     vl_logic;
        o_edge          : out    vl_logic
    );
end spi_edge_detector;
