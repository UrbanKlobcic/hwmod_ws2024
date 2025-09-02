library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.math_pkg.all;

entity running_light is
	generic (
		STEP_TIME  : time := 1 sec
	);
	port (
		clk      : in std_ulogic;
		res_n    : in std_ulogic;
		leds     : out std_ulogic_vector
	);
end entity;

architecture arch of running_light is

	--declaration of the states
	type state_t is (S_1, S_2, S_3, S_4, S_5, S_6, S_7, S_8);
	signal state, next_state : state_t := S_1;

	constant CLK_FREQ : integer := 50_000_000;
	constant CLK_PERIOD : time := 1 sec / CLK_FREQ;
	 constant STEP_TICKS : natural := integer(STEP_TIME / CLK_PERIOD);    -- cycles per step

	-- Moore-style output register (optional: register y for stability)
	signal led_output_reg : std_ulogic_vector(leds'range) := (others => '0');
	signal cnt_clk        : natural;
begin

	-- drive the port
  	leds <= led_output_reg;

	--sequential part, state register
	sync : process(clk, res_n) is
	begin
		if res_n = '0' then
			--reset values
			state   <= S_1;
      		cnt_clk <= 0;
		elsif rising_edge(clk) then
			if cnt_clk = STEP_TICKS - 1 then
				state <= next_state;    -- commit transition at tick
				cnt_clk <= 0;
			else
				cnt_clk <= cnt_clk + 1;   -- keep counting
			end if;
		end if;
	end process;

	--comninatorial => outputs + next-state
	comb : process(all) is
	begin
		--default next state is the current state
		next_state <= state;  -- default stay
    	led_output_reg <= (others => '0'); -- Moore output default

		case state is
			when S_1 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 0));
				next_state <= S_2; 
			when S_2 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 1));
				next_state <= S_3; 
			when S_3 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 2));
				next_state <= S_4; 
			when S_4 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 3));
				next_state <= S_5; 
			when S_5 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 4));
				next_state <= S_6; 
			when S_6 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 5));
				next_state <= S_7; 
			when S_7 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 6));
				next_state <= S_8; 
			when S_8 =>
				led_output_reg <= std_logic_vector(shift_left(to_unsigned(1, leds'length), 7));
				next_state <= S_1; 
			when others => 
				next_state <= S_1;	

		end case;
	end process;
end architecture;

