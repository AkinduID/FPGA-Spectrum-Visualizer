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
    a_re, a_im : IN SIGNED(15 DOWNTO 0);
    b_re, b_im : IN SIGNED(7 DOWNTO 0);
    y_re, y_im : OUT SIGNED(15 DOWNTO 0)
 );
end complx_mul;

architecture Behavioral of complx_mul is
    signal p0, p1, p2, p3 : SIGNED(15 DOWNTO 0);  -- each product of two 16-bit signed -> 32-bit
    signal res_re, res_im : SIGNED(15 DOWNTO 0);
begin    
    -- products
    p0 <= RESIZE(a_re * b_re, 16);   -- real * real
    p1 <= RESIZE(a_im * b_im, 16);   -- imag * imag
    p2 <= RESIZE(a_re * b_im, 16);   -- real * imag
    p3 <= RESIZE(a_im * b_re, 16);   -- imag * real
    
    -- combine
    res_re <= p0 - p1;
    res_im <= p2 + p3;
    
    -- scale back (same as your original intention)
    y_re <= res_re;
    y_im <= res_im;

end Behavioral;
