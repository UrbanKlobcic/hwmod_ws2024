
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity simplecalc is
	generic (
		DATA_WIDTH : natural := 8
	);
	port(
		clk    : in std_ulogic;
		res_n  : in std_ulogic;

		operand_data_in : in std_ulogic_vector(DATA_WIDTH-1 downto 0);
		store_operand1  : in std_ulogic;
		store_operand2  : in std_ulogic;

		sub : in std_ulogic;

		operand1 : out std_ulogic_vector(DATA_WIDTH-1 downto 0);
		operand2 : out std_ulogic_vector(DATA_WIDTH-1 downto 0);
		result   : out std_ulogic_vector(DATA_WIDTH-1 downto 0)
	);
end entity;

architecture arch of simplecalc is
	-- internal operand registers
	signal op1_reg, op2_reg : std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
	
	-- last sampled button states (to detect 1->0 transitions)
  	signal store1_last, store2_last : std_ulogic := '1';

	-- arithmetic in unsigned
  	signal op1_u, op2_u, res_u : unsigned(DATA_WIDTH-1 downto 0);
begin

	process (clk, res_n)
	begin
		if res_n = '0' then
			op1_reg <= (others => '0');
			op2_reg <= (others => '0');
			store1_last <= '1';
			store2_last <= '1';

		elsif rising_edge(clk) then
			if store_operand1 = '0' and store1_last = '1' then
				op1_reg <= operand_data_in;
			end if;
			if store_operand2 = '0' and store2_last = '1' then
				op2_reg <= operand_data_in;
			end if;
			store1_last <= store_operand1;
			store2_last <= store_operand2;
		end if;
	end process;

	op1_u <= unsigned(std_logic_vector(op1_reg));
  	op2_u <= unsigned(std_logic_vector(op2_reg));
	
	res_u <= (op1_u - op2_u) when (sub = '1') else (op1_u + op2_u);

	result <= std_ulogic_vector(std_logic_vector(res_u));
	
	operand1 <= op1_reg;
	operand2 <= op2_reg;
end architecture;
