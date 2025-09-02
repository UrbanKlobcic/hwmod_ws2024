library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_signal_generator is
	generic (
		COUNTER_WIDTH : integer := 8
	);
	port (
		clk        : in std_ulogic;
		res_n      : in std_ulogic;
		en         : in std_ulogic;
		value      : in std_ulogic_vector(COUNTER_WIDTH-1 downto 0);
		pwm_out    : out std_ulogic
	);
end entity;


architecture arch of pwm_signal_generator is
	signal cnt_reg : unsigned(COUNTER_WIDTH-1 downto 0) := to_unsigned(0, COUNTER_WIDTH);
begin
	-- TODO: Implement the PWM generator

	process(res_n, clk) 
		variable period_started : boolean := false;
	begin 
		if res_n = '0' then
			cnt_reg <= to_unsigned(0, COUNTER_WIDTH);
			period_started := false;
		elsif rising_edge(clk) then
			if cnt_reg = to_unsigned(0, COUNTER_WIDTH) and en = '1' then
				period_started := true;
			elsif cnt_reg = to_unsigned(0, COUNTER_WIDTH) and en = '0' then
				period_started := false;
			end if;

			if period_started then
				if cnt_reg >= unsigned(value) then
					pwm_out <= '1';
				elsif cnt_reg < unsigned(value) then
					pwm_out <= '0';
				end if;
				cnt_reg <= cnt_reg + 1;
			else
				pwm_out <= '0';
				cnt_reg <= to_unsigned(0, COUNTER_WIDTH);
			end if;
		end if;
	end process;

end architecture;
