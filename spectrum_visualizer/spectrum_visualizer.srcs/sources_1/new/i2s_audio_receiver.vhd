-- ============================================================================
-- i2s_audio_receiver.vhd
-- I2S master + receiver for the INMP441 MEMS microphone (Left channel only).
--
--   * FPGA generates i2s_sck (~3.125 MHz) and i2s_ws (frame = 64 SCK cycles).
--   * INMP441 L/R pin must be tied to GND  -> data is sent while i2s_ws = '0'.
--   * Output interface is identical to uart_audio_receiver:
--       sample_out   : 16-bit signed (top 16 bits of the 24-bit sample)
--       sample_valid : 1 clk wide pulse, once per frame (~48.83 kHz)
--
-- Timing rules (do not change):
--   1. Mic changes SD on SCK falling edge, FPGA samples on SCK rising edge.
--   2. WS changes on the falling edge together with bit_cnt = 0 / 32.
--   3. First rising edge after the WS change (bit_cnt = 0) is the dummy cycle.
--      MSB arrives at bit_cnt = 1, LSB at bit_cnt = 24.
--   4. Sample is latched at bit_cnt = 25, after the last bit was shifted in.
-- ============================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity i2s_audio_receiver is
    Generic (
        clk_freq  : integer := 100_000_000;
        sck_freq  : integer := 3_072_000
    );
    Port (
        clk          : in  STD_LOGIC;
        rst          : in  STD_LOGIC;
        i2s_sd       : in  STD_LOGIC;
        i2s_sck      : out STD_LOGIC;
        i2s_ws       : out STD_LOGIC;
        sample_out   : out STD_LOGIC_VECTOR(15 downto 0);
        sample_valid : out STD_LOGIC
    );
end i2s_audio_receiver;

architecture Behavioral of i2s_audio_receiver is
    constant DIVIDER_MAX : integer := (clk_freq / sck_freq) / 2;
    signal clk_cnt       : integer range 0 to DIVIDER_MAX := 0;
    signal sck_int       : std_logic := '0';

    signal bit_cnt       : integer range 0 to 63 := 0;
    signal ws_int        : std_logic := '0';

    signal shift_reg     : std_logic_vector(23 downto 0) := (others => '0');
    signal sd_sync_0     : std_logic := '0';
    signal sd_sync_1     : std_logic := '0';

begin

    i2s_sck <= sck_int;
    i2s_ws  <= ws_int;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                clk_cnt      <= 0;
                sck_int      <= '0';
                bit_cnt      <= 0;
                ws_int       <= '0';
                sample_valid <= '0';
                sample_out   <= (others => '0');
                shift_reg    <= (others => '0');
                sd_sync_0    <= '0';
                sd_sync_1    <= '0';
            else
                -- Synchronize external serial data to clk domain
                sd_sync_0 <= i2s_sd;
                sd_sync_1 <= sd_sync_0;

                -- Generate SCK (bit clock)
                if clk_cnt = DIVIDER_MAX - 1 then
                    clk_cnt <= 0;
                    sck_int <= not sck_int;

                    -- FALLING EDGE of SCK: update bit counter and WS
                    if sck_int = '1' then
                        if bit_cnt = 63 then
                            bit_cnt <= 0;
                        else
                            bit_cnt <= bit_cnt + 1;
                        end if;

                        -- Look-ahead: WS changes together with bit_cnt = 0 and 32
                        if (bit_cnt = 63) or (bit_cnt < 31) then
                            ws_int <= '0';   -- Left channel
                        else
                            ws_int <= '1';   -- Right channel
                        end if;
                    end if;

                    -- RISING EDGE of SCK: sample SD
                    if sck_int = '0' then
                        sample_valid <= '0';

                        -- bit_cnt 0 = dummy (1-clock I2S delay); 1..24 = MSB..LSB
                        if (bit_cnt >= 1) and (bit_cnt <= 24) then
                            shift_reg <= shift_reg(22 downto 0) & sd_sync_1;
                        end if;

                        -- Latch the top 16 bits once the LSB has been shifted in
                        if bit_cnt = 25 then
                            sample_out   <= shift_reg(23 downto 8);
                            sample_valid <= '1';
                        end if;
                    end if;
                else
                    clk_cnt      <= clk_cnt + 1;
                    sample_valid <= '0';
                end if;
            end if;
        end if;
    end process;

end Behavioral;
