library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.math_pkg.all;

entity watch_tb is
end entity;

architecture tb of watch_tb is
	constant DIGITS : natural := 4;

	constant CLK_PERIOD : time := 20 ns;  -- Change as required
	signal clk, res_n : std_ulogic;

	signal start_n : std_ulogic;
	signal stop_n  : std_ulogic;
	signal seconds : unsigned(log2c(10**DIGITS)-1 downto 0);

	signal stop : boolean := false;
begin

	uut : entity work.stopwatch
	generic map(
		CLK_PERIOD => CLK_PERIOD,
		DIGITS => DIGITS
	)
	port map(
		clk => clk, 
		res_n => res_n,
		start_n => start_n,
		stop_n => stop_n,
		seconds => seconds
	);

	stimulus : process begin
		-- Add stimuli
		stop <= false;

		res_n <= '0';
		wait until rising_edge(clk);
		res_n <= '1';
		start_n <= '1';
		stop_n <= '1';
		wait until rising_edge(clk);

		start_n <= '0';
		wait until rising_edge(clk);
		start_n <= '1';

		wait until seconds = 2;

		stop_n <= '0';
		wait until rising_edge(clk);
		stop_n <= '1';
		wait for 4*CLK_PERIOD;

		wait until rising_edge(clk);
		start_n <= '0';
		wait until rising_edge(clk);
		start_n <= '1';

		wait until seconds = 4;

		stop_n <= '0';
		wait until rising_edge(clk);
		stop_n <= '1';
		wait for 4*CLK_PERIOD;

		wait until rising_edge(clk);
		stop_n <= '0';
		wait until rising_edge(clk);
		stop_n <= '1';
		wait for 4*CLK_PERIOD;

		wait until rising_edge(clk);
		start_n <= '0';
		wait until rising_edge(clk);
		start_n <= '1';

		wait until seconds = 2;

		stop <= true;
		wait;
	end process;

	clk_gen : process begin
		-- generate clock
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD/2;
			clk <= '1';
			wait for CLK_PERIOD/2;
		end loop;
		wait;
	end process;

end architecture;
