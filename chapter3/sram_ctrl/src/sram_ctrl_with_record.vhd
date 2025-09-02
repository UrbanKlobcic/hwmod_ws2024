library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.math_pkg.all;
use work.sram_ctrl_pkg.all;

entity sram_ctrl is
	port (
		clk   : in  std_ulogic;
		res_n : in std_ulogic;

		rd       : in std_ulogic;
		wr       : in std_ulogic;
		busy     : out std_ulogic;
		rd_valid : out std_ulogic;

		addr        : in byte_addr_t;
		access_mode : in sram_access_mode_t;
		wr_data     : in uword_t;
		rd_data     : out uword_t;

		-- external interface to SRAM
		sram_dq   : inout word_t;
		sram_addr : out word_addr_t;
		sram_ub_n : out std_logic;
		sram_lb_n : out std_logic;
		sram_we_n : out std_logic;
		sram_ce_n : out std_logic;
		sram_oe_n : out std_logic
	);
end entity;

architecture arch of sram_ctrl is
	-- TODO: Add required types and signals
	type fsm_state_t is (IDLE, READ_INIT, READ_COMPLETE, WRITE_INIT, WRITE);
	type fsm_state_reg_t is record
		state : fsm_state_t;
		rd : std_ulogic;
		wr : std_ulogic;
		addr : word_addr_t;
		access_mode : sram_access_mode_t;
		clk_cycle : natural;
	end record;
	constant STATE_REG_NULL : fsm_state_reg_t := (
													state => IDLE, 
													rd => '0',
													wr => '0', 
													addr => (others => 'Z'),
													access_mode => WORD,
													clk_cycle => 0
													);
	signal s, s_nxt : fsm_state_reg_t;

	signal rd_data_reg : word_t := (others => 'Z');
	signal wr_data_reg : word_t := (others => 'Z');
	signal addr_reg : word_addr_t := (others => 'Z');

	procedure set_high_impedance(signal data_lines : inout word_t) is
	begin
		data_lines <= (others => 'Z');
	end procedure;
begin

	rd_data <= uword_t(rd_data_reg);
	sram_addr <= addr_reg(19 downto 0);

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
	begin
		-- TODO: Implement output and next-state logic
		s_nxt <= s;
		busy <= '0';
		rd_valid <= '0';
		addr_reg <= (others => 'Z');
		set_high_impedance(sram_dq);
		sram_ub_n <= '1';
		sram_lb_n <= '1';
		sram_we_n <= '1';
		sram_ce_n <= '1';
		sram_oe_n <= '1';

		--if s.access_mode = WORD then 
		--	wr_data_reg <= wr_data;
		--elsif s.access_mode = BYTE then
		--	
		--end if;
		

		case s.state is
			when IDLE =>
				s_nxt <= STATE_REG_NULL;
				sram_addr <= (others => 'Z');
				sram_dq <= (others => 'Z');
				wr_data_reg <= (others => 'Z');
				if rd = '1' then
					s_nxt.rd <= '1';
					s_nxt.addr <= word_addr_t(addr);
					s_nxt.access_mode <= access_mode;
					s_nxt.state <= READ_INIT;
					busy <= '1';
				elsif wr = '1' then
					s_nxt.wr <= '1';
					s_nxt.addr <= addr;
					s_nxt.access_mode <= access_mode;
					wr_data_reg <= wr_data;
					s_nxt.state <= WRITE_INIT;
					busy <= '1';
					sram_oe_n <= '0';
					sram_ce_n <= '0';
				end if;

			when READ_INIT =>
				addr_reg <= word_addr_t(s.addr(19 downto 0));
				sram_ub_n <= '0';
				sram_lb_n <= '0';
				busy <= '1';
				sram_oe_n <= '0';
				sram_ce_n <= '0';
				s_nxt.state <= READ_COMPLETE;

			when READ_COMPLETE =>
				addr_reg <= word_addr_t(s.addr(19 downto 0));
				rd_data_reg <= sram_dq;
				rd_valid <= '1';
				sram_oe_n <= '0';
				sram_ce_n <= '0';
				sram_ub_n <= '0';
				sram_lb_n <= '0';
				busy <= '1';
				s_nxt.state <= IDLE;

			when WRITE_INIT =>
				busy <= '1';
				addr_reg <= word_addr_t(s.addr(19 downto 0));
				sram_oe_n <= '0';
				sram_ce_n <= '0';
				sram_ub_n <= '0';
				sram_lb_n <= '0';
				sram_we_n <= '0';
				sram_dq <= wr_data_reg;
				s_nxt.state <= WRITE;

			when WRITE =>
				addr_reg <= word_addr_t(s.addr(19 downto 0));
				sram_oe_n <= '0';
				sram_ce_n <= '0';
				sram_ub_n <= '0';
				sram_lb_n <= '0';
				sram_we_n <= '0';
				busy <= '1';
				if s.clk_cycle < 2 then
					s_nxt.state <= WRITE;
					s_nxt.clk_cycle <= s.clk_cycle + 1;
					sram_dq <= wr_data_reg;
				else
					s_nxt.state <= IDLE;
				end if;

			when others =>

		end case;
	end process;

end architecture;




