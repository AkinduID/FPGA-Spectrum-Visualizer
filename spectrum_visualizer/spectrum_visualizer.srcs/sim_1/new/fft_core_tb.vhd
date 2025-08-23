library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use WORK.DATA_TYPES_PKG.ALL;

entity fft_core_tb is
end fft_core_tb;

architecture Behavioral of fft_core_tb is
    -- Component declaration
    component fft_core
        Port (
            clk             : IN  STD_LOGIC;
            reset           : IN  STD_LOGIC;
            sample_in       : IN  UNSIGNED(15 DOWNTO 0);
            sample_in_valid : IN STD_LOGIC;
            data_valid      : OUT STD_LOGIC;
            working_state   : OUT UNSIGNED(3 DOWNTO 0);
            frequencies_out : OUT FREQUENCY_DATA_ARRAY 
        );
    end component;

    -- Testbench signals
    signal clk             : STD_LOGIC;
    signal reset           : STD_LOGIC;
    signal sample_in       : UNSIGNED(15 DOWNTO 0);
    signal sample_in_valid : STD_LOGIC := '0';
    signal data_valid      : STD_LOGIC;
    signal working_state   : UNSIGNED(3 DOWNTO 0);
    signal frequencies_out : FREQUENCY_DATA_ARRAY;


    -- Clock period definition
    constant CLK_PERIOD : time := 10 ns; -- 100 MHz clock

begin
    -- Instantiate the Unit Under Test (UUT)
    uut: fft_core
        port map (
            clk             => clk,
            reset           => reset,
            sample_in       => sample_in,
            sample_in_valid => sample_in_valid,
            data_valid      => data_valid,
            working_state   => working_state,
            frequencies_out => frequencies_out
        );

    -- Clock process
    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Apply reset for 2 clock cycles
        reset <= '1';
        sample_in_valid <= '0';
        wait for CLK_PERIOD * 2;

        -- Release reset and start feeding samples
        reset <= '0';
        wait for CLK_PERIOD;

        -- Feed 16 samples (ramp from 0 to 15, scaled to 16-bit range)
        for i in 0 to 15 loop
            sample_in <= to_unsigned(i, 16); -- Scale 0 to 15 to 0 to 65535
            sample_in_valid <= '1';
            wait for 8 * CLK_PERIOD;
        end loop;
        
        sample_in_valid <= '0';
        wait;
    end process;

end Behavioral;