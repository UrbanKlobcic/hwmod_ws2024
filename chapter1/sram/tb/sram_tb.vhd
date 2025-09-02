library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.MATH_REAL.ALL;

use work.sram_pkg.all;

entity sram_tb is
end entity;

architecture tb of sram_tb is
	signal A : addr_t;
	signal IO : word_t;
	signal CE_N, OE_N, WE_N, LB_N, UB_N : std_ulogic := '1';

	signal byteen : byteena_t;
	function max(x, y : time) return time is
	begin
		if x < y then
			return y;
		end if;
		return x;
	end function;
begin

	stimulus : process is
		procedure read(addr : integer; variable data : out word_t) is
		begin
			-- Implement your read procedure that reads from address "addr" and writes the read data into "data"
			A <= std_ulogic_vector(to_unsigned(addr, addr_t'length));
			LB_N <= '0';
			UB_N <= '0';

			wait for TAA;

			wait for (TRC-TAA)/2; -- safe as this is within the window were data is stable
			data := IO;
			wait for (TRC-TAA)/2;

		end procedure;

		procedure write(addr : integer; data : word_t; byteen : byteena_t := "11") is
		begin
			A <= std_ulogic_vector(to_unsigned(addr, addr_t'length));
			wait for TSA;
			CE_N <= '0';
			WE_N <= '0';
			LB_N <= not byteen(0);
			UB_N <= not byteen(1);
			wait for THZWE;
			IO <= data;
			if OE_N = '1' then
				wait for max(TSCE, TPWE1) - THZWE;
			else
				wait for max(TSCE, TPWE2) - THZWE;
			end if;
			CE_N <= '1';
			WE_N <= '1';
			LB_N <= '1';
			UB_N <= '1';
			wait for THD;
			IO <= (others => 'Z');
			wait for max(max(TLZWE, THZB), THZCE); -- wait for control signals to take effect

		end procedure;

		variable read_data_word_size : word_t;
		constant testdata : std_ulogic_vector := x"BADC0DEDC0DEBA5E";
		constant testdata0 : std_ulogic_vector := x"BADC10F2";
		variable read_data : std_ulogic_vector(testdata'range);
		
	begin
		-- Initialization
		A <= (others => '0');
		CE_N <= '1';
		WE_N <= '1';
		OE_N <= '1';
		IO <= (others => 'Z');
		-- This enables reading and writing of both bytes -> you can always keep this low
		LB_N <= '0';
		UB_N <= '0';
		wait for 20 ns;

		-- write 1 for OE_N=1 then read via read cycle 1
		OE_N <= '1';
		CE_N <= '1';
		wait for max(TLZWE, 4 ns); -- the datasheet state for write1 that it was tested with OE_N being set to high at least 4 ns before WE_N is changed -> let's also wait for this time for the OE_N=0 case to be on the safe side, although it might be too high
		-- write to and read from memory
		for i in 0 to testdata'high/16 loop
			write(i+16, testdata(16*i to 16*(i+1)-1));
		end loop;
		
		OE_N <= '0';
		CE_N <= '0';
		wait for max(TLZOE, TLZCE);
		for i in 0 to testdata'high/16 loop
			read(i+16, read_data(i*16 to i*16+15));
		end loop;
		report "data read " & to_hstring(read_data) severity note;

		wait;
	end process;

	dut : entity work.sram
	port map(
		A => A,
		IO => IO,
		CE_N => CE_N,
		OE_N => OE_N,
		WE_N => WE_N,
		LB_N => LB_N,
		UB_N => UB_N
	);
end architecture;
