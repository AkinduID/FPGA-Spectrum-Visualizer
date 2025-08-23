----------------------------------------------------------------------------------
-- Create Date: 26/09/2025 12:11:50 PM                                            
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
        sample_in       : IN  UNSIGNED(15 DOWNTO 0);
        sample_in_valid : IN STD_LOGIC;
        data_valid      : OUT STD_LOGIC;
        working_state   : OUT UNSIGNED(3 DOWNTO 0);
        frequencies_out : OUT FREQUENCY_DATA_ARRAY 
    );
end fft_core;

architecture Behavioral of fft_core is
    component butterfly_operator
        Port (
            a_re, a_im          : IN  SIGNED(15 DOWNTO 0);
            b_re, b_im          : IN  SIGNED(15 DOWNTO 0);
            w_re, w_im          : IN  SIGNED(7 DOWNTO 0);
            a_out_re, a_out_im  : OUT SIGNED(15 DOWNTO 0);
            b_out_re, b_out_im  : OUT SIGNED(15 DOWNTO 0)
        );
    end component;

    component mag_cal
        Port(
            x_re, x_im : IN  SIGNED(15 DOWNTO 0);
            mag        : OUT UNSIGNED(15 DOWNTO 0)
        );
    end component;
          
    -- Signals for buffer
    subtype BUFFER_DATA_TYPE is SIGNED(15 DOWNTO 0); 
    type DATA_BUFFER_ARRAY is ARRAY (0 TO 15) of BUFFER_DATA_TYPE;
    
    signal buffer_data_out : DATA_BUFFER_ARRAY := (others => (others => '0'));    
    signal buffer_re, buffer_im : DATA_BUFFER_ARRAY := (others => (others => '0'));
    
    -- For Butterfly Operator ------------------------------------------------------------------
    subtype BUTTERFLY_OPERATOR_TWIDDLE_DATA_TYPE is SIGNED(7 DOWNTO 0);
    type BUTTERFLY_INPUT_TWIDDLE_DATA_TYPE is ARRAY (0 to 7) of BUTTERFLY_OPERATOR_TWIDDLE_DATA_TYPE;

    subtype BUTTERFLY_OPERATOR_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type BUTTERFLY_INPUT_DATA_TYPE is ARRAY (0 to 7) of BUTTERFLY_OPERATOR_DATA_TYPE;
        
    subtype BUTTERFLY_OPERATOR_OUT_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type BUTTERFLY_OUTPUT_DATA_TYPE is ARRAY (0 to 7) of BUTTERFLY_OPERATOR_OUT_DATA_TYPE;
    
    -- Signals for Butterfly Operator    
    signal a_re, a_im, b_re, b_im   : BUTTERFLY_INPUT_DATA_TYPE;
    signal w_re, w_im               : BUTTERFLY_INPUT_TWIDDLE_DATA_TYPE;
    signal a_out_re, a_out_im       : BUTTERFLY_OUTPUT_DATA_TYPE;
    signal b_out_re, b_out_im       : BUTTERFLY_OUTPUT_DATA_TYPE; 
        
    -- For Magnitude Calculator ------------------------------------------------------------------
    subtype MAGNITUDE_INPUT_DATA_TYPE is SIGNED(15 DOWNTO 0);
    type MAGNITUDE_INPUT_DATA_ARRAY_TYPE is ARRAY (0 to 7) of MAGNITUDE_INPUT_DATA_TYPE;
   
    subtype MAGNITUDE_OUTPUT_DATA_TYPE is UNSIGNED(15 DOWNTO 0);
    type MAGNITUDE_OUTPUT_DATA_ARRAY_TYPE is ARRAY (0 to 7) of MAGNITUDE_OUTPUT_DATA_TYPE;
    
    -- For Magnitude Calculator
    signal mag_x_re, mag_x_im   : MAGNITUDE_INPUT_DATA_ARRAY_TYPE;
    signal mag_out              : MAGNITUDE_OUTPUT_DATA_ARRAY_TYPE; 

    -- State machine
    type STATE_TYPE is (IDLE, REORDER, STAGE_0_IN, STAGE_0_OUT, STAGE_1_IN, STAGE_1_OUT, STAGE_2_IN, STAGE_2_OUT, STAGE_3_IN, STAGE_3_OUT, MAG_CALC);
    signal state : STATE_TYPE := IDLE;
    signal counter : INTEGER range 0 to 15 := 0;

    -- Twiddle factors for N=16, step=16 (e^-j2?j/16, j=0 to 8) in Q1.7
    constant TWIDDLE_REAL : TWIDDLE_ARRAY := (
        TO_SIGNED(127, 8),  -- cos(0?/8)
        TO_SIGNED(90, 8),   -- cos(2?/8)
        TO_SIGNED(0, 8),    -- cos(4?/8)
        TO_SIGNED(-90, 8),  -- cos(6?/8)
        TO_SIGNED(-127, 8), -- cos(8?/8)
        TO_SIGNED(-90, 8),  -- cos(10?/8)
        TO_SIGNED(0, 8),    -- cos(12?/8)
        TO_SIGNED(90, 8)    -- cos(14?/8)
    );
    constant TWIDDLE_IMAG : TWIDDLE_ARRAY := (
        TO_SIGNED(0, 8),    -- -sin(0?/8)
        TO_SIGNED(-90, 8),  -- -sin(2?/8)
        TO_SIGNED(-127, 8), -- -sin(4?/8)
        TO_SIGNED(-90, 8),  -- -sin(6?/8)
        TO_SIGNED(0, 8),    -- -sin(8?/8)
        TO_SIGNED(90, 8),   -- -sin(10?/8)
        TO_SIGNED(127, 8),  -- -sin(12?/8)
        TO_SIGNED(90, 8)    -- -sin(14?/8)
    );
    
begin
    -- Instantiate 8 butterfly operators
    gen_butterfly: for i in 0 TO 7 generate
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
            b_out_im => b_out_im(i)
        );
    end generate;    
    
    -- Instantiate 8 magnitude calculators
    gen_mag_cal: for i in 0 TO 7 generate
        mag: mag_cal port map (
            x_re => mag_x_re(i),
            x_im => mag_x_im(i),
            mag => mag_out(i)
        );
    end generate;
    
    -- FFT Processing with State Machine
    process(clk, reset)
        variable temp_index : INTEGER range 0 to 15;
        variable op_index       : INTEGER range 0 TO 7;
        variable stage: UNSIGNED(1 DOWNTO 0);
        variable index: UNSIGNED(2 DOWNTO 0);
    begin
        if reset = '1' then
            buffer_data_out <= (others => (others => '0'));
            buffer_re <= (others => (others => '0'));
            buffer_im <= (others => (others => '0'));
            state <= IDLE;
            counter <= 0;
            working_state <= TO_UNSIGNED(0, 4);
            frequencies_out <= (others => (others => '0'));
            data_valid <= '0';
        elsif rising_edge(clk) then
            case state is
                when IDLE =>
                    if sample_in_valid = '1' then
                        working_state <= TO_UNSIGNED(1, 4);
                        buffer_data_out(1 TO 15) <= buffer_data_out(0 TO 14);
                        buffer_data_out(0) <= RESIZE(SIGNED(sample_in), 16) - TO_SIGNED(32768, 16);
                        state <= REORDER;
                    end if;

                when REORDER =>
                    working_state <= TO_UNSIGNED(2, 4);
                    -- Bit-reversal reordering
                    buffer_re(0) <= buffer_data_out(0);     -- 0000 => 0000 0
                    buffer_re(8) <= buffer_data_out(1);     -- 0001 => 1000 8
                    buffer_re(4) <= buffer_data_out(2);     -- 0010 => 0100 4
                    buffer_re(12) <= buffer_data_out(3);    -- 0011 => 1100 12
                    buffer_re(2) <= buffer_data_out(4);     -- 0100 => 0010 2
                    buffer_re(10) <= buffer_data_out(5);    -- 0101 => 1010 10
                    buffer_re(6) <= buffer_data_out(6);     -- 0110 => 0110 6
                    buffer_re(14) <= buffer_data_out(7);    -- 0111 => 1110 14
                    buffer_re(1) <= buffer_data_out(8);     -- 1000 => 0001 1
                    buffer_re(9) <= buffer_data_out(9);     -- 1001 => 1001 9
                    buffer_re(5) <= buffer_data_out(10);    -- 1010 => 0101 5
                    buffer_re(13) <= buffer_data_out(11);   -- 1011 => 1101 13
                    buffer_re(3) <= buffer_data_out(12);    -- 1100 => 0011 3
                    buffer_re(11) <= buffer_data_out(13);   -- 1101 => 1011 11
                    buffer_re(7) <= buffer_data_out(14);    -- 1110 => 0111 7
                    buffer_re(15) <= buffer_data_out(15);   -- 1111 => 1111 15
                    
                    state <= STAGE_0_IN;

                when STAGE_0_IN => 
                    working_state <= TO_UNSIGNED(3, 4);  
                                     
                    stage := TO_UNSIGNED(0, 2);
                    for i in 0 to 7 loop
                        index := TO_UNSIGNED(0, 3);
                        temp_index := i * 2; 
                                               
                        a_re(i) <= buffer_re(temp_index);
                        a_im(i) <= buffer_im(temp_index);
                        
                        w_re(i) <= TWIDDLE_REAL(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                        w_im(i) <= TWIDDLE_IMAG(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                        
                        b_re(i) <= buffer_re(temp_index + 1);
                        b_im(i) <= buffer_im(temp_index + 1);                                                  
                    end loop;
                    state <= STAGE_0_OUT;
                    
                when STAGE_0_OUT =>
                        working_state <= TO_UNSIGNED(4, 4); 
                        
                        for i in 0 to 7 loop
                            temp_index := i * 2;           
                            buffer_re(temp_index) <= a_out_re(i);
                            buffer_im(temp_index) <= a_out_im(i);
                            
                            buffer_re(temp_index + 1) <= b_out_re(i);
                            buffer_im(temp_index + 1) <= b_out_im(i);                            
                        end loop;    
                        state <= STAGE_1_IN;
                        
                when STAGE_1_IN =>
                    working_state <= TO_UNSIGNED(5, 4);
                
                    stage := TO_UNSIGNED(1, 2);
                    for i in 0 to 3 loop
                        for j in 0 to 1 loop                            
                            op_index := TO_INTEGER(TO_UNSIGNED(2 * i + j, 3));                          
                            index := TO_UNSIGNED(j , 3);
                            temp_index := i * 4 + j;
                            
                            a_re(op_index) <= buffer_re(temp_index);
                            a_im(op_index) <= buffer_im(temp_index);
                            
                            w_re(i) <= TWIDDLE_REAL(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                            w_im(i) <= TWIDDLE_IMAG(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                            
                            b_re(op_index) <= buffer_re(temp_index + 2);
                            b_im(op_index) <= buffer_im(temp_index + 2);                                                                      
                        end loop;
                    end loop;                    
                    state <= STAGE_1_OUT;
                    
                when STAGE_1_OUT =>
                    working_state <= TO_UNSIGNED(6, 4);
                    
                    for i in 0 to 3 loop
                        for j in 0 to 1 loop                            
                            op_index := TO_INTEGER(TO_UNSIGNED(2 * i + j, 3));                  
                            temp_index := i * 4 + j;
                            
                            buffer_re(temp_index) <= a_out_re(op_index);
                            buffer_im(temp_index) <= a_out_im(op_index);
                            
                            buffer_re(temp_index + 2) <= b_out_re(op_index);
                            buffer_im(temp_index + 2) <= b_out_im(op_index);                                            
                        end loop;
                    end loop;                        
                    state <= STAGE_2_IN;
                        
                when STAGE_2_IN =>
                    working_state <= TO_UNSIGNED(7, 4);
                    
                    stage := TO_UNSIGNED(2, 2);
                    for i in 0 to 1 loop
                        for j in 0 to 3 loop                            
                            op_index := TO_INTEGER(TO_UNSIGNED(4 * i + j, 3));                          
                            index := TO_UNSIGNED(j , 3);
                            temp_index := i * 8 + j;
                            
                            a_re(op_index) <= buffer_re(temp_index);
                            a_im(op_index) <= buffer_im(temp_index);
                           
                            w_re(i) <= TWIDDLE_REAL(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                            w_im(i) <= TWIDDLE_IMAG(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                            
                            b_re(op_index) <= buffer_re(temp_index + 4);
                            b_im(op_index) <= buffer_im(temp_index + 4);                                            
                        end loop;
                    end loop;                     
                    state <= STAGE_2_OUT;
                    
                when STAGE_2_OUT =>
                        working_state <= TO_UNSIGNED(8, 4);
                        
                        for i in 0 to 1 loop
                            for j in 0 to 3 loop                                
                                op_index := TO_INTEGER(TO_UNSIGNED(4 * i + j, 3));                     
                                temp_index := i * 8 + j;                                
                                
                                buffer_re(temp_index) <= a_out_re(op_index);
                                buffer_im(temp_index) <= a_out_im(op_index);
                                
                                buffer_re(temp_index + 4) <= b_out_re(op_index);
                                buffer_im(temp_index + 4) <= b_out_im(op_index);
                                                
                            end loop;
                        end loop;                        
                        state <= STAGE_3_IN;
                        
                when STAGE_3_IN =>
                    working_state <= TO_UNSIGNED(9, 4);
                    
                    stage := TO_UNSIGNED(3, 2);
                    for i in 0 to 7 loop
                        index := TO_UNSIGNED(i, 3);
                        
                        a_re(i) <= buffer_re(i);
                        a_im(i) <= buffer_im(i);
                        
                        w_re(i) <= TWIDDLE_REAL(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                        w_im(i) <= TWIDDLE_IMAG(TO_INTEGER(SHIFT_LEFT(index, TO_INTEGER(3 - stage))));
                        
                        b_re(i) <= buffer_re(i + 8);
                        b_im(i) <= buffer_im(i + 8);                        
                            
                    end loop;                    
                    state <= STAGE_3_OUT;
                    
                when STAGE_3_OUT =>
                    working_state <= TO_UNSIGNED(10, 4);
                    
                    for i in 0 to 7 loop                        
                        
                        buffer_re(i) <= a_out_re(i);
                        buffer_im(i) <= a_out_im(i);
                        
                        buffer_re(i + 8) <= b_out_re(i);
                        buffer_im(i + 8) <= b_out_im(i);
                            
                    end loop;                    
                    state <= MAG_CALC;
                        
                when MAG_CALC =>
                    working_state <= TO_UNSIGNED(11, 4);
                    
                    for i in 0 to 7 loop
                        mag_x_re(i) <= buffer_re(i);
                        mag_x_im(i) <= buffer_im(i);
                        frequencies_out(i) <= mag_out(i);
                    end loop;
                    state <= IDLE;
            end case;
        end if;
    end process;

end Behavioral;