clc;
clear;
close all;

% Step 1: Record voice

Fs = 8000;
t = 5;

disp('Speak now...');
rec = audiorecorder(Fs,16,1);
recordblocking(rec,t);

voice = getaudiodata(rec);
voice = voice/(max(abs(voice))+eps);

disp('Recording completed');

% Step 2: Convert voice into 8-bit binary data

voice_value = round((voice+1)*127.5);
voice_value = min(max(voice_value,0),255);

bits = zeros(length(voice_value),8);

for i = 1:length(voice_value)
    for j = 1:8
        bits(i,j) = bitget(uint8(voice_value(i)),9-j);
    end
end

bits = reshape(bits.',[],1);

% Step 3: QPSK modulation

if mod(length(bits),2) ~= 0
    bits = [bits; 0];
end

b1 = bits(1:2:end);
b2 = bits(2:2:end);

symbols = ((1-2*b1)+1i*(1-2*b2))/sqrt(2);

% Step 4: OFDM parameters

N = 64;
CP = 16;

num_blocks = ceil(length(symbols)/N);

symbols = [symbols; zeros(num_blocks*N-length(symbols),1)];

data = reshape(symbols,N,num_blocks);

% Step 5: IFFT and cyclic prefix

ofdm = ifft(data,N)*sqrt(N);

ofdm_cp = [ofdm(end-CP+1:end,:); ofdm];

tx = ofdm_cp(:);

% Step 6: Multipath fading channel

delay = [0 2 5 8];
power_db = [0 -3 -6 -9];

power = 10.^(power_db/10);

h = zeros(9,1);

for i = 1:length(delay)
    h(delay(i)+1) = sqrt(power(i)/2)* ...
        (randn+1i*randn);
end

h = h/norm(h);

rx_channel = filter(h,1,tx);

% Step 7: Add noise

SNR = 30;

signal_power = mean(abs(rx_channel).^2);
noise_power = signal_power/(10^(SNR/10));

noise = sqrt(noise_power/2)* ...
    (randn(size(rx_channel))+1i*randn(size(rx_channel)));

rx = rx_channel + noise;

% Step 8: Remove cyclic prefix

rx_blocks = reshape(rx,N+CP,num_blocks);
rx_blocks = rx_blocks(CP+1:end,:);

% Step 9: FFT

Y = fft(rx_blocks,N)/sqrt(N);

% Step 10: Channel frequency response

H = fft(h,N);

% Step 11: Equalization

for i = 1:N
    Y(i,:) = Y(i,:)/H(i);
end

% Step 12: QPSK demodulation

received_symbols = Y(:);

rx_bits = zeros(2*length(received_symbols),1);

rx_bits(1:2:end) = real(received_symbols)<0;
rx_bits(2:2:end) = imag(received_symbols)<0;

rx_bits = rx_bits(1:length(bits));

% Step 13: Calculate BER

error = sum(bits(1:length(rx_bits)) ~= rx_bits);
BER = error/length(rx_bits);

disp('Bit Error Rate:');
disp(BER);

% Step 14: Convert received bits into voice

rx_bits = rx_bits(1:length(voice)*8);

rx_bits = reshape(rx_bits,8,[]).';

received_value = zeros(length(voice),1);

for i = 1:length(voice)
    for j = 1:8
        received_value(i) = received_value(i) + ...
            rx_bits(i,j)*2^(8-j);
    end
end

received_voice = received_value/127.5-1;

% Step 15: Play received voice

disp('Playing received voice...');
sound(received_voice,Fs);

% Save audio

audiowrite('Received_Voice.wav',received_voice,Fs);

% Step 16: Plot signals

figure;

subplot(3,1,1);
plot(voice);
title('Original Voice');

subplot(3,1,2);
stem(abs(h));
title('Multipath Channel');

subplot(3,1,3);
plot(received_voice);
title('Received Voice');