library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.fft_sys_pkg.ALL;

entity vga_visualizer is
    Port (
        clk_100     : in STD_LOGIC;
        rst         : in STD_LOGIC;
        spectrum_data  : in t_scaled_array;
        spectrum_valid : in STD_LOGIC;
        vga_hs      : out STD_LOGIC;
        vga_vs      : out STD_LOGIC;
        vga_r       : out STD_LOGIC_VECTOR (3 downto 0);
        vga_g       : out STD_LOGIC_VECTOR (3 downto 0);
        vga_b       : out STD_LOGIC_VECTOR (3 downto 0)
    );
end vga_visualizer;

architecture Behavioral of vga_visualizer is

    signal clk_2       : std_logic := '0';
    signal pixel_clock : std_logic := '0';
    signal h_cnt : unsigned(9 downto 0) := (others => '0');
    signal v_cnt : unsigned(9 downto 0) := (others => '0');

    -- Buffers
    signal shadow_buffer : t_scaled_array := (others => 0);
    signal frame_buffer  : t_scaled_array := (others => 0);

    signal smooth_idx : integer range 0 to 31 := 0;

    -- Frame Skip Counter: Used to slow down the entire physics engine
    -- 0 to 2 means we update physics once every 3 frames (20Hz effective)
    signal frame_skip : integer range 0 to 2 := 0;

begin

    process(clk_100, rst)
    begin
        if rst = '1' then clk_2 <= '0';
        elsif rising_edge(clk_100) then clk_2 <= not clk_2; end if;
    end process;

    process(clk_2, rst)
    begin
        if rst = '1' then pixel_clock <= '0';
        elsif rising_edge(clk_2) then pixel_clock <= not pixel_clock; end if;
    end process;

    process(clk_100)
    begin
        if rising_edge(clk_100) then
            if rst = '1' then
                shadow_buffer <= (others => 0);
            elsif spectrum_valid = '1' then
                for i in 0 to 31 loop
                    -- Instant Attack: If input is louder, grab it immediately
                    if spectrum_data(i) >= shadow_buffer(i) then
                        shadow_buffer(i) <= spectrum_data(i);
                    else
                        -- SLOW INPUT DECAY:
                        -- Holds the peak for a long time to stabilize the jittery FFT
                        if shadow_buffer(i) > 1 then
                            shadow_buffer(i) <= shadow_buffer(i) - 1;
                        else
                            shadow_buffer(i) <= 0;
                        end if;
                    end if;
                end loop;
            end if;
        end if;
    end process;

    -- VGA Sync Logic
    vga_hs <= '0' when (h_cnt >= 656 and h_cnt < 752) else '1';
    vga_vs <= '0' when (v_cnt >= 490 and v_cnt < 492) else '1';

    control: process(pixel_clock, rst)
        variable bar_height : integer range 0 to 479;
        variable bin_index  : integer;
        variable bar_x_pos  : integer;
        variable region     : integer;
        variable offset     : integer;
        variable color_val  : unsigned(3 downto 0);

        -- SETTINGS FOR SMOOTHNESS
        -- Reduced MAX_RISE for liquid upward motion
        constant MAX_RISE : integer := 3;

    begin
        if rst = '1' then
            h_cnt <= (others => '0'); v_cnt <= (others => '0');
            vga_r <= (others => '0'); vga_g <= (others => '0'); vga_b <= (others => '0');
            smooth_idx <= 0;
            frame_skip <= 0;
        elsif rising_edge(pixel_clock) then

            -- PHYSICS ENGINE (Run once per frame during Vertical Blanking)
            if v_cnt >= 480 then

                -- FRAME RATE REDUCTION: Only update physics when frame_skip is 0
                -- This slows down the animation speed to 20 FPS (60 / 3)
                if frame_skip = 0 then
                    if smooth_idx < 32 then

                        -- 1. RISING LOGIC (Liquid Rise)
                        if shadow_buffer(smooth_idx) > frame_buffer(smooth_idx) then
                            if (shadow_buffer(smooth_idx) - frame_buffer(smooth_idx)) > MAX_RISE then
                                frame_buffer(smooth_idx) <= frame_buffer(smooth_idx) + MAX_RISE;
                            else
                                frame_buffer(smooth_idx) <= shadow_buffer(smooth_idx);
                            end if;

                        -- 2. FALLING LOGIC (Gravity)
                        else
                            if frame_buffer(smooth_idx) > 2 then
                                frame_buffer(smooth_idx) <= frame_buffer(smooth_idx) - 2;
                            else
                                frame_buffer(smooth_idx) <= 0;
                            end if;
                        end if;

                        smooth_idx <= smooth_idx + 1;
                    end if;
                else
                    smooth_idx <= 0; -- Reset index if skipping frame
                end if;

                -- Frame Counter Management
                if v_cnt = 481 and h_cnt = 0 then
                     if frame_skip < 2 then
                        frame_skip <= frame_skip + 1;
                     else
                        frame_skip <= 0;
                     end if;

                     -- Reset index at end of frame processing
                     if frame_skip = 0 then smooth_idx <= 0; end if;
                end if;

            end if;

            -- DRAWING LOGIC
            if (h_cnt < 640 and v_cnt < 480) then

                bin_index := to_integer(h_cnt) / 20;
                bar_x_pos := to_integer(h_cnt) mod 20;

                if bin_index > 31 then bin_index := 31; end if;

                -- HEIGHT SCALING: 75%
                -- Helps keep bars within the screen
                bar_height := frame_buffer(bin_index);

                -- Draw Bar with Gaps
                if bar_x_pos < 18 then
                    if v_cnt <= 479 and v_cnt > (479 - bar_height) then
                        -- Gradient Color
                        region := to_integer(h_cnt) / 128;
                        offset := to_integer(h_cnt) mod 128;
                        color_val := to_unsigned(offset / 8, 4);

                        case region is
                            when 0 => vga_r <= X"F"; vga_g <= std_logic_vector(color_val); vga_b <= X"0";
                            when 1 => vga_r <= std_logic_vector(15 - color_val); vga_g <= X"F"; vga_b <= X"0";
                            when 2 => vga_r <= X"0"; vga_g <= X"F"; vga_b <= std_logic_vector(color_val);
                            when 3 => vga_r <= X"0"; vga_g <= std_logic_vector(15 - color_val); vga_b <= X"F";
                            when others => vga_r <= std_logic_vector(color_val); vga_g <= X"0"; vga_b <= X"F";
                        end case;
                    else
                        vga_r <= X"0"; vga_g <= X"0"; vga_b <= X"0";
                    end if;
                else
                    vga_r <= X"0"; vga_g <= X"0"; vga_b <= X"0";
                end if;
            else
                vga_r <= X"0"; vga_g <= X"0"; vga_b <= X"0";
            end if;

            -- Counter Update
            if h_cnt < 799 then h_cnt <= h_cnt + 1;
            else h_cnt <= (others => '0');
                if v_cnt < 524 then v_cnt <= v_cnt + 1; else v_cnt <= (others => '0'); end if;
            end if;
        end if;
    end process;

end Behavioral;
