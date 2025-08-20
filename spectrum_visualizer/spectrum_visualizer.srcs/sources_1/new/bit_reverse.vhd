----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: bit_reverse - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bit_reverse is
Port (
        clk         : IN  STD_LOGIC;                      
        reset         : IN  STD_LOGIC;                      
        index_in      : IN  UNSIGNED(7 DOWNTO 0);   
        valid_in    : IN  STD_LOGIC;                  
        index_out     : OUT UNSIGNED(7 DOWNTO 0);   
        valid_out   : OUT STD_LOGIC                     
    );
end bit_reverse;

architecture Behavioral of bit_reverse is
begin
    process(clk)
        variable temp : UNSIGNED(7 DOWNTO 0);
    begin
        if reset = '1' then
            index_out <= (others => '0');
            valid_out <= '0';
        elsif rising_edge(clk) then
            if valid_in = '1' then
                
                temp := (others => '0');
                for i in 0 to 7 loop
                    temp(7-i) := index_in(i);
                end loop;
                index_out <= temp;
                valid_out <= '1';
            else
                valid_out <= '0';
            end if;
        end if;
    end process;
end Behavioral;
