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
    signal clk_div      : unsigned(1 downto 0) := (others => '0');
    signal pixel_clock  : std_logic;
    signal h_cnt : unsigned(9 downto 0) := (others => '0');
    signal v_cnt : unsigned(9 downto 0) := (others => '0');

    -- display_buffer latches spectrum_data once per frame to prevent tearing
    signal display_buffer : t_scaled_array := (others => 0);

begin

    -- 25MHz pixel clock generation
    process(clk_100, rst)
    begin
        if rst = '1' then clk_div <= (others => '0');
        elsif rising_edge(clk_100) then clk_div <= clk_div + 1; end if;
    end process;
    pixel_clock <= clk_div(1);

    vga_hs <= '0' when (h_cnt >= 656 and h_cnt < 752) else '1';
    vga_vs <= '0' when (v_cnt >= 490 and v_cnt < 492) else '1';

    process(pixel_clock, rst)
        variable bin_index  : integer range 0 to 31;
        variable bar_x_pos  : integer range 0 to 19;
        variable bar_y_pos  : integer range 0 to 19;
        variable bar_height : integer range 0 to 479;
    begin
        if rst = '1' then
            h_cnt <= (others => '0'); v_cnt <= (others => '0');
            display_buffer <= (others => 0);
        elsif rising_edge(pixel_clock) then
            
            -- Latch new data only during vertical blanking
            if (v_cnt = 480 and h_cnt = 0) then
                display_buffer <= spectrum_data;
            end if;

            -- Default: Background Black
            vga_r <= X"0"; vga_g <= X"0"; vga_b <= X"0";

            if (h_cnt < 640 and v_cnt < 480) then
                bin_index  := to_integer(h_cnt) / 20; -- 32 bins
                bar_x_pos  := to_integer(h_cnt) mod 20;
                bar_y_pos  := to_integer(v_cnt) mod 15; -- Vertical segment gap
                bar_height := display_buffer(bin_index);

                -- 1. Create horizontal gaps between bars (2 pixels)
                -- 2. Create vertical gaps between segments (3 pixels)
                -- 3. Only draw if current v_cnt is within the bar_height
                if (bar_x_pos < 18) and (bar_y_pos < 12) then
                    if v_cnt > (479 - bar_height) then
                        
                        -- RAINBOW GRADIENT LOGIC (Mapping bin_index to colors)
                        -- Bin 0-6: Purple/Pink, 7-12: Red/Orange, 13-18: Yellow/Green, etc.
                        if bin_index < 4 then      -- Purple
                            vga_r <= X"8"; vga_g <= X"0"; vga_b <= X"F";
                        elsif bin_index < 8 then  -- Pink
                            vga_r <= X"F"; vga_g <= X"0"; vga_b <= X"8";
                        elsif bin_index < 12 then -- Red
                            vga_r <= X"F"; vga_g <= X"0"; vga_b <= X"0";
                        elsif bin_index < 16 then -- Orange
                            vga_r <= X"F"; vga_g <= X"8"; vga_b <= X"0";
                        elsif bin_index < 20 then -- Yellow
                            vga_r <= X"F"; vga_g <= X"F"; vga_b <= X"0";
                        elsif bin_index < 24 then -- Green
                            vga_r <= X"0"; vga_g <= X"F"; vga_b <= X"0";
                        elsif bin_index < 28 then -- Cyan
                            vga_r <= X"0"; vga_g <= X"F"; vga_b <= X"F";
                        else                      -- Blue
                            vga_r <= X"0"; vga_g <= X"0"; vga_b <= X"F";
                        end if;
                    end if;
                end if;
            end if;

            -- Counter Update
            if h_cnt < 799 then h_cnt <= h_cnt + 1;
            else h_cnt <= (others => '0');
                if v_cnt < 524 then v_cnt <= v_cnt + 1; else v_cnt <= (others => '0'); end if;
            end if;
        end if;
    end process;
end Behavioral;