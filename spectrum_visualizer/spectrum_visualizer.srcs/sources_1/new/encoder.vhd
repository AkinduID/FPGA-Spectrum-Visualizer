----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: encoder - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity encoder is
  Port ( 
    d_in: IN integer;
    d_out: OUT STD_LOGIC_VECTOR(2 DOWNTO 0)
    );
end encoder;

architecture Behavioral of encoder is

begin
    process(d_in)
    begin    
        if d_in = 7 then
            d_out <= "111";  -- input 7
        elsif d_in = 6 then
            d_out <= "110";  -- input 6
        elsif d_in = 5 then
            d_out <= "101";  -- input 5
        elsif d_in = 4 then
            d_out <= "100";  -- input 4
        elsif d_in = 3 then
            d_out <= "011";  -- input 3
        elsif d_in = 2 then
            d_out <= "010";  -- input 2
        elsif d_in = 1 then
            d_out <= "001";  -- input 1
        elsif d_in = 0 then
            d_out <= "000";  -- input 0
        else
            d_out <= "000";  -- no input active
        end if;
    end process;
end Behavioral;
