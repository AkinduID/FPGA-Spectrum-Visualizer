----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: complx_add - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity complx_add is
    port(
        a_re, a_im : IN SIGNED(15 DOWNTO 0);
        b_re, b_im : IN SIGNED(15 DOWNTO 0);
        y_re, y_im : OUT SIGNED(15 DOWNTO 0)
    );
end complx_add;

architecture Behavioral of complx_add is

begin
    y_re <= a_re + b_re;
    y_im <= a_im + b_im;
end Behavioral;
