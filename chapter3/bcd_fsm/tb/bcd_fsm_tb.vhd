library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.util_pkg.all;

entity bcd_fsm_tb is
end entity;

architecture tb of bcd_fsm_tb is
	signal clk, res_n : std_ulogic := '0';
	signal input_data : std_ulogic_vector(15 downto 0);
	signal signed_mode : std_ulogic;
	signal hex_digit1000, hex_digit100, hex_digit10, hex_digit1, hex_sign: std_ulogic_vector(6 downto 0);

	constant CLK_PERIOD : time := 20 ns;
	signal stop : boolean := false;
begin

	dut : entity work.bcd_fsm
		port map (
			clk           => clk,
			res_n         => res_n,
			input_data    => input_data,
			signed_mode   => signed_mode,
			hex_digit1000 => hex_digit1000,
			hex_digit100  => hex_digit100,
			hex_digit10   => hex_digit10,
			hex_digit1    => hex_digit1,
			hex_sign      => hex_sign
		);

	clk_process : process
	begin
		-- TODO: Generate a clock signal
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD/2;
			clk <= '1';
			wait for CLK_PERIOD/2;
		end loop;
		wait;
	end process;

	stimulus_process : process
	begin
		-- TODO: Implement the test cases
		stop <= false;

		res_n <= '0';
		wait until rising_edge(clk);
		res_n <= '1';

		wait until rising_edge(clk);
		signed_mode <= '1';
		input_data <= std_ulogic_vector(to_signed(-999, input_data'length));

		--wait for CLK_PERIOD;
		wait until hex_digit1'event;

		report  "sign = " & to_string(hex_sign) &
				", d1000 = " & to_string(hex_digit1000) &
				", d100 = " & to_string(hex_digit100) &
				", d10 = " & to_string(hex_digit10) &
				", d1 = " & to_string(hex_digit1);

		stop <= true;
		wait;
	end process;

end architecture;
