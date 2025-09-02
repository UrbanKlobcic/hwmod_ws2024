library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.math_pkg.all;
use work.alu_pkg.all;

entity alu is
	generic (
		DATA_WIDTH : positive := 32
	);
	port (
		op   : in  alu_op_t;
		a, b : in  std_ulogic_vector(DATA_WIDTH-1 downto 0);
		r    : out std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
		z    : out std_ulogic := '0'
	);
end entity;

-- put your architecture here

architecture arch of alu is 
begin

	process(all) is 
	begin 
		case op is
			when ALU_NOP =>
				-- sequential statementsno,
				r <= b;	
				z <= '-';	
			when ALU_SLT =>
				if signed(a) < signed(b) then 
					r <= (others => '1');
				else 
					r <= (others => '0');
				end if;
				z <= not r(0);
			when ALU_SLTU =>
				if unsigned(a) < unsigned(b) then 
					r <= (others => '1');
				else 
					r <= (others => '0');
				end if;
				z <= not r(0);
			when ALU_SLL =>
				r <= std_ulogic_vector(shift_left(unsigned(a), to_integer(unsigned(b(log2c(DATA_WIDTH)-1 downto 0)))));
				z <= '-';	
			when ALU_SRL =>
				r <= std_ulogic_vector(shift_right(unsigned(a), to_integer(unsigned(b(log2c(DATA_WIDTH)-1 downto 0)))));
				z <= '-';	
			when ALU_SRA =>
				r <= std_ulogic_vector(shift_right(signed(a), to_integer(unsigned(b(log2c(DATA_WIDTH)-1 downto 0)))));
				z <= '-';
			when ALU_ADD =>
				r <= std_ulogic_vector(signed(a) + signed(b));
				z <= '-';
			when ALU_SUB =>
				r <= std_ulogic_vector(signed(a) - signed(b));
				z <= '1' when a = b else '0';
			when ALU_AND =>
				r <= a and b;
				z <= '-';
			when ALU_OR =>
				r <= a or b;
				z <= '-';
			when ALU_XOR => 
				r <= a xor b;
				z <= '-';
			when others =>
				-- sequential statements
				report "Wrong operation!" severity error;
			end case;
	end process;

end architecture;