library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fft_sys_pkg.ALL;

entity spectrum_visualizer is
    Port (
        sys_clk     : in STD_LOGIC;
        sys_rst     : in STD_LOGIC;

        -- UART Input (Audio from PC)
        -- uart_rx     : in STD_LOGIC;

        -- I2S Microphone (INMP441)
        i2s_sck     : out STD_LOGIC;
        i2s_ws      : out STD_LOGIC;
        i2s_sd      : in  STD_LOGIC;

        -- Audio Out (Mono PWM)
        aud_pwm     : out STD_LOGIC;
        aud_sd      : out STD_LOGIC;

        -- VGA Output
        vga_hs      : out STD_LOGIC;
        vga_vs      : out STD_LOGIC;
        vga_r       : out STD_LOGIC_VECTOR (3 downto 0);
        vga_g       : out STD_LOGIC_VECTOR (3 downto 0);
        vga_b       : out STD_LOGIC_VECTOR (3 downto 0)
    );
end spectrum_visualizer;

architecture Behavioral of spectrum_visualizer is

    -- 1. FFT Wrapper
    component fft_core
    port (
        aclk_0 : in STD_LOGIC;
        s_axis_config_tdata_0 : in STD_LOGIC_VECTOR ( 7 downto 0 );
        s_axis_config_tready_0 : out STD_LOGIC;
        s_axis_config_tvalid_0 : in STD_LOGIC;
        s_axis_data_tdata_0 : in STD_LOGIC_VECTOR ( 31 downto 0 );
        s_axis_data_tlast_0 : in STD_LOGIC;
        s_axis_data_tready_0 : out STD_LOGIC;
        s_axis_data_tvalid_0 : in STD_LOGIC;
        m_axis_data_tdata_0 : out STD_LOGIC_VECTOR ( 31 downto 0 );
        m_axis_data_tlast_0 : out STD_LOGIC;
        m_axis_data_tready_0 : in STD_LOGIC;
        m_axis_data_tvalid_0 : out STD_LOGIC
    );
    end component;

    -- Signals for Audio
    signal data_sample      : std_logic_vector(15 downto 0);
    signal data_valid       : std_logic;

    -- Signals for FFT
    signal fft_config_tdata : std_logic_vector(7 downto 0);
    signal fft_config_valid : std_logic := '0';
    signal fft_config_ready : std_logic;
    signal fft_in_tdata  : std_logic_vector(31 downto 0);
    signal fft_in_valid  : std_logic;
    signal fft_in_last   : std_logic;
    signal fft_in_ready  : std_logic;
    signal fft_out_tdata : std_logic_vector(31 downto 0);
    signal fft_out_valid : std_logic;
    signal fft_out_last  : std_logic;
    signal fft_out_ready : std_logic;

    signal scaler_out_data  : t_scaled_array;
    signal scaler_out_valid : std_logic;
    signal config_sent : boolean := false;
    signal rst_high : std_logic;

begin

    rst_high <= sys_rst;

    -- Input SOurce
    -- UART_RECEIVER : entity work.uart_audio_receiver
    -- generic map ( clk_freq => 100_000_000, baud_rate => 921600 )
    -- port map (
    --    clk => sys_clk, 
    --    rst => rst_high, 
    --  rx_line => uart_rx,
    --    sample_out => data_sample, 
    --    sample_valid => data_valid
    -- );

    -- Input source: INMP441 I2S microphone
    I2S_RECEIVER : entity work.i2s_audio_receiver
    generic map ( clk_freq => 100_000_000, sck_freq => 3_072_000 )
    port map (
        clk => sys_clk,
        rst => rst_high,
        i2s_sd => i2s_sd,
        i2s_sck => i2s_sck,
        i2s_ws => i2s_ws,
        sample_out => data_sample,
        sample_valid => data_valid
    );

    -- Audio output
    AUDIO_DRIVER : entity work.pwm_audio_interface
    port map (
        clk => sys_clk,
        rst => rst_high,
        sample_in => data_sample,
        pwm_out => aud_pwm,
        pwm_sd  => aud_sd
    );

    -- Processing
    SAMPLE_BUFFER : entity work.sample_buffer
    port map (
        clk => sys_clk, 
        rst => rst_high,
        audio_sample => data_sample, 
        sample_valid => data_valid,
        m_axis_data_tdata => fft_in_tdata, 
        m_axis_data_tvalid => fft_in_valid,
        m_axis_data_tlast => fft_in_last, 
        m_axis_data_tready => fft_in_ready
    );

    process(sys_clk)
    begin
        if rising_edge(sys_clk) then
            if rst_high = '1' then
                fft_config_valid <= '0'; config_sent <= false;
            else
                if not config_sent then
                    fft_config_valid <= '1'; 
                    fft_config_tdata <= x"00";
                    if fft_config_ready = '1' then config_sent <= true; end if;
                else
                    fft_config_valid <= '0';
                end if;
            end if;
        end if;
    end process;

    FFT : fft_core
    port map (
        aclk_0 => sys_clk,
        s_axis_config_tdata_0 => fft_config_tdata,
        s_axis_config_tvalid_0 => fft_config_valid,
        s_axis_config_tready_0 => fft_config_ready,
        s_axis_data_tdata_0 => fft_in_tdata,
        s_axis_data_tvalid_0 => fft_in_valid,
        s_axis_data_tlast_0 => fft_in_last,
        s_axis_data_tready_0 => fft_in_ready,
        m_axis_data_tdata_0 => fft_out_tdata,
        m_axis_data_tvalid_0 => fft_out_valid,
        m_axis_data_tlast_0 => fft_out_last,
        m_axis_data_tready_0 => fft_out_ready
    );

    AUDIO_PROCESSOR : entity work.post_fft_wrapper
    port map (
        clk => sys_clk, 
        rst => rst_high,
        s_axis_data_tdata => fft_out_tdata, 
        s_axis_data_tvalid => fft_out_valid,
        s_axis_data_tlast => fft_out_last, 
        s_axis_data_tready => fft_out_ready,
        final_data_out => scaler_out_data, 
        final_valid_out => scaler_out_valid
    );

    VGA_DRIVER : entity work.vga_visualizer
    port map (
        clk_100 => sys_clk, 
        rst => rst_high,
        spectrum_data => scaler_out_data, 
        spectrum_valid => scaler_out_valid,
        vga_hs => vga_hs, 
        vga_vs => vga_vs,
        vga_r => vga_r, 
        vga_g => vga_g, 
        vga_b => vga_b
    );

end Behavioral;
