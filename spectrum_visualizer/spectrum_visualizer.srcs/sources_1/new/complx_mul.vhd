----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: complx_mul - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity complx_mul is
 port(
    a_re, a_im : in signed(7 downto 0);
    b_re, b_im : in signed(7 downto 0);
    y_re, y_im : out signed(7 downto 0)
 );
end complx_mul;

architecture Behavioral of complx_mul is
    signal p0, p1, p2, p3 : signed(15 downto 0);  -- each product of two 16-bit signed -> 32-bit
    signal res_re, res_im : signed(15 downto 0);
begin    
    -- products
    p0 <= a_re * b_re;   -- real * real
    p1 <= a_im * b_im;   -- imag * imag
    p2 <= a_re * b_im;   -- real * imag
    p3 <= a_im * b_re;   -- imag * real
    
    -- combine
    res_re <= p0 - p1;
    res_im <= p2 + p3;
    
    -- scale back (same as your original intention)
    y_re <= res_re(7 downto 0);
    y_im <= res_im(7 downto 0);

end Behavioral;
