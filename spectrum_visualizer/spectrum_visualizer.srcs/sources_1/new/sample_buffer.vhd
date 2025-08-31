library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sample_buffer is
    Port (
        clk             : in STD_LOGIC;
        rst             : in STD_LOGIC;
        audio_sample    : in STD_LOGIC_VECTOR (15 downto 0);
        sample_valid    : in STD_LOGIC;
        m_axis_data_tdata  : out STD_LOGIC_VECTOR (31 downto 0);
        m_axis_data_tvalid : out STD_LOGIC;
        m_axis_data_tlast  : out STD_LOGIC;
        m_axis_data_tready : in  STD_LOGIC
    );
end sample_buffer;

architecture Behavioral of sample_buffer is
    type buffer_type is array (0 to 63) of std_logic_vector(15 downto 0);
    signal ram : buffer_type := (others => (others => '0'));

    signal head_ptr : integer range 0 to 63 := 0;
    signal read_ptr : integer range 0 to 63 := 0;
    signal count    : integer range 0 to 64 := 0;
    
    type state_type is (IDLE, STREAMING);
    signal state : state_type := IDLE;
    signal stream_data : std_logic_vector(15 downto 0);

begin
    m_axis_data_tdata <= x"0000" & stream_data;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= IDLE;
                head_ptr <= 0;
                read_ptr <= 0;
                count <= 0;
                m_axis_data_tvalid <= '0';
                m_axis_data_tlast <= '0';
            else
                case state is
                    when IDLE =>
                        m_axis_data_tvalid <= '0';
                        m_axis_data_tlast  <= '0';

                        if sample_valid = '1' then
                            ram(head_ptr) <= audio_sample;
                            if head_ptr = 63 then head_ptr <= 0; else head_ptr <= head_ptr + 1; end if;

                            if head_ptr = 63 then read_ptr <= 0; else read_ptr <= head_ptr + 1; end if;

                            count <= 0;
                            state <= STREAMING;
                        end if;

                    when STREAMING =>
                        if m_axis_data_tready = '1' then
                            m_axis_data_tvalid <= '1';
                            stream_data <= ram(read_ptr);

                            if count = 63 then
                                m_axis_data_tlast <= '1';
                                state <= IDLE;
                            else
                                m_axis_data_tlast <= '0';
                                if read_ptr = 63 then read_ptr <= 0; else read_ptr <= read_ptr + 1; end if;
                                count <= count + 1;
                            end if;
                        end if;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
