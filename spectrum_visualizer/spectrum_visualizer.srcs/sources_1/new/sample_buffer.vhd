----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: sample_buffer - Behavioral
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use WORK.DATA_TYPES_PKG.ALL;

entity sample_buffer is
    Port (
        clk             : IN STD_LOGIC;
        reset           : IN STD_LOGIC;
        sample_in       : IN UNSIGNED(7 DOWNTO 0);
        sample_valid    : IN STD_LOGIC;
        
        buffer_valid    : OUT STD_LOGIC;
        buffer_data     : OUT DATA_BUFFER_ARRAY
    );
end sample_buffer;

architecture Behavioral of sample_buffer is
    signal sample_buffer_data  : DATA_BUFFER_ARRAY := (others => (others => '0'));
begin

    process(clk)
    begin
        if reset = '1' then
            sample_buffer_data <= (others => (others => '0'));
        elsif rising_edge(clk) then
            if sample_valid = '1' then

                sample_buffer_data(1 TO 255) <= sample_buffer_data(0 TO 254);                
                sample_buffer_data(0) <= RESIZE(SIGNED(sample_in), 16) - TO_SIGNED(128, 16);
                
                buffer_data <= sample_buffer_data;
                buffer_valid <= '1';
                
            end if;
        end if;
    end process;
    
end Behavioral;