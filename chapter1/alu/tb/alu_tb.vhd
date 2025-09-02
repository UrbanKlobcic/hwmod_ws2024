library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use std.textio.all;

use work.math_pkg.all;
use work.alu_pkg.all;

entity alu_tb is
end entity;

architecture tb of alu_tb is

	constant DATA_WIDTH : positive := 32;

	signal op   : alu_op_t;
	signal a, b : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	signal r    : std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
	signal z    : std_ulogic := '0';
begin

	-- Instantiate your ALU here
	uut : entity work.alu
	generic map(
		DATA_WIDTH => DATA_WIDTH
	)
	port map(
		op => op,
		a => a,
		b => b,
		r => r,
		z => z
	);

	stimuli : process
	begin
		-- apply your stimulus here
		a <= std_ulogic_vector(to_signed(5, a'length));
		b <= std_ulogic_vector(to_signed(5, a'length));
		op <= ALU_SUB;
		wait for 1 ns;
		report "a = " & to_string(a) & LF & " b = " & to_string(b) & LF & "r = " & to_string(r) & " z = " & to_string(z) severity note;
		wait;
	end process;
end architecture;

