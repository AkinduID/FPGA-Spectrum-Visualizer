library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.fft_sys_pkg.ALL;

entity post_fft_wrapper is
    Port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;
        s_axis_data_tdata  : in STD_LOGIC_VECTOR (31 downto 0);
        s_axis_data_tvalid : in STD_LOGIC;
        s_axis_data_tlast  : in STD_LOGIC;
        s_axis_data_tready : out STD_LOGIC;
        final_data_out     : out t_scaled_array;
        final_valid_out    : out STD_LOGIC
    );
end post_fft_wrapper;

architecture Behavioral of post_fft_wrapper is
    signal int_real_arr  : t_freq_array;
    signal int_imag_arr  : t_freq_array;
    signal int_buf_valid : STD_LOGIC;
begin
    U_FREQ_BUF : entity work.frequency_buffer
    port map (
        clk => clk, rst => rst,
        s_axis_data_tdata => s_axis_data_tdata,
        s_axis_data_tvalid => s_axis_data_tvalid,
        s_axis_data_tlast => s_axis_data_tlast,
        s_axis_data_tready => s_axis_data_tready,
        real_out => int_real_arr, imag_out => int_imag_arr, valid_out => int_buf_valid
    );

    U_SCALER : entity work.scaling_unit
    port map (
        clk => clk, rst => rst,
        real_in => int_real_arr, imag_in => int_imag_arr, valid_in => int_buf_valid,
        scaled_data => final_data_out, data_ready => final_valid_out
    );
end Behavioral;
