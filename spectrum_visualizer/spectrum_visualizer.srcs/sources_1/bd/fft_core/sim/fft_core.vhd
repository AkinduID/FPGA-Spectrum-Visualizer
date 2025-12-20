--Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2018.2 (win64) Build 2258646 Thu Jun 14 20:03:12 MDT 2018
--Date        : Thu Nov 20 19:07:35 2025
--Host        : LAPTOP-J35T7GK2 running 64-bit major release  (build 9200)
--Command     : generate_target fft_core.bd
--Design      : fft_core
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity fft_core is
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
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of fft_core : entity is "fft_core,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=fft_core,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=1,numReposBlks=1,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=USER,synth_mode=OOC_per_IP}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of fft_core : entity is "fft_core.hwdef";
end fft_core;

architecture STRUCTURE of fft_core is
  component fft_core_xfft_0_0 is
  port (
    aclk : in STD_LOGIC;
    s_axis_config_tdata : in STD_LOGIC_VECTOR ( 7 downto 0 );
    s_axis_config_tvalid : in STD_LOGIC;
    s_axis_config_tready : out STD_LOGIC;
    s_axis_data_tdata : in STD_LOGIC_VECTOR ( 31 downto 0 );
    s_axis_data_tvalid : in STD_LOGIC;
    s_axis_data_tready : out STD_LOGIC;
    s_axis_data_tlast : in STD_LOGIC;
    m_axis_data_tdata : out STD_LOGIC_VECTOR ( 31 downto 0 );
    m_axis_data_tvalid : out STD_LOGIC;
    m_axis_data_tready : in STD_LOGIC;
    m_axis_data_tlast : out STD_LOGIC;
    event_frame_started : out STD_LOGIC;
    event_tlast_unexpected : out STD_LOGIC;
    event_tlast_missing : out STD_LOGIC;
    event_status_channel_halt : out STD_LOGIC;
    event_data_in_channel_halt : out STD_LOGIC;
    event_data_out_channel_halt : out STD_LOGIC
  );
  end component fft_core_xfft_0_0;
  signal aclk_0_1 : STD_LOGIC;
  signal m_axis_data_tready_0_1 : STD_LOGIC;
  signal s_axis_config_tdata_0_1 : STD_LOGIC_VECTOR ( 7 downto 0 );
  signal s_axis_config_tvalid_0_1 : STD_LOGIC;
  signal s_axis_data_tdata_0_1 : STD_LOGIC_VECTOR ( 31 downto 0 );
  signal s_axis_data_tlast_0_1 : STD_LOGIC;
  signal s_axis_data_tvalid_0_1 : STD_LOGIC;
  signal xfft_0_m_axis_data_tdata : STD_LOGIC_VECTOR ( 31 downto 0 );
  signal xfft_0_m_axis_data_tlast : STD_LOGIC;
  signal xfft_0_m_axis_data_tvalid : STD_LOGIC;
  signal xfft_0_s_axis_config_tready : STD_LOGIC;
  signal xfft_0_s_axis_data_tready : STD_LOGIC;
  signal NLW_xfft_0_event_data_in_channel_halt_UNCONNECTED : STD_LOGIC;
  signal NLW_xfft_0_event_data_out_channel_halt_UNCONNECTED : STD_LOGIC;
  signal NLW_xfft_0_event_frame_started_UNCONNECTED : STD_LOGIC;
  signal NLW_xfft_0_event_status_channel_halt_UNCONNECTED : STD_LOGIC;
  signal NLW_xfft_0_event_tlast_missing_UNCONNECTED : STD_LOGIC;
  signal NLW_xfft_0_event_tlast_unexpected_UNCONNECTED : STD_LOGIC;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of aclk_0 : signal is "xilinx.com:signal:clock:1.0 CLK.ACLK_0 CLK";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of aclk_0 : signal is "XIL_INTERFACENAME CLK.ACLK_0, CLK_DOMAIN fft_core_aclk_0, FREQ_HZ 100000000, PHASE 0.000";
begin
  aclk_0_1 <= aclk_0;
  m_axis_data_tdata_0(31 downto 0) <= xfft_0_m_axis_data_tdata(31 downto 0);
  m_axis_data_tlast_0 <= xfft_0_m_axis_data_tlast;
  m_axis_data_tready_0_1 <= m_axis_data_tready_0;
  m_axis_data_tvalid_0 <= xfft_0_m_axis_data_tvalid;
  s_axis_config_tdata_0_1(7 downto 0) <= s_axis_config_tdata_0(7 downto 0);
  s_axis_config_tready_0 <= xfft_0_s_axis_config_tready;
  s_axis_config_tvalid_0_1 <= s_axis_config_tvalid_0;
  s_axis_data_tdata_0_1(31 downto 0) <= s_axis_data_tdata_0(31 downto 0);
  s_axis_data_tlast_0_1 <= s_axis_data_tlast_0;
  s_axis_data_tready_0 <= xfft_0_s_axis_data_tready;
  s_axis_data_tvalid_0_1 <= s_axis_data_tvalid_0;
xfft_0: component fft_core_xfft_0_0
     port map (
      aclk => aclk_0_1,
      event_data_in_channel_halt => NLW_xfft_0_event_data_in_channel_halt_UNCONNECTED,
      event_data_out_channel_halt => NLW_xfft_0_event_data_out_channel_halt_UNCONNECTED,
      event_frame_started => NLW_xfft_0_event_frame_started_UNCONNECTED,
      event_status_channel_halt => NLW_xfft_0_event_status_channel_halt_UNCONNECTED,
      event_tlast_missing => NLW_xfft_0_event_tlast_missing_UNCONNECTED,
      event_tlast_unexpected => NLW_xfft_0_event_tlast_unexpected_UNCONNECTED,
      m_axis_data_tdata(31 downto 0) => xfft_0_m_axis_data_tdata(31 downto 0),
      m_axis_data_tlast => xfft_0_m_axis_data_tlast,
      m_axis_data_tready => m_axis_data_tready_0_1,
      m_axis_data_tvalid => xfft_0_m_axis_data_tvalid,
      s_axis_config_tdata(7 downto 0) => s_axis_config_tdata_0_1(7 downto 0),
      s_axis_config_tready => xfft_0_s_axis_config_tready,
      s_axis_config_tvalid => s_axis_config_tvalid_0_1,
      s_axis_data_tdata(31 downto 0) => s_axis_data_tdata_0_1(31 downto 0),
      s_axis_data_tlast => s_axis_data_tlast_0_1,
      s_axis_data_tready => xfft_0_s_axis_data_tready,
      s_axis_data_tvalid => s_axis_data_tvalid_0_1
    );
end STRUCTURE;
