----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM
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
    b_re, b_im : IN SIGNED(15 DOWNTO 0);
    w_re, w_im : IN SIGNED(7 DOWNTO 0);
    bw_re, bw_im : OUT SIGNED(15 DOWNTO 0)
 );
end complx_mul;

architecture Behavioral of complx_mul is
    signal p0, p1, p2, p3 : SIGNED(15 DOWNTO 0);  -- each product of two 16-bit signed 
begin    
    -- products
    p0 <= RESIZE((b_re * w_re )  / 127 , 16);   -- real * real
    p1 <= RESIZE((b_im * w_re )  / 127 , 16);   -- imag * imag
    p2 <= RESIZE((b_re * w_im )  / 127 , 16);   -- real * imag
    p3 <= RESIZE((b_im * w_im )  / 127 , 16);   -- imag * real
    
    -- combine
    bw_re <= RESIZE(p0 - p3, 16); -- This is not necessary to resize
    bw_im <= RESIZE(p1 + p2, 16);    

end Behavioral;
