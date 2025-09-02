library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generic_adder_tb is
	generic (
		TESTMODE : string := "fibonacci"
	);
end entity;

architecture bench of generic_adder_tb is
begin
	test_mode : if TESTMODE = "exhaustive" generate 
		constant N : integer := 8;
		signal a : std_ulogic_vector(N-1 downto 0);
		signal b : std_ulogic_vector(N-1 downto 0);
		signal s : std_ulogic_vector(N-1 downto 0);
		signal cout : std_ulogic;
	begin 
		uut : entity work.generic_adder
		generic map(
			N => N
		)
		port map(
			A => a,
			B => b,
			S => s,
			Cout => cout  
		);

		stimulus : process
			variable exp : unsigned(N downto 0);
		begin 
			for i in 0 to (2**a'length-1) loop
				for j in 0 to (2**b'length-1) loop
					a <= std_ulogic_vector(to_unsigned(i, a'length));
					b <= std_ulogic_vector(to_unsigned(j, b'length));
					wait for 10 ns;

					exp := to_unsigned(i, N+1) + to_unsigned(j, N+1);

					assert s = std_ulogic_vector(exp(N-1 downto 0)) report "Sum is not correct, for A = " & integer'image(i) & ", B=" & integer'image(j) severity error;
					assert Cout = std_ulogic(exp(N)) report "Cout mismatch for A=" & integer'image(i) & ", B=" & integer'image(j) severity error;
					--report "a = " & to_string(to_integer(unsigned(a))) & " and b = " & to_string(to_integer(unsigned(b))) & "Sum is " & to_string(to_integer(unsigned(s))) & " and cout is " & to_string(cout);
				end loop;
			end loop;
		
			wait;
		end process;

	elsif TESTMODE = "fibonacci" generate 
		constant N : integer := 32;
		signal a : std_ulogic_vector(N-1 downto 0);
		signal b : std_ulogic_vector(N-1 downto 0);
		signal s : std_ulogic_vector(N-1 downto 0);
		signal cout : std_ulogic;
 
	begin

		uut : entity work.generic_adder
		generic map(
			N => N
		)
		port map(
			A => a,
			B => b,
			S => s,
			Cout => cout  
		);

		stimulus : process
			variable f_n_2 : unsigned(N-1 downto 0);
			variable f_n_1 : unsigned(N-1 downto 0);
			variable f_n : unsigned(N downto 0);
		begin
			f_n_2 := (others => '0');
  			f_n_1 := (others => '0');  f_n_1(0) := '1';
			while cout /= '1' loop
				a <= std_ulogic_vector(std_logic_vector(f_n_2));
				b <= std_ulogic_vector(std_logic_vector(f_n_1));

				wait for 10 ns;

				f_n_2 := f_n_1;
				f_n_1 := unsigned(std_ulogic_vector(s));

				report "F_n is " & integer'image(to_integer(unsigned(std_ulogic_vector(s)))) & " and cout is " & to_string(cout);				
			end loop;
			wait;
		end process;

	end generate;

	
end architecture;

