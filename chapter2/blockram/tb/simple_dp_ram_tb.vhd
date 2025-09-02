library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity simple_dp_ram_tb is
end entity;

architecture tb of simple_dp_ram_tb is
	constant CLK_PERIOD : time := 20 ns;  -- Clock period

	-- DUT generics
	constant ADDR_WIDTH_C : positive := 8;
	constant DATA_WIDTH_C : positive := 8;
	constant DEPTH_C      : natural  := 2 ** ADDR_WIDTH_C;

	-- DUT I/O
	signal clk     : std_ulogic := '0';
	signal res_n   : std_ulogic := '1';  -- ignored by DUT per assignment

	signal rd_addr : std_ulogic_vector(ADDR_WIDTH_C-1 downto 0) := (others => '0');
	signal rd_data : std_ulogic_vector(DATA_WIDTH_C-1 downto 0);

	signal wr_en   : std_ulogic := '0';
	signal wr_addr : std_ulogic_vector(ADDR_WIDTH_C-1 downto 0) := (others => '0');
	signal wr_data : std_ulogic_vector(DATA_WIDTH_C-1 downto 0) := (others => '0');

	--helper signals and variables
	signal stop : boolean := false;

	--file handles
	file fin : text open read_mode is "tb/debugdata_in.txt";
	file fout : text open write_mode is "debugdata_out.txt";

	
	signal data_read : std_logic_vector(DATA_WIDTH_C-1 downto 0);
begin
	-- instantiate uut
	dut : entity work.simple_dp_ram
    generic map (
      ADDR_WIDTH => ADDR_WIDTH_C,
      DATA_WIDTH => DATA_WIDTH_C
    )
    port map (
      clk     => clk,
      res_n   => res_n,
      rd_addr => rd_addr,
      rd_data => rd_data,
      wr_en   => wr_en,
      wr_addr => wr_addr,
      wr_data => wr_data
    );

	-- Clock generation process
	clk_gen : process is
	begin
		-- generate a 50MHz clock signal
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD/2;
			clk <= '1';
			wait for CLK_PERIOD/2;
		end loop;
		wait;
	end process;

	-- Stimulus process to handle file I/O and write to RAM
	stimulus : process
		-- Parsing
		variable line_variable : line;
		variable addr  : natural;
		variable colon : character := ':';
		variable data8 : std_logic_vector(DATA_WIDTH_C-1 downto 0);

		-- Data buffer
		variable bin   : std_ulogic_vector(DATA_WIDTH_C-1 downto 0);

		-- Track which addresses were actually written (so we don't dump unwritten ones)
		variable written : boolean_vector(0 to DEPTH_C-1);

		-- local helper: perform one write at next clock
		procedure write_ram(write_address : natural; write_data : std_ulogic_vector) is
		begin
			wr_en   <= '1';
			wr_addr <= std_ulogic_vector(to_unsigned(write_address, ADDR_WIDTH_C));
			wr_data <= write_data;
		end procedure;

		procedure read_ram(read_address : natural; signal read_data : out std_ulogic_vector) is
		begin
			wait until falling_edge(clk);
			rd_addr <= std_ulogic_vector(to_unsigned(read_address, ADDR_WIDTH_C));
			wait until falling_edge(clk);
			read_data <= rd_data;
		end procedure;
	begin
		stop <= false;
		res_n <= '0';
		wait for 10 ns;
		
		res_n <= '1';

		-- init
		for i in written'range loop
			written(i) := false;
		end loop;

		-- ===========================
		-- Load writes from input file
		-- ===========================
		while not endfile(fin) loop
			readline(fin, line_variable);
			read(line_variable, addr);          
			read(line_variable, colon);             -- ':'
			assert colon = ':' report "Format error: missing ':'" severity failure;

			bread(line_variable, data8);     
			
			write_ram(addr, data8);

			wait until falling_edge(clk);
		end loop;

		wr_en   <= '0';
		wait until rising_edge(clk);
		
		for i in 0 to DEPTH_C-1 loop
			read_ram(i, data_read);
			wait for CLK_PERIOD;
			-- build line
			if data_read /= "UUUUUUUU" then 
				write(line_variable, i);  -- decimal address
				write(line_variable, string'(": "));
				write(line_variable, data_read);                       

				writeline(fout, line_variable);                    -- flush the line to the file
			end if;
		end loop;


		report "simple_dp_ram TB finished";


		-- End simulation
		stop <= true;
		std.env.stop;
	end process;

end architecture;
