library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity generic_adder is
	generic (
		N : positive := 4
	);
	port (
		A    : in std_ulogic_vector(N-1 downto 0);
		B    : in std_ulogic_vector(N-1 downto 0);

		S    : out std_ulogic_vector(N-1 downto 0);
		Cout : out std_ulogic
	);

begin
  -- VHDL-2008 entity statement part: compile/elaboration-time check
  assert (N mod 4 = 0) report "generic_adder: N must be divisible by 4" severity failure;
end entity;



architecture beh of generic_adder is
	constant k : integer := N/4;
	signal c : std_ulogic_vector(k downto 0);
	signal sum_vector : std_ulogic_vector(N-1 downto 0);
begin
	
	/*
	print_dbg : process(all)
	begin
		report "A is " & to_string(A) & " and B is " & to_string(B) & " sum is " & to_string(s) & " and cout is " & to_string(cout);
	end process;
	*/

	c(0) <= '0';  
	gen_4_bit_adders : for i in 0 to k-1 generate
	begin
		uut : entity work.adder4
		port map(
			A => A(i*4+3 downto i*4),
			B => B(i*4+3 downto i*4), 
			Cin => c(i), 
			S => sum_vector(i*4+3 downto i*4), 
			Cout => c(i+1)
		);
	end generate;
	Cout <= c(k);
	S <= sum_vector;

	

end architecture;
