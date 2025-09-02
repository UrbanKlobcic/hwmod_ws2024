library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

use work.math_pkg.all;
use work.bin2dec_pkg.all;

entity bin2dec_tb is
end entity;

architecture tb of bin2dec_tb is
  constant DATA_WIDTH_C : integer := 8;

  -- digits = ceil(DATA_WIDTH_C * log10(2))
  function needed_digits(bits : natural) return natural is
    constant LOG10_2 : real := log(2.0)/log(10.0);
    variable d       : natural;
  begin
    if bits = 0 then return 1; end if;
    d := natural(integer(ceil(real(bits) * LOG10_2)));
    if d < 1 then d := 1; end if;
    return d;
  end function;

  constant DIGITS_C     : natural := needed_digits(DATA_WIDTH_C);
  constant BCD_WIDTH_C  : natural := 4 * DIGITS_C;

  signal bin_in  : std_ulogic_vector(DATA_WIDTH_C-1 downto 0);
  signal dec_out : integer;
  signal bcd_out : std_ulogic_vector(BCD_WIDTH_C-1 downto 0);
begin

  uut : entity work.bin2dec
  port map(
    bin_in  => bin_in,
    dec_out => dec_out,
    bcd_out => bcd_out
  );

  stimuli : process
  begin
    -- 0
    bin_in <= (others => '0');
    wait for 1 ns;
    report to_string(bin_in) & " -> dec=" & to_string(dec_out) & "  bcd=" & to_string(bcd_out);

    -- 5
    bin_in <= std_ulogic_vector(to_unsigned(5, bin_in'length));
    wait for 1 ns;
    report to_string(bin_in) & " -> dec=" & to_string(dec_out) & "  bcd=" & to_string(bcd_out);

    -- Example from spec: 219 = 1101_1011
    bin_in <= std_ulogic_vector(to_unsigned(219, bin_in'length));
    wait for 1 ns;
    report to_string(bin_in) & " -> dec=" & to_string(dec_out) & "  bcd=" & to_string(bcd_out);

    -- Max for 8-bit: 255
    bin_in <= (others => '1');
    wait for 1 ns;
    report to_string(bin_in) & " -> dec=" & to_string(dec_out) & "  bcd=" & to_string(bcd_out);

    wait;
  end process;
end architecture;