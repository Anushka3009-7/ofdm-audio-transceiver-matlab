# ofdm-audio-transceiver-matlab
MATLAB simulation of a 64-subcarrier OFDM voice transceiver with QPSK modulation, cyclic prefix (CP=16), multipath fading with power-delay profile, AWGN, per-subcarrier equalization, BER calculation, and audio playback/export.

Voice Capture & Quantization: Records a 5-second voice signal at 8 kHz, normalizes amplitude, maps values to 8-bit unsigned integers (0–255), and converts them into a bit stream.

QPSK & OFDM Framing: Modulates bit pairs into QPSK symbols, zero-pads to multiples of N = 64 subcarriers, computes an orthonormalized 64-point IFFT, and prepends a 16-sample cyclic prefix before serializing.

Multipath & AWGN Channel: Filters the transmitted stream through a unit-norm complex multipath channel with taps at delays [0, 2, 5, 8] and relative powers [0, -3, -6, -9] dB, then adds complex Gaussian noise at SNR = 30 dB.

Demodulation, Equalization & Output: Removes the cyclic prefix, applies a 64-point FFT, performs subcarrier-wise division by the channel FFT (H = fft(h, N)), hard-demodulates QPSK symbols, prints the Bit Error Rate (BER), plays and saves Received_Voice.wav, and plots the original voice, channel impulse magnitude, and reconstructed voice.
