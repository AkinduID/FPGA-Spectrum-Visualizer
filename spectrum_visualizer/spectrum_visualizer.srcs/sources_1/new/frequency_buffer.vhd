library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.fft_sys_pkg.ALL;

entity frequency_buffer is
    Port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;
        s_axis_data_tdata  : in STD_LOGIC_VECTOR (31 downto 0);
        s_axis_data_tvalid : in STD_LOGIC;
        s_axis_data_tlast  : in STD_LOGIC;
        s_axis_data_tready : out STD_LOGIC;
        real_out    : out t_freq_array;
        imag_out    : out t_freq_array;
        valid_out   : out STD_LOGIC
    );
end frequency_buffer;

architecture Behavioral of frequency_buffer is
    signal sample_count : integer range 0 to 63 := 0;
    signal real_storage : t_freq_array := (others => (others => '0'));
    signal imag_storage : t_freq_array := (others => (others => '0'));
begin
    s_axis_data_tready <= '1';
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                sample_count <= 0;
                valid_out <= '0';
            else
                valid_out <= '0';
                if s_axis_data_tvalid = '1' then
                    if sample_count < 32 then
                        real_storage(sample_count) <= signed(s_axis_data_tdata(15 downto 0));
                        imag_storage(sample_count) <= signed(s_axis_data_tdata(31 downto 16));
                    end if;

                    if s_axis_data_tlast = '1' then
                        sample_count <= 0;
                        valid_out <= '1';
                        real_out <= real_storage;
                        imag_out <= imag_storage;
                    else
                        if sample_count < 63 then sample_count <= sample_count + 1; else sample_count <= 0; end if;
                    end if;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
