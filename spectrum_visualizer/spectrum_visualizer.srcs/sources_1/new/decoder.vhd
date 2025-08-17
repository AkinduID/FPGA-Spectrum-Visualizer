----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: decoder - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity decoder is
    port(
        d_in   : in  std_logic_vector(7 downto 0);
        d_out  : out unsigned(7 downto 0)
    );
end decoder;

architecture Behavioral of decoder is

begin
    process(d_in)
    begin
        d_out <= unsigned(d_in);
    end process;

end Behavioral;
