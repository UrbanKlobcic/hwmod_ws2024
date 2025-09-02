library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.math_pkg.all;

entity stopwatch is
	generic (
		CLK_PERIOD : time;
		DIGITS : integer
	);
	port (
		clk     : in std_ulogic;
		res_n   : in std_ulogic;
		start_n : in std_ulogic;
		stop_n  : in std_ulogic;
		seconds : out unsigned(log2c(10**DIGITS)-1 downto 0)
	);
end entity;
	
architecture arch of stopwatch is
	constant TICKS_PER_SEC : natural := 10; --integer(1 sec / CLK_PERIOD);

	signal old_start_n : std_ulogic := '1';
	signal old_stop_n : std_ulogic := '1';

	type state_t is (inital, update_cnt, stopped);

	signal state : state_t;
begin

	process(res_n, clk) 
		procedure update_cnt(variable cnt_clk : inout natural; variable cnt_scnds : inout natural) is 
		begin
			if cnt_clk = TICKS_PER_SEC then 
				cnt_clk := 0;
				cnt_scnds := cnt_scnds + 1;
			else
				cnt_clk := cnt_clk + 1;
			end if; 
		end procedure;
		variable cnt_clk : natural := 0;
		variable cnt_scnds : natural := 0;
	begin 
		if res_n = '0' then
			cnt_clk   := 0;
			cnt_scnds := 0;
			seconds <= to_unsigned(0, seconds'length);
		elsif rising_edge(clk) then
			case state is 
				when inital => 
					if start_n = '0' and old_start_n = '1' then
						state <= update_cnt;
						update_cnt(cnt_clk, cnt_scnds);
					end if;
				when update_cnt =>
					if stop_n = '0' and old_stop_n = '1' then
						state <= stopped;
					else
						update_cnt(cnt_clk, cnt_scnds);
					end if;
				when stopped => 
					if start_n = '0' and old_start_n = '1' then
						state <= update_cnt;
						update_cnt(cnt_clk, cnt_scnds);
					elsif stop_n = '0' and old_stop_n = '1' then
						cnt_clk   := 0;
						cnt_scnds := 0;
						seconds <= to_unsigned(0, seconds'length);
						state <= inital;
					end if;
			end case;
			old_stop_n <= stop_n;
			old_start_n <= start_n;
			seconds <= to_unsigned(cnt_scnds, seconds'length);
		end if;
	end process;

end architecture;
