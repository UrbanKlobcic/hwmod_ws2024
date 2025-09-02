library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sorting_network_pkg.all;

entity sorting_network is
	generic (
		DATA_WIDTH : natural := 32
	);
	port (
		clk      : in std_logic;
		res_n    : in std_logic;

		unsorted_data : in  std_ulogic_vector;
		sorted_data   : out std_ulogic_vector;

		start : in std_ulogic;
		done  : out std_ulogic
	);
end entity;

architecture beh of sorting_network is
	procedure assert_done(signal s_done : out std_ulogic) is
	begin
		wait until falling_edge(clk);
		s_done <= '1';
		wait until falling_edge(clk);
		s_done <= '0';
	end procedure;

	constant vector_data_length : integer := unsorted_data'length;
	constant data_length : integer := vector_data_length/4;

	signal input_reg, output_reg : std_ulogic_vector(unsorted_data'range) := (others => '0');
	signal l1_reg, l2_reg, l3_reg : std_ulogic_vector(unsorted_data'range) := (others => '0');
begin

	process(clk, res_n) 
		variable cycle_cnt : integer := 0;
		subtype data_0_range is natural range data_length-1 downto 0;
		subtype data_1_range is natural range data_length*2-1 downto data_length;
		subtype data_2_range is natural range data_length*3-1 downto data_length*2;
		subtype data_3_range is natural range data_length*4-1 downto data_length*3; 
	begin 
		if res_n = '0' then
			input_reg <= (others => '0');
			output_reg <= (others => '0');
			l1_reg <= (others => '0');
			l2_reg <= (others => '0');
			l3_reg <= (others => '0');
			cycle_cnt := 0;
		elsif rising_edge(clk) then 
			if start = '1' then
				input_reg <= unsorted_data;
			end if;
			-- first cycle
			if input_reg(data_0_range) < input_reg(data_2_range) then
				l1_reg(data_0_range) <= input_reg(data_0_range);
				l1_reg(data_2_range) <= input_reg(data_2_range);
			else
				l1_reg(data_0_range) <= input_reg(data_2_range);
				l1_reg(data_2_range) <= input_reg(data_0_range);
			end if;
			if input_reg(data_1_range) < input_reg(data_3_range) then
				l1_reg(data_1_range) <= input_reg(data_1_range);
				l1_reg(data_3_range) <= input_reg(data_3_range);
			else
				l1_reg(data_1_range) <= input_reg(data_3_range);
				l1_reg(data_3_range) <= input_reg(data_1_range);
			end if;
			--second cycle
			if l1_reg(data_0_range) < l1_reg(data_1_range) then
				l2_reg(data_0_range) <= l1_reg(data_0_range);
				l2_reg(data_1_range) <= l1_reg(data_1_range);
			else
				l2_reg(data_0_range) <= l1_reg(data_1_range);
				l2_reg(data_1_range) <= l1_reg(data_0_range);
			end if;
			if l1_reg(data_2_range) < l1_reg(data_3_range) then
				l2_reg(data_2_range) <= l1_reg(data_2_range);
				l2_reg(data_3_range) <= l1_reg(data_3_range);
			else
				l2_reg(data_2_range) <= l1_reg(data_3_range);
				l2_reg(data_3_range) <= l1_reg(data_2_range);
			end if;
			--third cycle
			if l2_reg(data_1_range) < l2_reg(data_2_range) then
				l3_reg(data_1_range) <= l2_reg(data_1_range);
				l3_reg(data_2_range) <= l2_reg(data_2_range);
			else
				l3_reg(data_1_range) <= l2_reg(data_2_range);
				l3_reg(data_2_range) <= l2_reg(data_1_range);
			end if;
			--fourth cycle
			output_reg(data_0_range) <= l2_reg(data_0_range);
			output_reg(data_1_range) <= l3_reg(data_1_range);
			output_reg(data_2_range) <= l3_reg(data_2_range);
			output_reg(data_3_range) <= l2_reg(data_3_range);

			cycle_cnt := cycle_cnt + 1;

			if cycle_cnt = 6 then
				done <= '1';
			end if;
			
		end if;
	end process;

	sorted_data <= output_reg;
end architecture;
