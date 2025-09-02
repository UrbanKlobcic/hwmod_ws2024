library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.math_pkg.all;
use ieee.math_real.all;
use work.bin2dec_pkg.all;

entity bin2dec is
    port (
        bin_in   : in  std_ulogic_vector;
        dec_out  : out integer;
        bcd_out  : out std_ulogic_vector
    );
end entity;

architecture rtl of bin2dec is

    -- Function: manual binary to integer conversion (robust for any direction)
    function bin_to_int(vec : std_ulogic_vector) return integer is
        variable result : integer := 0;
    begin
        -- Process MSB -> LSB (Horner scheme)
        for i in vec'high downto vec'low loop
            result := result * 2;
            if vec(i) = '1' then
                result := result + 1;
            end if;
        end loop;
        return result;
    end function;

    -- Function: integer to BCD conversion (MS digit first)
    function int_to_bcd(val : integer; digits : natural) return std_ulogic_vector is
        variable tmp_val : integer := val;
        variable bcd     : std_ulogic_vector(digits*4 - 1 downto 0) := (others => '0');
        variable digit   : integer;
        variable pos     : integer;
    begin
        for i in 0 to digits-1 loop
            digit   := tmp_val mod 10;
            tmp_val := tmp_val / 10;
            -- place nibble so that the most significant decimal digit is on the left
            pos := (digits-1-i)*4;
            bcd(pos+3 downto pos) := std_ulogic_vector(to_unsigned(digit, 4));
        end loop;
        return bcd;
    end function;

    -- Function: number of decimal digits needed for given bit-width
    function needed_digits(bits : natural) return natural is
        constant LOG10_2 : real := log(2.0)/log(10.0);
        variable d       : natural;
    begin
        if bits = 0 then
            return 1;
        end if;
        -- ceil(log10(2^bits)) = ceil(bits * log10(2))
        d := natural(integer(ceil(real(bits) * LOG10_2)));
        if d < 1 then
            d := 1;
        end if;
        return d;
    end function;

begin
    process(bin_in)
        variable dec_val : integer;
        variable digits  : natural;
    begin
        -- 1. Binary to integer
        dec_val := bin_to_int(bin_in);

        -- 2. Number of digits needed (from input width)
        digits := needed_digits(bin_in'length);

        -- 3. Assign decimal integer
        dec_out <= dec_val;

        -- 4. Convert to BCD (MS digit first)
        bcd_out <= int_to_bcd(dec_val, digits);
    end process;

end architecture;