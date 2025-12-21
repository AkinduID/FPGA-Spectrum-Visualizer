# Audio Sender Utilities

Python-based utilities for capturing and transmitting audio data to the FPGA spectrum visualizer via UART interface.

## Overview

This directory contains scripts that:
- Capture real-time audio from microphone or line-in
- Process audio data into appropriate format
- Transmit data to FPGA via UART/serial communication
- Provide testing and debugging tools

## Files

### `UART_sender.py`
Main script for audio capture and UART transmission.

**Features:**
- Real-time audio capture using PyAudio
- Configurable sample rate and buffer size
- Serial communication with FPGA
- Error handling and connection monitoring

### `requirements.txt`
Python dependencies required for the sender utilities.

**Key Dependencies:**
- `pyserial` - Serial communication
- `pyaudio` - Audio capture
- `numpy` - Audio data processing
- Additional libraries as needed

## Installation

### 1. Install Python Dependencies

```bash
pip install -r requirements.txt
```

### 2. Install PyAudio (Platform-Specific)

**Windows:**
```bash
pip install pipwin
pipwin install pyaudio
```

**Linux:**
```bash
sudo apt-get install python3-pyaudio
pip install pyaudio
```

**macOS:**
```bash
brew install portaudio
pip install pyaudio
```

## Usage

### Basic Usage

```bash
python UART_sender.py
```

### Configuration

Edit the script to configure:
- **COM Port**: Serial port connected to FPGA (e.g., `COM3`, `/dev/ttyUSB0`)
- **Baud Rate**: Match FPGA UART settings (e.g., `115200`)
- **Sample Rate**: Audio sampling frequency (e.g., `44100 Hz`)
- **Buffer Size**: Number of samples per transmission

### Example Configuration

```python
# Serial port settings
SERIAL_PORT = 'COM3'          # Windows: COM3, Linux: /dev/ttyUSB0
BAUD_RATE = 115200

# Audio settings
SAMPLE_RATE = 44100
CHUNK_SIZE = 1024
CHANNELS = 1                   # Mono audio
FORMAT = pyaudio.paInt16       # 16-bit audio
```

## Troubleshooting

### No Audio Input Detected
- Check microphone permissions
- Verify audio device selection
- Test with system audio recorder

### Serial Port Connection Failed
- Verify correct COM port number
- Check USB cable connection
- Ensure FPGA is powered and programmed
- Check device manager for port conflicts

### Data Transmission Errors
- Verify baud rate matches FPGA configuration
- Check for loose connections
- Monitor for buffer overflows
- Reduce sample rate or buffer size if needed

## Testing

### Test Audio Capture
```python
python UART_sender.py --test-audio
```

### Test Serial Connection
```python
python UART_sender.py --test-serial
```

## Data Format

Audio data is typically formatted as:
- **Bit Depth**: 16-bit signed integers
- **Endianness**: Little-endian
- **Range**: -32768 to 32767
- **Channels**: Mono (single channel)

## Protocol

UART transmission protocol:
1. Start marker (optional)
2. Sample count or frame size
3. Audio data samples
4. Checksum (optional)
5. End marker (optional)

## Performance Tips

- Use appropriate buffer sizes to balance latency and reliability
- Monitor CPU usage during capture
- Close other audio applications
- Use USB 2.0 or better for serial communication
- Consider using DMA on FPGA side for high-speed transfers

## Development

To modify or extend the sender:

1. **Add new audio sources**: Modify capture function
2. **Change data format**: Update encoding/packing
3. **Add preprocessing**: Insert filters before transmission
4. **Implement protocols**: Add handshaking or acknowledgment

## Dependencies

See [requirements.txt](requirements.txt) for complete list.

Core dependencies:
- Python 3.7+
- pyserial
- pyaudio / sounddevice
- numpy

## Contributing

When contributing:
- Test on your target platform
- Document any platform-specific requirements
- Update requirements.txt
- Include usage examples

## See Also

- [Main Project README](../README.md)
- [FPGA Project Documentation](../spectrum_visualizer/README.md)
