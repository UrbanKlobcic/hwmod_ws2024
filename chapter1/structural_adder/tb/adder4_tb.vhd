library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.adder4_pkg.all;

entity adder4_tb is
end entity;

architecture tb of adder4_tb is
	-- You might want to add some signals
	signal a : std_ulogic_vector(3 downto 0);
	signal b : std_ulogic_vector(3 downto 0);
	signal sum : std_ulogic_vector(3 downto 0);
	signal cin : std_ulogic := '0';
	signal cout : std_ulogic;
begin

	-- Instantiate the unit under test (adder4)
	uut : entity work.adder4
	port map(
		A => a,
		B => b, 
		S => sum,
		Cin => cin,
		Cout => cout
	);

	-- Stimulus process
	stimulus: process
		-- implement this procedure!
		procedure test_values(value_a, value_b, value_cin : integer) is
		begin
			a <= std_ulogic_vector(to_unsigned(value_a, a'length));
		    b <= std_ulogic_vector(to_unsigned(value_b, b'length));
			if value_cin = 0 then cin <= '0'; else cin <= '1'; end if;

			-- allow signals/UUT to settle
			wait for 1 ns;

			report 	"cin=" & std_ulogic'image(cout) &
					" a=" & to_hstring(std_logic_vector(a)) &
					" b=" & to_hstring(std_logic_vector(b)) &
					" sum=" & to_hstring(std_logic_vector(sum)) &
					" cout=" & std_ulogic'image(cout);

			-- assert that Sum is correct
			assert unsigned(sum) = unsigned(a) + unsigned(b) + to_integer(unsigned'(0 => cin))
				report "FAIL! Expected " & integer'image(to_integer(unsigned(a)+unsigned(b)+to_integer(unsigned'(0 => cin))))
				severity error;
			-- assert Cout is correct
			
		end procedure;
	begin
		report "simulation start";
		
		-- Apply test stimuli
		for i in 0 to ((2 ** a'length) - 1) loop
			for j in 0 to ((2 ** b'length) - 1) loop
				if i mod 2 = 0 then 
					test_values(i,j,1);
				else
					test_values(i,j,0);
				end if;
			end loop;
		end loop;

		report "simulation end";
		-- End simulation
		wait;
	end process;
end architecture;

