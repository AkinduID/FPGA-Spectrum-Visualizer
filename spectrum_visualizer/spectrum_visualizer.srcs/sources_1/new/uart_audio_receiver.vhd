library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_audio_receiver is
    Generic (
        clk_freq  : integer := 100_000_000;
        baud_rate : integer := 921_600 -- High speed for audio streaming
    );
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        rx_line     : in  STD_LOGIC; -- Map to USB-UART RX pin

        sample_out  : out STD_LOGIC_VECTOR(15 downto 0);
        sample_valid: out STD_LOGIC
    );
end uart_audio_receiver;

architecture Behavioral of uart_audio_receiver is
    constant CLKS_PER_BIT : integer := clk_freq / baud_rate;

    type t_state is (IDLE, START, BITS, STOP);
    signal state : t_state := IDLE;

    signal clk_cnt : integer range 0 to CLKS_PER_BIT := 0;
    signal bit_idx : integer range 0 to 7 := 0;
    signal rx_byte : std_logic_vector(7 downto 0) := (others => '0');

    -- Double buffer for metastability
    signal rx_sync : std_logic_vector(1 downto 0);
    signal rx_safe : std_logic;

    -- Byte reconstruction (Low byte + High byte = 16 bit sample)
    signal low_byte_stored : std_logic_vector(7 downto 0);
    signal byte_toggle     : std_logic := '0'; -- 0 = waiting for low, 1 = waiting for high

begin
    -- Synchronize async serial input
    rx_safe <= rx_sync(1);

    process(clk)
    begin
        if rising_edge(clk) then
            rx_sync <= rx_sync(0) & rx_line;

            if rst = '1' then
                state <= IDLE;
                clk_cnt <= 0;
                byte_toggle <= '0';
                sample_valid <= '0';
            else
                sample_valid <= '0'; -- Default pulse low

                case state is
                    when IDLE =>
                        clk_cnt <= 0;
                        bit_idx <= 0;
                        if rx_safe = '0' then -- Start bit detected
                            state <= START;
                        end if;

                    when START =>
                        if clk_cnt = (CLKS_PER_BIT / 2) then
                            if rx_safe = '0' then
                                clk_cnt <= 0;
                                state <= BITS;
                            else
                                state <= IDLE; -- False start
                            end if;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;

                    when BITS =>
                        if clk_cnt = CLKS_PER_BIT then
                            clk_cnt <= 0;
                            rx_byte(bit_idx) <= rx_safe;
                            if bit_idx = 7 then
                                bit_idx <= 0;
                                state <= STOP;
                            else
                                bit_idx <= bit_idx + 1;
                            end if;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;

                    when STOP =>
                        if clk_cnt = CLKS_PER_BIT then
                            state <= IDLE;

                            -- Byte received logic
                            if byte_toggle = '0' then
                                low_byte_stored <= rx_byte;
                                byte_toggle <= '1';
                            else
                                sample_out <= rx_byte & low_byte_stored; -- Combine High & Low
                                sample_valid <= '1'; -- Pulse valid
                                byte_toggle <= '0';
                            end if;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
