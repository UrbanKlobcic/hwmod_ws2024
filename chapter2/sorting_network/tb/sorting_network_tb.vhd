library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sorting_network_pkg.all;

entity sorting_network_tb is
    constant DATA_WIDTH : natural := 16;
    constant CLK_PERIOD : time := 10 ns;

    signal clk : std_logic;
    signal res_n : std_logic;

    signal unsorted_data : std_ulogic_vector(DATA_WIDTH-1 downto 0);
    signal sorted_data : std_ulogic_vector(DATA_WIDTH-1 downto 0);

    signal start : std_ulogic := '0';
    signal done  : std_ulogic := '0';

    signal stop : boolean := false;
end entity;

architecture arch of sorting_network_tb is

begin

    uut : entity work.sorting_network
    generic map(
        DATA_WIDTH => DATA_WIDTH
	)
	port map(
		clk => clk,
		res_n => res_n,

		unsorted_data => unsorted_data,
		sorted_data   => sorted_data,

		start => start,
		done  => done
	);

    stimulus: process
    begin
        stop <= false;

        wait until rising_edge(clk);
        res_n <= '0';
        start <= '0';
        wait until rising_edge(clk);
        res_n <= '1';
        start <= '1';

        unsorted_data <= x"4251";

        wait until done = '1';

        report "Sorted array " & to_hstring(sorted_data) severity note;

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
