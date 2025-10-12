library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_audio_interface is
    Port (
        clk         : in STD_LOGIC; -- 100 MHz
        rst         : in STD_LOGIC;

        -- Audio Input (Signed 16-bit resolution)
        sample_in   : in STD_LOGIC_VECTOR(15 downto 0);

        pwm_out     : out STD_LOGIC;
        pwm_sd      : out STD_LOGIC  -- Shutdown (1 = Enable)
    );
end pwm_audio_interface;

architecture Behavioral of pwm_audio_interface is
    -- Delta-Sigma Accumulator (16 bit + 1 overflow bit)
    signal accumulator : unsigned(16 downto 0) := (others => '0');
    signal unsigned_sample : unsigned(15 downto 0);
begin

    -- Convert Signed 16-bit, ignore MSB (-32768 to 32767) to Unsigned (0 to 65535)
    unsigned_sample <= unsigned(not sample_in(15) & sample_in(14 downto 0));

    pwm_sd <= '1';

    -- 1st Order Delta-Sigma DAC
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                accumulator <= (others => '0');
                pwm_out <= '0';
            else
                -- Add the input sample to the accumulator
                accumulator <= ("0" & accumulator(15 downto 0)) + ("0" & unsigned_sample);

                -- The output is the overflow bit (MSB)
                pwm_out <= accumulator(16);
            end if;
        end if;
    end process;

end Behavioral;
