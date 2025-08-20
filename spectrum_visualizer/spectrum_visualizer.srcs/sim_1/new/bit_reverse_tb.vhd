----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: bit_reverse - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bit_reverse_tb is
end bit_reverse_tb;

architecture Behavioral of bit_reverse_tb is
    component bit_reverse
    port(                     
        index_in    : IN  UNSIGNED(7 DOWNTO 0);   
        valid_in    : IN  STD_LOGIC;                  
        index_out   : OUT UNSIGNED(7 DOWNTO 0);   
        valid_out   : OUT STD_LOGIC   
    );
    end component;
    
    signal valid_in_tb, valid_out_tb: STD_LOGIC;
    signal index_in_tb, index_out_tb :UNSIGNED (7 DOWNTO 0);
    
    constant clk_period : TIME := 10 ns;
begin
    DUT: bit_reverse
    port map(
        valid_in => valid_in_tb,
        valid_out => valid_out_tb,
        index_in => index_in_tb,
        index_out => index_out_tb 
    );
    
    simulation: process
    begin
        valid_in_tb <= '1';
        
        -- Feed samples 0 to 255
        for i in 0 to 15 loop
            index_in_tb    <= TO_UNSIGNED(8 * i, 8);  -- convert integer to 8-bit unsigned
            wait for clk_period;
        end loop;
        
        wait;
        
    end process; 
end Behavioral;
