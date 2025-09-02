library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.math_pkg.all;
use work.bin2dec_pkg.all;

entity bin2dec is
    generic(
      SSD_DIGITS : integer
    );
    port(
      clk     : in std_ulogic;
      res_n   : in std_ulogic;
      binary  : in unsigned(log2c(10**SSD_DIGITS)-1 downto 0);
      decimal : out dec_digits_t(SSD_DIGITS-1 downto 0)
    );
end entity;

architecture arch of bin2dec is
  signal current_data : unsigned(log2c(10**SSD_DIGITS)-1 downto 0);
begin 
  
/*
  process(res_n, clk)
    variable single_digit : integer;
  begin 
    if res_n = '0' then 
      current_data <= binary;
    elsif rising_edge(clk) then
      single_digit := to_integer(current_data) mod 10);  
      current_data <=  
    end if;
  end process; 
*/
end architecture;


/*
-- internal registers
  signal value_reg : unsigned(binary'range) := (others => '0');  -- running value we divide by 10
  signal idx_reg   : natural range 0 to SSD_DIGITS-1 := 0;       -- which decimal digit we write this cycle
  signal dec_reg   : dec_digits_t(SSD_DIGITS-1 downto 0) := (others => (others => '0'));
begin
  -- registered output bus
  decimal <= dec_reg;

  process(clk, res_n)
    constant TEN : natural := 10;
    variable digit_u : unsigned(dec_reg(0)'range); 
  begin
    if res_n = '0' then
      value_reg <= (others => '0');
      idx_reg   <= 0;
      dec_reg   <= (others => (others => '0'));

    elsif rising_edge(clk) then
      -- compute current decimal digit = value mod 10
      digit_u := to_unsigned( to_integer(value_reg mod TEN), dec_reg(0)'length );
      dec_reg(idx_reg) <= digit_u;

      -- prepare state for next cycle
      if idx_reg = SSD_DIGITS-1 then
        -- last digit done -> restart with fresh snapshot of input
        value_reg <= binary;           -- capture new binary value
        idx_reg   <= 0;
      else
        -- keep extracting higher digits
        value_reg <= value_reg / TEN;  -- integer division by 10
        idx_reg   <= idx_reg + 1;
      end if;
    end if;
  end process;
*/