import serial
import time
import wave
import audioop
import os
import sys
import warnings

warnings.filterwarnings("ignore", category=DeprecationWarning)

COM_PORT = 'COM10'
BAUD_RATE = 921600
CHUNK_SIZE = 1024
DEFAULT_FILE = "sample.wav"

def find_wav_file():
    """Tries to find a valid WAV file in the current directory."""

    if os.path.exists(DEFAULT_FILE):
        return DEFAULT_FILE

    if os.path.exists("song.wav"):
        return "song.wav"

    files = [f for f in os.listdir('.') if f.lower().endswith('.wav')]
    if len(files) > 0:
        return files[0]

    return None

def main():
    wav_filename = find_wav_file()

    if wav_filename is None:
        print("Error: No .wav file found in this directory!")
        print("Please verify 'sample.wav' is in the same folder as this script.")
        return

    try:
        print(f"Opening {COM_PORT} at {BAUD_RATE} baud...")
        ser = serial.Serial(COM_PORT, BAUD_RATE)
        time.sleep(1)
        print("Connected!")

        with wave.open(wav_filename, "rb") as wf:
            channels = wf.getnchannels()
            width = wf.getsampwidth()
            rate = wf.getframerate()

            print(f"Playing: {wav_filename}")
            print(f"Format: {channels} Channel(s), {width*8}-bit, {rate} Hz")

            if width != 2:
                print("Error: FPGA expects 16-bit audio (2 bytes per sample).")
                print(f"This file is {width*8}-bit. Please use a 16-bit WAV file.")
                return

            chunk_duration = CHUNK_SIZE / float(rate)

            print("Streaming... (Press Ctrl+C to stop)")

            while True:
                start_time = time.time()
                data = wf.readframes(CHUNK_SIZE)

                if len(data) == 0:
                    print("Looping...")
                    wf.rewind()
                    data = wf.readframes(CHUNK_SIZE)

                if channels == 2:
                    data = audioop.tomono(data, 2, 1, 0)

                ser.write(data)

                process_time = time.time() - start_time
                if process_time < chunk_duration:
                    time.sleep(chunk_duration - process_time)

    except serial.SerialException as e:
        print(f"Error: Could not open serial port {COM_PORT}.")
        print("Check that the FPGA is plugged in and the COM port is correct.")
    except KeyboardInterrupt:
        print("\nStopping...")
    finally:
        if 'ser' in locals() and ser.is_open:
            ser.close()
            print("Port closed.")

if __name__ == "__main__":
    main()
