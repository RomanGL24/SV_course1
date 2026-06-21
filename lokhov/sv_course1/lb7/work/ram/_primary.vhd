library verilog;
use verilog.vl_types.all;
entity ram is
    generic(
        DATA_WIDTH      : integer := 48;
        ADDR_WIDTH      : integer := 8;
        DEPTH           : integer := 256
    );
    port(
        i_clk           : in     vl_logic;
        i_wr_en_0       : in     vl_logic;
        i_wr_addr_0     : in     vl_logic_vector;
        i_wr_data_0     : in     vl_logic_vector;
        i_wr_en_1       : in     vl_logic;
        i_wr_addr_1     : in     vl_logic_vector;
        i_wr_data_1     : in     vl_logic_vector;
        i_rd_addr       : in     vl_logic_vector;
        o_rd_data       : out    vl_logic_vector
    );
end ram;
