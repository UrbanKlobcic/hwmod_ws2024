library ieee;
use ieee.std_logic_1164.all;

entity lfsr is
	generic (
		LFSR_WIDTH : integer;
		POLYNOMIAL : std_ulogic_vector
	);
	port (
		clk         : in std_ulogic;
		res_n       : in std_ulogic;
		load_seed_n : in std_ulogic;
		seed        : in std_ulogic_vector(LFSR_WIDTH-1 downto 0);
		prdata      : out std_ulogic
	);

	--assert LFSR_WIDTH > 0 report "LFSR_WIDTH must be > 0" severity failure;
  	--assert POLYNOMIAL'length = LFSR_WIDTH report "POLYNOMIAL'length must equal LFSR_WIDTH" severity failure;
end entity;

architecture arch of lfsr is
	-- Add signals as required
	signal lfsr_vector : std_ulogic_vector(LFSR_WIDTH-1 downto 0) := (others => '0');
begin
	-- Implement LFSR
	process(res_n, clk) 
		variable fb : std_ulogic; -- feedback bit
	begin 
		if res_n = '0' then
			lfsr_vector <= (others => '0');
		elsif rising_edge(clk) then
			if load_seed_n = '1' then
				fb := '0';
				for i in 0 to LFSR_WIDTH-2 loop
					lfsr_vector(i+1) <= lfsr_vector(i);
					if POLYNOMIAL(i) = '1' then
						fb := fb xor lfsr_vector(i);
					end if;
					if i = LFSR_WIDTH-2 and POLYNOMIAL(LFSR_WIDTH-1) = '1' then 
						fb := fb xor lfsr_vector(LFSR_WIDTH-1);
					end if;
				end loop;
				lfsr_vector(0) <= fb;
				prdata <= lfsr_vector(LFSR_WIDTH-1);
			else
				lfsr_vector <= seed;
			end if;
		end if;
	end process;
end architecture;
