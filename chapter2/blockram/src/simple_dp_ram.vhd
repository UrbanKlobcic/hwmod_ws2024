library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity simple_dp_ram is
	generic (
		ADDR_WIDTH : positive := 8;
		DATA_WIDTH : positive := 32
	);
	port (
		clk   : in std_ulogic;
		res_n : in std_ulogic;

		rd_addr : in std_ulogic_vector(ADDR_WIDTH - 1 downto 0);
		rd_data : out std_ulogic_vector(DATA_WIDTH - 1 downto 0);

		wr_en   : in std_ulogic;
		wr_addr : in std_ulogic_vector(ADDR_WIDTH - 1 downto 0);
		wr_data : in std_ulogic_vector(DATA_WIDTH - 1 downto 0)
	);
end entity;

architecture arch of simple_dp_ram is
  constant DEPTH : natural := 2**ADDR_WIDTH;

  subtype addr_t is natural range 0 to DEPTH-1;
  type ram_t is array (addr_t) of std_ulogic_vector(DATA_WIDTH-1 downto 0);

  signal mem         : ram_t := (others => (others => '0'));  -- init only for sim
  signal rd_data_reg : std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');

  constant ZERO_ADDR : std_ulogic_vector(ADDR_WIDTH-1 downto 0) := (others => '0');
  constant ZERO_DATA : std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');


begin

	process(res_n, clk) 
	begin 
		if res_n = '0' then 

		elsif rising_edge(clk) then
			-- WRITE: (optionally ignore writes to address 0; not required, but harmless)
			if wr_en = '1' then
				if wr_addr /= ZERO_ADDR then
					mem(to_integer(unsigned(wr_addr))) <= wr_data;
				end if;
			end if;
			rd_data_reg <= mem(to_integer(unsigned(rd_addr)));
			--report "address " & to_string(to_integer(unsigned(wr_addr))) & " data: " & to_string(mem(to_integer(unsigned(wr_addr))));
		end if;
		
	end process;

	---------------------------------------------------------------------------
	-- WRITE-THROUGH / BYPASS + hard-zero at address 0
	-- This creates a combinational path from wr_data to rd_data,
	-- so reading and writing the same address in the same cycle shows NEW data.
	---------------------------------------------------------------------------
	rd_data <= 	ZERO_DATA when (rd_addr = ZERO_ADDR) else
				wr_data   when (wr_en = '1' and rd_addr = wr_addr and rd_addr /= ZERO_ADDR) else
				rd_data_reg;

end architecture;
