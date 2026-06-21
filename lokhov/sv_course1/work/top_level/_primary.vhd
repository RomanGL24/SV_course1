library verilog;
use verilog.vl_types.all;
entity top_level is
    port(
        addr            : in     vl_logic_vector(4 downto 0);
        sel             : in     vl_logic_vector(3 downto 0);
        \out\           : out    vl_logic_vector(12 downto 0)
    );
end top_level;
