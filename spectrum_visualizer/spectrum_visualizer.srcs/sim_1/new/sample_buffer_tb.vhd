----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: sample_buffer - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use WORK.SAMPLE_BUFFER_PKG.ALL;

entity sample_buffer_tb is
end sample_buffer_tb;

architecture Behavioral of sample_buffer_tb is

    -- Component declaration
    component sample_buffer
        port(
            clk             : IN STD_LOGIC;
            reset           : IN STD_LOGIC;
            sample_in       : IN UNSIGNED(7 DOWNTO 0);
            sample_valid    : IN STD_LOGIC;
            
            buffer_valid    : OUT STD_LOGIC;
            buffer_data     : OUT SAMPLE_BUFFER_TYPE
        );
    end component;

    -- Signals for testbench
    signal clk_tb, reset_tb, sample_valid_tb, buffer_valid_tb : STD_LOGIC;
    signal buffer_data_tb: SAMPLE_BUFFER_TYPE := (others => (others => '0'));
    signal sample_in_tb : UNSIGNED(7 DOWNTO 0) := (others => '0');

    -- Clock period
    constant clk_period : TIME := 10 ns;
    
begin

    DUT: sample_buffer
        port map(
            clk => clk_tb,
            reset => reset_tb,
            sample_in => sample_in_tb,
            sample_valid => sample_valid_tb,
            buffer_valid => buffer_valid_tb,     
            buffer_data => buffer_data_tb
        );

    clock_generator: process
    begin
        clk_tb <= '0';
        wait for clk_period / 2;
        
        clk_tb <= '1';
        wait for clk_period / 2;
    end process;
    
    simulation: process
    begin
        reset_tb <= '1';
        wait for 2 * clk_period;

        reset_tb <= '0';        
        sample_valid_tb <= '1';
        
        -- Feed samples 0 to 255
        for i in 0 to 255 loop
            sample_in_tb    <= TO_UNSIGNED(i, 8);  -- convert integer to 8-bit unsigned
            wait for clk_period;
        end loop;
        
        wait;
        
    end process;    
end Behavioral;
