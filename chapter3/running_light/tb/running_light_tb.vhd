library ieee;
use ieee.std_logic_1164.all;

entity running_light_tb is
end entity;

architecture arch of running_light_tb is
	constant LEDS_WIDTH : integer := 8;
	constant CLK_PERIOD : time := 20 ns;
	signal clk, res_n : std_ulogic;
	signal leds : std_ulogic_vector(LEDS_WIDTH-1 downto 0);

	signal stop : boolean := false;
begin


	uut : entity work.running_light
	generic map (
		STEP_TIME => 100 ns
	)
	port map (
		clk => clk,
		res_n => res_n,
		leds => leds
	);

	clk_gen : process is
	begin
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD/2; 
			clk <= '1';
			wait for CLK_PERIOD/2; 
		end loop;
		wait;
	end process;

	stim : process begin
		stop <= false;
		res_n <= '0';
		
		report "Test begin";
		wait until rising_edge(clk);
		res_n <= '1';
		wait until rising_edge(clk);

		wait until leds(7) = '1';

		wait until leds(1) = '1';

		report "Test done";
		stop <= true;
		wait;
	end process;

end architecture;

