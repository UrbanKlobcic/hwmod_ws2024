library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity simplecalc_tb is
end entity;

architecture bench of simplecalc_tb is
	constant DATA_WIDTH : natural := 8;
	signal clk    : std_ulogic := '1';
	signal res_n  : std_ulogic := '1';

	signal operand_data_in : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	signal store_operand1  : std_ulogic := '1';
	signal store_operand2  : std_ulogic := '1';

	signal sub : std_ulogic;

	signal operand1 : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	signal operand2 : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	signal result   : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	
	signal stop : boolean := false;
	constant CLK_PERIOD : time := 10 ns;
begin

	-- Instantiate the unit under test
	uut : entity work.simplecalc
	generic map(
		DATA_WIDTH => DATA_WIDTH
	)
	port map(
		clk   => clk,
		res_n => res_n,

		operand_data_in => operand_data_in,
		store_operand1 => store_operand1,
		store_operand2 => store_operand2,

		sub => sub,

		operand1 => operand1,
		operand2 => operand2,
		result  => result
	);
	

	-- Stimulus process
	stimulus: process
		procedure write_operand(constant operand_data : integer; 
								signal store_operand : out std_ulogic;
								signal dont_store_operand : out std_ulogic
								) is
		begin 
			operand_data_in <= std_ulogic_vector(to_unsigned(operand_data, DATA_WIDTH));
			wait until falling_edge(clk);
			store_operand <= '0'; 
			report "data in " & to_string(to_integer(unsigned(operand_data_in)));
			dont_store_operand <= '1'; 
			wait until rising_edge(clk);
			store_operand <= '1';
		end procedure;

		procedure check_results(constant a : integer;
								constant b : integer
								) is
		begin
			sub <= '0';
			wait until rising_edge(clk); 
			report "Sum = " & to_string(to_integer(unsigned(result)));
			assert a+b = to_integer(signed(result)) report "Test " & to_string(a) & "+" & to_string(b) & " failed" severity error;
			sub <= '1';
			wait until rising_edge(clk); 
			report "Difference = " & to_string(to_integer(unsigned(result)));
			assert a-b = to_integer(signed(result)) report "Test " & to_string(a) & "-" & to_string(b) & " failed" severity error;
		end procedure;

		variable a : integer;
		variable b : integer;
	begin
		report "simulation start";
		stop <= false;

		-- Reset (async active-low)
		res_n <= '0';
		store_operand1 <= '1';
		store_operand2 <= '1';
		wait until rising_edge(clk);
		res_n <= '1';
		wait until rising_edge(clk);

		-------------------------------------------------------------------------
		-- Test 1: 5 ± 7 
		-------------------------------------------------------------------------
		a := 5;
		b := 7;
		write_operand(a, store_operand1, store_operand2);
		write_operand(b, store_operand2, store_operand1);
		check_results(a,b);

		-------------------------------------------------------------------------
		-- Test 2: 123 ± 7 
		-------------------------------------------------------------------------
		a := 123;
		b := 7;
		write_operand(a, store_operand1, store_operand2);
		write_operand(b, store_operand2, store_operand1);
		check_results(a,b);

		-------------------------------------------------------------------------
		-- Test 3: 5 ± 10 
		-------------------------------------------------------------------------
		a := 5;
		b := 10;
		write_operand(a, store_operand1, store_operand2);
		write_operand(b, store_operand2, store_operand1);
		check_results(a,b);

		-------------------------------------------------------------------------
		-- Test 4: 1 ± 1
		-------------------------------------------------------------------------
		a := 1;
		b := 1;
		write_operand(a, store_operand1, store_operand2);
		write_operand(b, store_operand2, store_operand1);
		check_results(a,b);
		report "simulation end";
		-- End simulation
		stop <= true;
		wait;
	end process;

	
	clk_gen : process
	begin
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD/2;
			clk <= '1';
			wait for CLK_PERIOD/2;
		end loop;
		wait;
	end process;
	
end architecture;

