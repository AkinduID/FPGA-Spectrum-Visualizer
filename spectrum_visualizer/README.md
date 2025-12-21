# Spectrum Visualizer - Vivado Project

This directory contains the main Xilinx Vivado project for the FPGA-based spectrum visualizer implementation.

## Overview

The FPGA design processes incoming audio data through an FFT (Fast Fourier Transform) pipeline and generates visual output for spectrum display. The project uses Xilinx IP cores and custom HDL modules.

## Project Structure

```
spectrum_visualizer/
├── spectrum_visualizer.xpr          # Main Vivado project file
├── spectrum_visualizer.hw/          # Hardware manager files
│   ├── spectrum_visualizer.lpr
│   └── hw_1/                        # Hardware configurations and waveforms
├── spectrum_visualizer.runs/        # Synthesis and implementation runs
│   ├── fft_core_xfft_0_0_synth_1/  # FFT IP core synthesis
│   ├── synth_1/                     # Top-level synthesis
│   └── impl_2/                      # Implementation results
└── spectrum_visualizer.srcs/        # Source files
    ├── constrs_1/                   # Constraint files (XDC)
    │   └── new/
    └── sources_1/                   # HDL source files
```

## Key Components

### FFT Core
- **IP**: Xilinx FFT IP Core (xfft_0_0)
- **Purpose**: Real-time Fast Fourier Transform
- **Configuration**:
  - Point size: Configurable (typically 256, 512, or 1024)
  - Scaling: Block floating point
  - Architecture: Pipelined, streaming I/O

### HDL Modules
Located in `spectrum_visualizer.srcs/sources_1/`:
- **Top-level module**: Main system integration
- **UART receiver**: Serial data input
- **FFT controller**: FFT IP interface and control
- **Magnitude calculator**: Compute frequency bin magnitudes
- **Display driver**: LED or screen output control

### Constraints
Located in `spectrum_visualizer.srcs/constrs_1/new/`:
- Pin assignments for FPGA I/O
- Timing constraints
- Clock definitions

## Opening the Project

1. **Launch Vivado**
   ```
   Vivado 2019.1 or later
   ```

2. **Open Project**
   - File → Open Project
   - Navigate to `spectrum_visualizer.xpr`
   - Click OK

3. **Wait for Project to Load**
   - Vivado will parse sources and IP cores
   - Check for any missing files or IP updates

## Building the Design

### Synthesis
```tcl
# In Vivado TCL Console
reset_run synth_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
```

Or use the GUI:
- Flow Navigator → SYNTHESIS → Run Synthesis

### Implementation
```tcl
# In Vivado TCL Console
launch_runs impl_1 -jobs 4
wait_on_run impl_1
```

Or use the GUI:
- Flow Navigator → IMPLEMENTATION → Run Implementation

### Generate Bitstream
```tcl
# In Vivado TCL Console
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
```

Or use the GUI:
- Flow Navigator → PROGRAM AND DEBUG → Generate Bitstream

## Programming the FPGA

1. **Connect Hardware**
   - Connect FPGA board via USB
   - Power on the board

2. **Open Hardware Manager**
   - Flow Navigator → PROGRAM AND DEBUG → Open Hardware Manager
   - Click "Open target" → "Auto Connect"

3. **Program Device**
   - Right-click on FPGA device
   - Select "Program Device"
   - Select bitstream file from `spectrum_visualizer.runs/impl_2/`
   - Click Program

## Implementation Results

Results are stored in `spectrum_visualizer.runs/impl_2/`:

### Reports
- **Utilization**: `spectrum_visualizer_utilization_*.rpt`
- **Timing**: `spectrum_visualizer_timing_summary_*.rpt`
- **Power**: `spectrum_visualizer_power_*.rpt`
- **DRC**: `spectrum_visualizer_drc_*.rpt`

### Key Metrics to Monitor
- **Slice LUTs**: Logic utilization
- **Flip-Flops**: Sequential elements
- **DSP48**: Math operations (FFT)
- **BRAM**: Memory usage
- **Worst Negative Slack (WNS)**: Timing closure

## Clock Configuration

Typical clock domains:
- **System Clock**: 100 MHz (from board oscillator)
- **FFT Clock**: Derived from system clock
- **UART Clock**: Derived for baud rate generation

## I/O Configuration

### Input Ports
- UART RX: Audio data input
- Clock: System clock input
- Reset: System reset (active high/low)

### Output Ports
- LED array: Spectrum visualization
- UART TX: Debug/status output (optional)
- Display interface: VGA/SPI/I2C (if applicable)

## Simulation

To run behavioral simulation:

1. Add testbench files to simulation sources
2. Set simulation top module
3. Run Behavioral Simulation from Flow Navigator
4. Analyze waveforms in Vivado Simulator

## Optimization Tips

### For Better Timing
- Review critical paths in timing report
- Add pipeline stages if needed
- Adjust clock constraints
- Use timing-driven synthesis options

### For Reduced Resource Usage
- Optimize FFT point size
- Share resources where possible
- Use BRAM instead of distributed RAM
- Enable resource sharing in synthesis

## Troubleshooting

### IP Core Issues
```tcl
# Reset and regenerate IP
reset_target all [get_ips]
generate_target all [get_ips]
```

### Out-of-Date Design
- Tools → Report → Report IP Status
- Upgrade IP cores if needed

### Build Errors
- Check Messages window for errors
- Review synthesis/implementation logs
- Verify constraint files

## Version Control

**Note**: The following should be added to `.gitignore`:
- `*.jou` - Journal files
- `*.log` - Log files
- `*.str` - Strategy files
- `.Xil/` - Vivado temp files
- `*.runs/` - Build outputs (optional)
- `*.cache/` - Cache files

## Performance Metrics

Typical specifications:
- **Latency**: ~X ms (FFT processing + display)
- **Throughput**: X samples/second
- **Frequency Resolution**: Sample_Rate / FFT_Size
- **Dynamic Range**: X dB

## Further Development

### Potential Enhancements
- Add window functions (Hamming, Hann)
- Implement peak detection
- Add frequency band averaging
- Include waterfall display mode
- Add adjustable gain control

### Testing
- Use ILA (Integrated Logic Analyzer) for debugging
- Add ChipScope for signal monitoring
- Create comprehensive testbenches

## See Also

- [Main Project README](../README.md)
- [Sender Documentation](../sender/README.md)
- [Xilinx FFT IP Core Product Guide](https://www.xilinx.com/support/documentation/ip_documentation/xfft/v9_1/pg109-xfft.pdf)
