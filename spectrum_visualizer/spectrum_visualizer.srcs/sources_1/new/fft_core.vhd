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
        clk             : IN  STD_LOGIC;
        reset           : IN  STD_LOGIC;
        sample_in       : IN  UNSIGNED(7 DOWNTO 0);
        sample_valid    : IN  STD_LOGIC;
        band_out        : OUT BAND_DATA_ARRAY_TYPE;
        valid_out       : OUT STD_LOGIC
    );
end fft_core;

architecture Behavioral of fft_core is
    -- Components
    component sample_buffer
        Port (
            clk          : IN  STD_LOGIC;
            reset        : IN  STD_LOGIC;
            sample_in    : IN  UNSIGNED(7 DOWNTO 0);
            sample_valid : IN  STD_LOGIC;
            buffer_valid : OUT STD_LOGIC;
            buffer_data  : OUT DATA_BUFFER_ARRAY
        );
    end component;

    component bit_reverse
        Port (
            valid_in  : IN  STD_LOGIC;
            index_in  : IN  UNSIGNED(7 DOWNTO 0);
            index_out : OUT UNSIGNED(7 DOWNTO 0);
            valid_out : OUT STD_LOGIC
        );
    end component;

    component butterfly_operator
        Port (
            a_re, a_im          : IN  SIGNED(15 DOWNTO 0);
            b_re, b_im          : IN  SIGNED(15 DOWNTO 0);
            w_re, w_im          : IN  SIGNED(7 DOWNTO 0);
            valid_in            : IN  STD_LOGIC;
            a_out_re, a_out_im  : OUT SIGNED(15 DOWNTO 0);
            b_out_re, b_out_im  : OUT SIGNED(15 DOWNTO 0);
            valid_out           : OUT STD_LOGIC
        );
    end component;

    component twiddle_rom
        Port (
            stage       : IN  UNSIGNED(2 DOWNTO 0);
            index       : IN  UNSIGNED(6 DOWNTO 0);
            valid_in    : IN  STD_LOGIC;
            w_re, w_im  : OUT SIGNED(7 DOWNTO 0);
            valid_out   : OUT STD_LOGIC
        );
    end component;

    component mag_cal
        Port(
            x_re, x_im : IN  SIGNED(15 DOWNTO 0);
            mag        : OUT UNSIGNED(7 DOWNTO 0)
        );
    end component;
    
    -- Signals for bit reverse
    signal bit_rev_addr_in, bit_rev_addr_out    : ADDRESS_DATA_ARRAY;
    
    -- Signals for butterfly operators
    signal a_re, a_im, b_re, b_im   : BUTTERFLY_INPUT_DATA_TYPE;
    signal w_re, w_im               : BUTTERFLY_INPUT_TWIDDLE_DATA_TYPE;
    signal a_out_re, a_out_im       : BUTTERFLY_OUTPUT_DATA_TYPE;
    signal b_out_re, b_out_im       : BUTTERFLY_OUTPUT_DATA_TYPE; 
    
    -- Signals for twiddle rom
    signal stage : UNSIGNED(2 DOWNTO 0); -- 0 to 7
    signal index : TWIDDLE_INDEX_DATA_ARRAY_TYPE;
    
    -- Signals for sample buffer
    signal sample_buffer_valid                  : STD_LOGIC;
    signal buffer_real, buffer_imag             : DATA_BUFFER_ARRAY;
    signal temp_buffer_real, temp_buffer_imag   : DATA_BUFFER_ARRAY;
    signal buffer_data_re, buffer_data_im       : DATA_BUFFER_ARRAY;
    signal buffer_data_out                      : DATA_BUFFER_ARRAY;
    
    -- Signals for magnitude calculations
    signal mag_x_re, mag_x_im   : MAGNITUDE_INPUT_DATA_ARRAY_TYPE;
    signal mag_out              : MAGNITUDE_OUTPUT_DATA_ARRAY_TYPE;
           
    constant S_IDLE     : STD_LOGIC_VECTOR(1 DOWNTO 0) := "00";
    constant S_REORDER  : STD_LOGIC_VECTOR(1 DOWNTO 0) := "01";
    constant S_COMPUTE  : STD_LOGIC_VECTOR(1 DOWNTO 0) := "11";
    constant S_OUTPUT   : STD_LOGIC_VECTOR(1 DOWNTO 0) := "10";

begin
    -- Instantiate sample_buffer
    sample_buffer_01: sample_buffer port map (
        clk => clk,
        reset => reset,
        sample_in => sample_in,
        sample_valid => sample_valid,
        buffer_data => buffer_data_out,
        buffer_valid => sample_buffer_valid
    );

    -- Instantiate 16 bit_reversors
    gen_bit_reverse: for i in 0 TO 15 generate
        bit_rev: bit_reverse port map (
            index_in => bit_rev_addr_in(i),
            index_out => bit_rev_addr_out(i),
            valid_in => '1', -- for now. this will be updated
            valid_out => open
        );
    end generate;
    
    -- Instantiate 16 butterfly operators
    gen_butterfly: for i in 0 TO 15 generate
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
    gen_twiddle: for i in 0 TO 15 generate
        twiddle: twiddle_rom port map (
            stage => stage,
            index => index(i),
            w_re => w_re(i),
            w_im => w_im(i),
            valid_in => '1',
            valid_out => open
        );
    end generate;

    -- Instantiate 16 magnitude calculators
    gen_mag_cal: for i in 0 TO 15 generate
        mag: mag_cal port map (
            x_re => mag_x_re(i),
            x_im => mag_x_im(i),
            mag => mag_out(i)
        );
    end generate;
    
    -- FSM for FFT computation
    process(clk, reset)
        variable temp_reverse   : TEMP_REVERSE_DATA_ARRAY_TYPE;
        variable temp_index     : TEMP_INDEX_DATA_ARRAY_TYPE;
        variable step_size      : INTEGER range 0 TO 255;
        variable op_index       : INTEGER range 0 TO 15; 
        
        variable temp_sum       : INTEGER range 0 TO  4095 := 0;
        variable temp_band_out  : BAND_DATA_ARRAY_TYPE := (others => (others => '0'));     
        variable frequencies    : FREQUENCY_DATA_ARRAY; 
        variable state          : STD_LOGIC_VECTOR(1 downto 0);
    begin
        if reset = '1' then
            
        else
            case state is
                when S_IDLE =>
                    buffer_data_im <= (others => (others => '0'));
                    if sample_buffer_valid = '1' then
                        buffer_data_re <= buffer_data_out;
                        state := S_REORDER;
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
                    ------------------------------- STAGE 00 -------------------------------------
                    stage <= TO_UNSIGNED(0, 3);
                    step_size := 1;
                    
                    for i in 0 to 7 loop
                        for j in 0 to 15 loop
                        
                            op_index := j;
                            index(op_index) <= TO_UNSIGNED((16 * i) + j, 8);
                            temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(16 * i, 8) + j) * 2;
                            
                            a_re(op_index) <= buffer_data_re(temp_index(op_index));
                            a_im(op_index) <= buffer_data_im(temp_index(op_index));
                            
                            b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                            b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                            
                            buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                            buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                            
                            buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                            buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                            
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 01 -------------------------------------
                    stage <= TO_UNSIGNED(1, 3);
                    step_size := 2;
                    
                    for i in 0 to 7 loop
                        for j in 0 to 7 loop
                            for k in 0 to 1 loop
                            
                                op_index := TO_INTEGER(TO_UNSIGNED(2 * j + k, 4));                          
                                index(op_index) <= TO_UNSIGNED(k + (16 * i) + (j * 2), 8);
                                temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(32 * i + j * 4, 8) + k);
                                
                                a_re(op_index) <= buffer_data_re(temp_index(op_index));
                                a_im(op_index) <= buffer_data_im(temp_index(op_index));
                                
                                b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                                b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                                
                                buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                                buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                                
                                buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                                buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                            
                            end loop;
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 02 -------------------------------------
                    stage <= TO_UNSIGNED(2, 3);
                    step_size := 4;
                    
                    for i in 0 to 7 loop
                        for j in 0 to 3 loop
                            for k in 0 to 3 loop
                            
                                op_index := TO_INTEGER(TO_UNSIGNED(4 * j + k, 4));                          
                                index(op_index) <= TO_UNSIGNED(k + (16 * i) + (j * 4), 8);
                                temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(32 * i + j * 8, 8) + k);
                                
                                a_re(op_index) <= buffer_data_re(temp_index(op_index));
                                a_im(op_index) <= buffer_data_im(temp_index(op_index));
                                
                                b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                                b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                                
                                buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                                buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                                
                                buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                                buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                                
                            end loop;
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 03 -------------------------------------
                    stage <= TO_UNSIGNED(3, 3);
                    step_size := 8;
                    
                    for i in 0 to 7 loop
                        for j in 0 to 1 loop
                            for k in 0 to 7 loop
                            
                                op_index := TO_INTEGER(TO_UNSIGNED(8 * j + k, 4));                          
                                index(op_index) <= TO_UNSIGNED(k + (16 * i) + (j * 8), 8);
                                temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(32 * i + j * 16, 8) + k);
                                
                                a_re(op_index) <= buffer_data_re(temp_index(op_index));
                                a_im(op_index) <= buffer_data_im(temp_index(op_index));
                                
                                b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                                b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                                
                                buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                                buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                                
                                buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                                buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                            
                            end loop;
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 04 -------------------------------------
                    stage <= TO_UNSIGNED(4, 3);
                    step_size := 16;
                    
                    for i in 0 to 7 loop
                        for j in 0 to 15 loop
                        
                            op_index := TO_INTEGER(TO_UNSIGNED((16 * i + j) MOD 16, 4));                          
                            index(op_index) <= TO_UNSIGNED(j + (16 * i), 8);
                            temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(32 * i + j, 8));
                            
                            a_re(op_index) <= buffer_data_re(temp_index(op_index));
                            a_im(op_index) <= buffer_data_im(temp_index(op_index));
                            
                            b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                            b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                            
                            buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                            buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                            
                            buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                            buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                        
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 05 -------------------------------------
                    stage <= TO_UNSIGNED(5, 3);
                    step_size := 32;
                    
                    for i in 0 to 3 loop
                        for j in 0 to 1 loop
                            for k in 0 to 15 loop
                            
                                op_index := k;                         
                                index(op_index) <= TO_UNSIGNED(k + (16 * j) + (i * 32), 8);
                                temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(i * 64 + j * 16, 8) + k);
                                
                                a_re(op_index) <= buffer_data_re(temp_index(op_index));
                                a_im(op_index) <= buffer_data_im(temp_index(op_index));
                                
                                b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                                b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                                
                                buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                                buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                                
                                buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                                buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                            
                            end loop;
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 06 -------------------------------------
                    stage <= TO_UNSIGNED(6, 3);
                    step_size := 64;
                    
                    for i in 0 to 1 loop
                        for j in 0 to 4 loop
                            for k in 0 to 15 loop
                            
                                op_index := k;                        
                                index(op_index) <= TO_UNSIGNED(k + (64 * i) + (j * 16), 8);
                                temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(128 * i + j * 16, 8) + k);
                                
                                a_re(op_index) <= buffer_data_re(temp_index(op_index));
                                a_im(op_index) <= buffer_data_im(temp_index(op_index));
                                
                                b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                                b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                                
                                buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                                buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                                
                                buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                                buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                            
                            end loop;
                        end loop;
                    end loop;
                    
                    ------------------------------- STAGE 07 -------------------------------------
                    stage <= TO_UNSIGNED(7, 3);
                    step_size := 128;
                    
                    for i in 0 to 7 loop
                        for j in 0 to 15 loop
                        
                            op_index := j;                         
                            index(op_index) <= TO_UNSIGNED(j + i * 16, 8);
                            temp_index(op_index) := TO_INTEGER(TO_UNSIGNED(j + i * 16, 8));
                            
                            a_re(op_index) <= buffer_data_re(temp_index(op_index));
                            a_im(op_index) <= buffer_data_im(temp_index(op_index));
                            
                            b_re(op_index) <= buffer_data_re(temp_index(op_index) + step_size);
                            b_im(op_index) <= buffer_data_im(temp_index(op_index) + step_size);
                            
                            buffer_data_re(temp_index(op_index)) <= a_out_re(op_index);
                            buffer_data_im(temp_index(op_index)) <= a_out_im(op_index);
                            
                            buffer_data_re(temp_index(op_index) + step_size) <= b_out_re(op_index);
                            buffer_data_im(temp_index(op_index) + step_size) <= b_out_im(op_index);
                            
                        end loop;
                    end loop;
                    
                    state := S_OUTPUT;
                    
                when S_OUTPUT =>
                    for i in 0 to 127 loop
                        op_index := i MOD 16;
                        
                        mag_x_re(op_index) <= buffer_data_re(i);
                        mag_x_im(op_index) <= buffer_data_im(i);
                        
                        frequencies(i) := mag_out(i mod 16);                        
                    end loop; 
                        
                    for i in 0 to 7 loop
                        for j in 0 to 15 loop
                            temp_sum := temp_sum + TO_INTEGER(frequencies(i * 8 + j));
                        end loop;
                        temp_band_out(i) := TO_UNSIGNED( temp_sum / 512 , 3);
                    end loop;
                    
                    band_out <= temp_band_out;
                    valid_out <= '1';       
                    state := S_IDLE;

                when others =>
                    state := S_IDLE;
            end case;
        end if;
    end process;
end Behavioral;