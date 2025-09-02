library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pwm_signal_generator_tb is
end entity;

architecture tb of pwm_signal_generator_tb is
	constant COUNTER_WIDTH : integer := 8; -- Define the counter width
	signal clk, res_n, en : std_ulogic := '0';
	signal value : std_ulogic_vector(COUNTER_WIDTH-1 downto 0) := (others=>'0');
	signal pwm_out : std_ulogic;

	constant CLK_FREQ_HZ : integer := 1_000_000;      -- 1 MHz
  	constant CLK_PERIOD : time := 1 sec / CLK_FREQ_HZ; -- 1 us

	constant PERIOD_CYCLES : natural := 2**COUNTER_WIDTH;  -- 256 cycles
  	constant PERIOD_TIME : time := PERIOD_CYCLES * CLK_PERIOD;

	-- Small time tolerance for comparisons (use exact match if you prefer)
  	constant TOL   : time := 0 ns;

	signal stop : boolean := false;
begin

	dut : entity work.pwm_signal_generator
		generic map (
			COUNTER_WIDTH => COUNTER_WIDTH
		)
		port map (
			clk     => clk,
			res_n   => res_n,
			en      => en,
			value   => value,
			pwm_out => pwm_out
		);

	clk_process : process
	begin
		-- TODO: Generate a 1 MHz clock signal
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD/2;
			clk <= '1';
			wait for CLK_PERIOD/2;
		end loop;
		wait;
	end process;

	stimulus_process : process
		procedure check_pwm_signal(signal pwm : in std_ulogic;
								   expected_low  : in time;
    							   expected_high : in time;
								   testname : in string) is
			variable t_rise1, t_fall, t_rise2 : time;
    		variable high_meas, low_meas      : time;
		begin
			-- TODO: Implement this procedure
			-- Align to a clean period boundary (rising edge of PWM)
			wait until rising_edge(pwm);
			t_rise1 := now;

			-- Measure HIGH duration
			wait until falling_edge(pwm);
			t_fall   := now;
			high_meas := t_fall - t_rise1;

			-- Measure LOW duration
			wait until rising_edge(pwm);
			t_rise2  := now;
			low_meas := t_rise2 - t_fall;

			-- Check against expected
			assert (high_meas >= expected_high - TOL) and (high_meas <= expected_high + TOL)
			report testname & ": high time mismatch. expected=" &
					integer'image(integer(expected_high / 1 ns)) & " ns, got=" &
					integer'image(integer(high_meas / 1 ns)) & " ns"
			severity error;

			assert (low_meas >= expected_low - TOL) and (low_meas <= expected_low + TOL)
			report testname & ": low time mismatch. expected=" &
					integer'image(integer(expected_low / 1 ns)) & " ns, got=" &
					integer'image(integer(low_meas / 1 ns)) & " ns"
			severity error;

			-- Optional: also verify full period
			assert (high_meas + low_meas >= PERIOD_TIME - TOL) and
				(high_meas + low_meas <= PERIOD_TIME + TOL)
			report testname & ": period mismatch."
			severity error;
		end procedure;

		variable hi_t, lo_t : time;
	begin
		-- TODO: Implement the test cases
		stop <= false;

		-- Reset
		res_n <= '0'; en <= '0'; value <= (others => '0');
		wait for 3*CLK_PERIOD;
		res_n <= '1';
		wait until rising_edge(clk);

		-- Enable the PWM
		en <= '1';
		wait until rising_edge(clk);
		
		-- Sweep value = 1 .. 255
		for v in 1 to PERIOD_CYCLES - 1 loop
			value <= std_ulogic_vector(to_unsigned(v, value'length));

			res_n <= '0';
			wait for 3*CLK_PERIOD;
			res_n <= '1';
			wait until rising_edge(clk);

			-- Start measurement at the next PWM rising edge (start of a new period)
			-- Expected high = v cycles, low = (256 - v) cycles
			lo_t := v * CLK_PERIOD;
			hi_t := (PERIOD_CYCLES - v) * CLK_PERIOD;

			check_pwm_signal(pwm_out, lo_t, hi_t, "value=" & integer'image(v));
		end loop;
		
		value <= std_ulogic_vector(to_unsigned(128, value'length)); -- 50% duty
		wait until rising_edge(pwm_out); -- start of period
		wait for 10*CLK_PERIOD;          -- somewhere inside the period
		en <= '0';                        -- disable in the middle
		wait until falling_edge(pwm_out);  

		wait for PERIOD_CYCLES*CLK_PERIOD; 

		report "PWM testbench completed OK";

		stop <= true;
		wait;
	end process;

end architecture;
