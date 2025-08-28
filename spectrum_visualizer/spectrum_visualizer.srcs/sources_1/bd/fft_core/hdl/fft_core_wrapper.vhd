--Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2018.2 (win64) Build 2258646 Thu Jun 14 20:03:12 MDT 2018
--Date        : Thu Nov 20 19:07:35 2025
--Host        : LAPTOP-J35T7GK2 running 64-bit major release  (build 9200)
--Command     : generate_target fft_core_wrapper.bd
--Design      : fft_core_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity fft_core_wrapper is
  port (
    aclk_0 : in STD_LOGIC;
    m_axis_data_tdata_0 : out STD_LOGIC_VECTOR ( 31 downto 0 );
    m_axis_data_tlast_0 : out STD_LOGIC;
    m_axis_data_tready_0 : in STD_LOGIC;
    m_axis_data_tvalid_0 : out STD_LOGIC;
    s_axis_config_tdata_0 : in STD_LOGIC_VECTOR ( 7 downto 0 );
    s_axis_config_tready_0 : out STD_LOGIC;
    s_axis_config_tvalid_0 : in STD_LOGIC;
    s_axis_data_tdata_0 : in STD_LOGIC_VECTOR ( 31 downto 0 );
    s_axis_data_tlast_0 : in STD_LOGIC;
    s_axis_data_tready_0 : out STD_LOGIC;
    s_axis_data_tvalid_0 : in STD_LOGIC
  );
end fft_core_wrapper;

architecture STRUCTURE of fft_core_wrapper is
  component fft_core is
  port (
    s_axis_data_tdata_0 : in STD_LOGIC_VECTOR ( 31 downto 0 );
    s_axis_data_tlast_0 : in STD_LOGIC;
    s_axis_data_tready_0 : out STD_LOGIC;
    s_axis_data_tvalid_0 : in STD_LOGIC;
    s_axis_config_tdata_0 : in STD_LOGIC_VECTOR ( 7 downto 0 );
    s_axis_config_tready_0 : out STD_LOGIC;
    s_axis_config_tvalid_0 : in STD_LOGIC;
    aclk_0 : in STD_LOGIC;
    m_axis_data_tdata_0 : out STD_LOGIC_VECTOR ( 31 downto 0 );
    m_axis_data_tlast_0 : out STD_LOGIC;
    m_axis_data_tready_0 : in STD_LOGIC;
    m_axis_data_tvalid_0 : out STD_LOGIC
  );
  end component fft_core;
begin
fft_core_i: component fft_core
     port map (
      aclk_0 => aclk_0,
      m_axis_data_tdata_0(31 downto 0) => m_axis_data_tdata_0(31 downto 0),
      m_axis_data_tlast_0 => m_axis_data_tlast_0,
      m_axis_data_tready_0 => m_axis_data_tready_0,
      m_axis_data_tvalid_0 => m_axis_data_tvalid_0,
      s_axis_config_tdata_0(7 downto 0) => s_axis_config_tdata_0(7 downto 0),
      s_axis_config_tready_0 => s_axis_config_tready_0,
      s_axis_config_tvalid_0 => s_axis_config_tvalid_0,
      s_axis_data_tdata_0(31 downto 0) => s_axis_data_tdata_0(31 downto 0),
      s_axis_data_tlast_0 => s_axis_data_tlast_0,
      s_axis_data_tready_0 => s_axis_data_tready_0,
      s_axis_data_tvalid_0 => s_axis_data_tvalid_0
    );
end STRUCTURE;
