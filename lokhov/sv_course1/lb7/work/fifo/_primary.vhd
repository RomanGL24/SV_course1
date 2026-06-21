library verilog;
use verilog.vl_types.all;
entity fifo is
    generic(
        DATA_WIDTH      : integer := 12;
        DEPTH           : integer := 256;
        ADDR_WIDTH      : integer := 8
    );
    port(
        i_clk           : in     vl_logic;
        rst             : in     vl_logic;
        i_wr_en         : in     vl_logic;
        i_wr_data       : in     vl_logic_vector;
        o_full          : out    vl_logic;
        i_rd_en         : in     vl_logic;
        o_rd_data       : out    vl_logic_vector;
        o_empty         : out    vl_logic
    );
end fifo;
