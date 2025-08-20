----------------------------------------------------------------------------------
-- Create Date: 26/08/2025 12:11:50 PM
-- Design Name: FFT using FPGA
-- Module Name: fft_core - Behavioral
-- Project Name:
-- Target Devices: Basys3 (initially), Nexys A7
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use WORK.DATA_TYPES_PKG.ALL;

entity fft_core is
    Port (
        clk           : in  STD_LOGIC;
        reset         : in  STD_LOGIC;
        sample_in     : in  UNSIGNED(7 downto 0);
        sample_valid  : in  STD_LOGIC;
        band_out      : out BAND_DATA_ARRAY;
        valid_out     : out STD_LOGIC
    );
end fft_core;

architecture Behavioral of fft_core is
    -- Components
    component sample_buffer
        Port (
            clk          : in  STD_LOGIC;
            reset        : in  STD_LOGIC;
            sample_in    : in  UNSIGNED(7 downto 0);
            sample_valid : in  STD_LOGIC;
            buffer_valid : out STD_LOGIC;
            buffer_data  : out DATA_BUFFER_ARRAY
        );
    end component;

    component bit_reverse
        Port (
            valid_in  : in  STD_LOGIC;
            index_in  : in  UNSIGNED(7 downto 0);
            index_out : out UNSIGNED(7 downto 0);
            valid_out : out STD_LOGIC
        );
    end component;

    component butterfly_operator
        Port (
            a_re, a_im   : in  SIGNED(7 downto 0);
            b_re, b_im   : in  SIGNED(7 downto 0);
            w_re, w_im   : in  SIGNED(7 downto 0);
            valid_in     : in  STD_LOGIC;
            a_out_re, a_out_im : out SIGNED(15 downto 0);
            b_out_re, b_out_im : out SIGNED(15 downto 0);
            valid_out    : out STD_LOGIC
        );
    end component;

    component twiddle_rom
        Port (
            stage     : in  UNSIGNED(2 downto 0);
            index     : in  UNSIGNED(6 downto 0);
            valid_in  : in  STD_LOGIC;
            w_re, w_im : out SIGNED(7 downto 0);
            valid_out : out STD_LOGIC
        );
    end component;

    -- Signals for bit reverse
    signal bit_rev_addr_in, bit_rev_addr_out    : ADDRESS_DATA_ARRAY;
    
    -- Signals for butterfly operators
    signal a_re, a_im, b_re, b_im               : BUTTERFLY_INPUT_DATA_TYPE;
    signal w_re, w_im                           : BUTTERFLY_INPUT_DATA_TYPE;
    signal a_out_re, a_out_im                   : BUTTERFLY_OUTPUT_DATA_TYPE;
    signal b_out_re, b_out_im                   : BUTTERFLY_OUTPUT_DATA_TYPE; 
    
    -- Signals for twiddle rom
    signal stage : UNSIGNED(2 DOWNTO 0); -- 0 to 7
    signal index : TWIDDLE_INDEX_DATA_ARRAY_TYPE;
    
    -- Signals for sample buffer
    signal sample_buffer_valid : STD_LOGIC;
    signal buffer_real, buffer_imag, temp_buffer_real, temp_buffer_imag : DATA_BUFFER_ARRAY;
    signal buffer_data_re, buffer_data_im       : DATA_BUFFER_ARRAY;
    
    -- Signals for controlling states
    signal state : STD_LOGIC_VECTOR(2 downto 0);
    
    constant S_IDLE     : STD_LOGIC_VECTOR(2 DOWNTO 0) := "000";
    constant S_REORDER  : STD_LOGIC_VECTOR(2 DOWNTO 0) := "001";
    constant S_COMPUTE  : STD_LOGIC_VECTOR(2 DOWNTO 0) := "011";
    constant S_OUTPUT   : STD_LOGIC_VECTOR(2 DOWNTO 0) := "010";

begin
    -- Instantiate sample_buffer
    sample_buffer_01: sample_buffer port map (
        clk => clk,
        reset => reset,
        sample_in => sample_in,
        sample_valid => sample_valid,
        buffer_data => buffer_data_re,
        buffer_valid => sample_buffer_valid
    );

    -- Instantiate 16 bit_reversors
    gen_bit_reverse: for i in 0 to 15 generate
        bit_rev: bit_reverse port map (
            index_in => bit_rev_addr_in(i),
            index_out => bit_rev_addr_out(i),
            valid_in => '1', -- for now. this will be updated
            valid_out => open
        );
    end generate;
    
    -- Instantiate 16 butterfly operators
    gen_butterfly: for i in 0 to 15 generate
        butter: butterfly_operator port map (
            a_re => a_re(i),
            a_im => a_im(i),
            b_re => b_re(i),
            b_im => b_im(i),
            w_re => w_re(i),
            w_im => w_im(i),
            a_out_re => a_out_re(i),
            a_out_im => a_out_im(i),
            b_out_re => b_out_re(i),
            b_out_im => b_out_im(i),
            valid_in => '1',
            valid_out => open
        );
    end generate;

    -- Instantiate 16 twiddle ROMs
    gen_twiddle: for i in 0 to 15 generate
        twiddle: twiddle_rom port map (
            stage => stage,
            index => index(i),
            w_re => w_re(i),
            w_im => w_im(i),
            valid_in => '1',
            valid_out => open
        );
    end generate;

    -- FSM for FFT computation
    process(clk, reset)
        variable temp_reverse : TEMP_REVERSE_DATA_ARRAY_TYPE;
        variable temp_index : TEMP_INDEX_DATA_ARRAY_TYPE;
    begin
        if reset = '1' then
            
        elsif rising_edge(clk) then
            case state is
                when S_IDLE =>
                    buffer_data_im <= (others => (others => '0'));
                    if sample_buffer_valid = '1' then
                        state <= S_REORDER;
                    end if;

                when S_REORDER =>
                    for i in 0 to 7 loop
                        for j in 0 to 15 loop
                            bit_rev_addr_in(0) <= TO_UNSIGNED((16 * i) + j, 8);
                            temp_reverse(j) := buffer_data_re(TO_INTEGER(TO_UNSIGNED(16 * i, 8) + j));
                            buffer_data_re(TO_INTEGER(TO_UNSIGNED(16 * i, 8) + j)) <= buffer_data_re(TO_INTEGER(bit_rev_addr_out(j)));
                            buffer_data_re(TO_INTEGER(bit_rev_addr_out(j))) <= temp_reverse(j);
                        end loop;                        
                    end loop;
                    
                when S_COMPUTE =>
                    if stage = 0 then
                        for i in 0 to 7 loop
                            for j in 0 to 15 loop
                                index(i) <= TO_UNSIGNED((16 * i) + j, 8);
                                temp_index(j) := TO_INTEGER(TO_UNSIGNED(16 * i, 8) + j) * 2;
                                a_re(j) <= buffer_data_re(temp_index(j));
                                a_im(j) <= buffer_data_im(temp_index(j));
                                
                                b_re(j) <= buffer_data_re(temp_index(j) + 1); -- for stage 1
                                b_im(j) <= buffer_data_im(temp_index(j) + 1);
                                
                                buffer_data_re(temp_index(j)) <= a_out_re(j);
                                buffer_data_im(temp_index(j)) <= a_out_im(j);
                                
                                buffer_data_re(temp_index(j) + 1) <= b_out_re(j);
                                buffer_data_im(temp_index(j) + 1) <= b_out_im(j);
                            end loop;
                        end loop;
                     end if;
                    
                    
                when S_OUTPUT =>
                    state <= S_IDLE;

                when others =>
                    state <= S_IDLE;
            end case;
        end if;
    end process;
end Behavioral;