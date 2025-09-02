library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.util_pkg.all;

entity bcd_fsm is
	port(
		clk         : in std_ulogic;
		res_n       : in std_ulogic;

		input_data  : in std_ulogic_vector(15 downto 0);
		signed_mode : in std_ulogic;

		hex_digit1     : out std_ulogic_vector(6 downto 0);
		hex_digit10    : out std_ulogic_vector(6 downto 0);
		hex_digit100   : out std_ulogic_vector(6 downto 0);
		hex_digit1000  : out std_ulogic_vector(6 downto 0);
		hex_sign       : out std_ulogic_vector(6 downto 0)
	);
end entity;

architecture beh of bcd_fsm is
	-- TODO: Declare an fsm state enum type
	type fsm_state_t is (IDLE, LOAD, THOU, HUND, TEN, ONE, DONE);
	-- TODO: Declare a state register record type
	type fsm_state_reg_t is record
		state  : fsm_state_t;
		data   : std_ulogic_vector(15 downto 0);
		d1     : std_ulogic_vector(3 downto 0);
		d10    : std_ulogic_vector(3 downto 0);
		d100   : std_ulogic_vector(3 downto 0);
		d1000  : std_ulogic_vector(3 downto 0);
		num_sub : integer;
	end record;
	constant STATE_REG_NULL : fsm_state_reg_t := (
								state => IDLE, 
								data => (others => '0'),
								d1 => (others => '0'),
								d10 => (others => '0'),
								d100 => (others => '0'),
								d1000 => (others => '0'),
								num_sub => 0
								);
	signal s, s_nxt : fsm_state_reg_t;

	type digit_reg_t is record
		d1     : std_ulogic_vector(6 downto 0);
		d10    : std_ulogic_vector(6 downto 0);
		d100   : std_ulogic_vector(6 downto 0);
		d1000  : std_ulogic_vector(6 downto 0);
		dsigned : std_ulogic_vector(6 downto 0);
	end record;
	signal digits_reg : digit_reg_t := (
		d1 =>    (others => '0'),
		d10 =>   (others => '0'),
		d100 =>  (others => '0'),
		d1000 => (others => '0'), 
		dsigned => (others => '0')
	);
	signal sign_reg : std_ulogic;
	signal actual_sign_reg : std_ulogic := '0'; -- 0 is for positive and 1 is for negative
begin

	hex_digit1 <= digits_reg.d1;
	hex_digit10 <= digits_reg.d10;
	hex_digit100 <= digits_reg.d100;
	hex_digit1000 <= digits_reg.d1000;
	hex_sign <= digits_reg.dsigned;

	sync : process(clk, res_n)
	begin
		-- TODO: Implement state register
		if res_n = '0' then 
			s <= STATE_REG_NULL;
		elsif rising_edge(clk) then
			s <= s_nxt;
		end if;
	end process;
	
	comb : process(all)
		procedure calculate_digit(  digit_size : integer;
									sign_reg : std_ulogic;
									signal data_old : in std_ulogic_vector(15 downto 0);
									signal data_new : out std_ulogic_vector(15 downto 0);
									signal new_digit : out std_ulogic_vector(3 downto 0);
									signal old_num_sub : in integer;
									signal new_num_sub : out integer;
									signal new_state : out fsm_state_t
									) is
    	begin
			if sign_reg = '1' then
				if signed(data_old) >= digit_size then -- if s.data >= 1000
					data_new <= std_ulogic_vector((signed(data_old) - to_signed(digit_size, 16)));
					new_num_sub <= old_num_sub + 1;
				elsif signed(data_old) <= -digit_size then -- if s.data <= -1000
					data_new <= std_ulogic_vector((signed(data_old) + to_signed(digit_size, 16)));
					new_num_sub <= old_num_sub + 1;
				else
					new_digit <= std_ulogic_vector(to_unsigned(old_num_sub, new_digit'length));
					new_num_sub <= 0;
					case digit_size is 
						when 1000 => 
							new_state <= HUND;
						when 100 => 
							new_state <= TEN;
						when 10 => 
							new_state <= ONE;
						when 1 => 
							new_state <= DONE;
						when others => 
							new_state <= IDLE;
					end case;
				end if;
			else
				if unsigned(data_old) >= digit_size then 
					data_new <= std_ulogic_vector((unsigned(data_old) - to_unsigned(digit_size, 16)));
					new_num_sub <= old_num_sub + 1;
				else
					new_digit <= std_ulogic_vector(to_unsigned(old_num_sub, new_digit'length));
					new_num_sub <= 0;
					case digit_size is 
						when 1000 => 
							new_state <= HUND;
						when 100 => 
							new_state <= TEN;
						when 10 => 
							new_state <= ONE;
						when 1 => 
							new_state <= DONE;
						when others => 
							new_state <= IDLE;
					end case;
				end if;
			end if;
		end procedure;

		procedure check_for_sign(signal actual_sign : out std_ulogic; 
								signal input_data : in std_ulogic_vector(15 downto 0);
								signal signed_mode : in std_ulogic) is 
		begin
			if signed(input_data) < 0 and signed_mode = '1' then
				actual_sign <= '1';
			else
				actual_sign <= '0';
			end if;
		end procedure;
	begin
		-- TODO: Implement combinational logic
		s_nxt <= s;

		case s.state is
			when IDLE =>
				s_nxt <= STATE_REG_NULL;
				if input_data'event or signed_mode'event then
					s_nxt.state <= LOAD;
				end if;
			when LOAD =>
				sign_reg <= signed_mode;
				s_nxt.data <= input_data;
				check_for_sign(actual_sign_reg, input_data, signed_mode);
				if signed(input_data) >= 10000 or signed(input_data) <= -10000 then
					if actual_sign_reg = '1' then
						digits_reg.d1000 <= SSD_CHAR_DASH;
					else 
						digits_reg.d1000 <= SSD_CHAR_OFF;
					end if;
					digits_reg.d100 <= SSD_CHAR_O;
					digits_reg.d10 <= SSD_CHAR_F;
					digits_reg.d1 <= SSD_CHAR_L;
					s_nxt.state <= IDLE;
				else
					s_nxt.state <= THOU;
				end if;
			when THOU =>
				calculate_digit(1000, actual_sign_reg, s.data, s_nxt.data, s_nxt.d1000, s.num_sub, s_nxt.num_sub, s_nxt.state);
			when HUND =>
				calculate_digit(100, actual_sign_reg, s.data, s_nxt.data, s_nxt.d100, s.num_sub, s_nxt.num_sub, s_nxt.state);
			when TEN =>
				calculate_digit(10, actual_sign_reg, s.data, s_nxt.data, s_nxt.d10, s.num_sub, s_nxt.num_sub, s_nxt.state);
			when ONE =>
				calculate_digit(1, actual_sign_reg, s.data, s_nxt.data, s_nxt.d1, s.num_sub, s_nxt.num_sub, s_nxt.state);
			when DONE =>
				digits_reg.d1 <= to_segs(s.d1);
				digits_reg.d10 <= to_segs(s.d10);
				digits_reg.d100 <= to_segs(s.d100);
				digits_reg.d1000 <= to_segs(s.d1000);
				if sign_reg = '1' then 
					digits_reg.dsigned <= SSD_CHAR_DASH;
				else
					digits_reg.dsigned <= SSD_CHAR_OFF;
				end if;
				s_nxt.state <= IDLE;
			when others => 
				s_nxt <= STATE_REG_NULL;
		end case;
	end process;

end architecture;


/*
case s.state is
			when IDLE =>
				s_nxt <= STATE_REG_NULL;
				if input_data'event or signed_mode'event then
					s_nxt.state <= LOAD;
				end if;
			when LOAD =>
				sign_reg <= signed_mode;
				s_nxt.data <= input_data;
				check_for_sign(actual_sign_reg, input_data, signed_mode);
				if signed(input_data) >= 10000 or signed(input_data) <= -10000 then
					if actual_sign_reg = '1' then
						digits_reg.d1 <= SSD_CHAR_DASH;
					else 
						digits_reg.d1 <= SSD_CHAR_OFF;
					end if;
					digits_reg.d10 <= "O";
					digits_reg.d100 <= "F";
					digits_reg.d1000 <= "L";
					s_nxt.state <= IDLE;
				else
					s_nxt.state <= THOU;
				end if;
			when THOU =>
				if unsigned(s.data) >= 1000 then 
					s_nxt.data <= std_ulogic_vector((unsigned(s.data) - 1000));
					s_nxt.num_sub <= s.num_sub + 1;
				else
					s_nxt.d1000 <= std_ulogic_vector(to_unsigned(s.num_sub, s.d1000'length));
					s_nxt.num_sub <= 0;
					s_nxt.state <= HUND;
				end if;
			when HUND =>
				if unsigned(s.data) >= 100 then 
					s_nxt.data <= std_ulogic_vector(unsigned(s.data) - 100);
					s_nxt.num_sub <= s.num_sub + 1;
				else
					s_nxt.d100 <= std_ulogic_vector(to_unsigned(s.num_sub, s.d100'length));
					s_nxt.num_sub <= 0;
					s_nxt.state <= TEN;
				end if;
			when TEN =>
				if unsigned(s.data) >= 10 then 
					s_nxt.data <= std_ulogic_vector(unsigned(s.data) - 10);
					s_nxt.num_sub <= s.num_sub + 1;
				else
					s_nxt.d10 <= std_ulogic_vector(to_unsigned(s.num_sub, s.d10'length));
					s_nxt.num_sub <= 0;
					s_nxt.state <= ONE;
				end if;
			when ONE =>
				if unsigned(s.data) >= 1 then 
					s_nxt.data <= std_ulogic_vector(unsigned(s.data) - 1);
					s_nxt.num_sub <= s.num_sub + 1;
				else
					s_nxt.d1 <= std_ulogic_vector(to_unsigned(s.num_sub, s.d1'length));
					s_nxt.num_sub <= 0;
					s_nxt.state <= DONE;
				end if;
			when DONE =>
				digits_reg.d1 <= to_segs(s.d1);
				digits_reg.d10 <= to_segs(s.d10);
				digits_reg.d100 <= to_segs(s.d100);
				digits_reg.d1000 <= to_segs(s.d1000);
				if sign_reg = '1' then 
					digits_reg.dsigned <= SSD_CHAR_DASH;
				else
					digits_reg.dsigned <= SSD_CHAR_OFF;
				end if;
				s_nxt.state <= IDLE;
			when others => 
				s_nxt <= STATE_REG_NULL;
		end case;
*/