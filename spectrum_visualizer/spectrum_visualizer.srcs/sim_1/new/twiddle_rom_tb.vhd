----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: twiddle_rom - Simulation
-- Project Name: 
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use WORK.TWIDDLE_ARRAY_PKG.ALL;

entity twiddle_rom_tb is
end twiddle_rom_tb;

architecture Behavioral of twiddle_rom_tb is
    component twiddle_rom
        port(
            clk         : IN  STD_LOGIC;
            reset       : IN  STD_LOGIC;
            stage       : IN  UNSIGNED(2 DOWNTO 0);
            index       : IN  UNSIGNED(6 DOWNTO 0); 
            valid_in    : IN  STD_LOGIC;
            w_re        : OUT SIGNED(7 DOWNTO 0);
            w_im        : OUT SIGNED(7 DOWNTO 0);
            valid_out   : OUT STD_LOGIC
        );
    end component;
    
    signal clk_tb, reset_tb, valid_in_tb, valid_out_tb : STD_LOGIC;
    signal stage_tb : UNSIGNED(2 DOWNTO 0);
    signal index_tb : UNSIGNED(6 DOWNTO 0); 
    signal w_re_tb : SIGNED(7 DOWNTO 0);
    signal w_im_tb : SIGNED(7 DOWNTO 0);
    
    -- Clock period
    constant clk_period : TIME := 10 ns;    
begin
    DUT: twiddle_rom
    port map(
        clk => clk_tb,
        reset => reset_tb,
        stage => stage_tb,
        index => index_tb,
        valid_in => valid_in_tb,     
        w_re => w_re_tb,
        w_im => w_im_tb,
        valid_out => valid_out_tb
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
        valid_in_tb <= '1';
        
        stage_tb <= TO_UNSIGNED(0,3);
        index_tb    <= TO_UNSIGNED(15, 7); -- k=0: real=127, imag=0
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(1,3);
        index_tb    <= TO_UNSIGNED(35, 7); -- k=64: real=0, imag=-128
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(2,3);
        index_tb    <= TO_UNSIGNED(55, 7); -- k=96: real=-90, imag=-90
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(3,3);
        index_tb    <= TO_UNSIGNED(75, 7); -- k=48: real=48, imag=-118
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(4,3);
        index_tb    <= TO_UNSIGNED(31, 7); -- k=120: real=-125, imag=-24
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(5,3);
        index_tb    <= TO_UNSIGNED(21, 7); -- k=84: real=-60, imag=-112
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(6,3);
        index_tb    <= TO_UNSIGNED(110, 7); -- k=92: real=-81, imag=-98
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(3,3);
        index_tb    <= TO_UNSIGNED(127, 7); -- k=112: real=-118, imag=-48
        wait for clk_period;
        
        stage_tb <= TO_UNSIGNED(4,3);
        index_tb    <= TO_UNSIGNED(0, 7); -- k=0: real=127, imag=0
        wait for clk_period;
        
        wait;        
    end process;  
end Behavioral;
