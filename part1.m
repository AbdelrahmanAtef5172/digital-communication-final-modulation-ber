clear; clc; close all;

% 1. Simulation Parameters
N = 1e6;                        % Number of bits (10^6 bits required)
SNR_dB = 0:3:60;                % Eb/N0 range in dB
SNR_lin = 10.^(SNR_dB / 10);    % Linear scale Eb/N0
qfunc = @(x) 0.5 * erfc(x / sqrt(2));  % Custom qfunc implementation 


% 2. Generate Random Binary Data Vector
bits = randi([0, 1], 1, N);     % Generate equiprobable random bits
% Pre-allocate BER arrays
BER_OOK_sim  = zeros(1, length(SNR_dB));
BER_PRK_sim  = zeros(1, length(SNR_dB));
BER_BFSK_sim = zeros(1, length(SNR_dB));


% 3. Manual Signal Modulation 
s_OOK = bits; % OOK Modulation: bit 0 -> 0, bit 1 -> 1
s_PRK = 2 * bits - 1; % PRK / BPSK Modulation: bit 0 -> -1, bit 1 -> +1
% BFSK Modulation: bit 0 -> 1 (Real), bit 1 -> i (Imaginary)
s_BFSK = zeros(1, N);
s_BFSK(bits == 0) = 1;
s_BFSK(bits == 1) = 1i;


% 4. Channel Simulation & Detection Loop
for k = 1:length(SNR_dB)
    
    % OOK Transmission & Threshold Detection 
    % Noise standard deviation calibrated for threshold = 0.5
    sigma_OOK = sqrt(1 / (2 * SNR_lin(k)));
    n_OOK = sigma_OOK * randn(1, N);
    r_OOK = s_OOK + n_OOK;
    % Decision threshold at 0.5
    bits_hat_OOK = (r_OOK > 0.5);
    BER_OOK_sim(k) = sum(bits ~= bits_hat_OOK) / N;
    
    
    % PRK (BPSK) Transmission & Threshold Detection 
    sigma_PRK = sqrt(1 / (2 * SNR_lin(k)));
    n_PRK = sigma_PRK * randn(1, N);
    r_PRK = s_PRK + n_PRK;
    % Decision threshold at 0
    bits_hat_PRK = (r_PRK > 0);
    BER_PRK_sim(k) = sum(bits ~= bits_hat_PRK) / N;
    
    
    % BFSK Transmission & Orthogonal Detection 
    % Complex AWGN noise across both real and imaginary dimensions
    sigma_BFSK = sqrt(1 / (2 * SNR_lin(k)));
    n_BFSK = sigma_BFSK * (randn(1, N) + 1i * randn(1, N));
    r_BFSK = s_BFSK + n_BFSK;
    % Decision rule: Compare projection on Imaginary vs Real axis
    bits_hat_BFSK = (imag(r_BFSK) > real(r_BFSK));
    BER_BFSK_sim(k) = sum(bits ~= bits_hat_BFSK) / N;
    
end

% 5. Theoretical BER Calculations
BER_PRK_theory  = qfunc(sqrt(2 * SNR_lin));   % PRK: Q(sqrt(2 * Eb/N0))
BER_BFSK_theory = qfunc(sqrt(SNR_lin));       % BFSK: Q(sqrt(Eb/N0))
BER_OOK_theory  = qfunc(sqrt(SNR_lin / 2));   % OOK: Q(sqrt(Eb/2N0))

% 6. Plotting BER Curves
figure('Name', 'Part I: OOK vs PRK vs BFSK', 'NumberTitle', 'off');
% Simulation Curves
semilogy(SNR_dB, BER_OOK_sim,  'b-o', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(SNR_dB, BER_PRK_sim,  'r-s', 'LineWidth', 1.5, 'MarkerSize', 6);
semilogy(SNR_dB, BER_BFSK_sim, 'g-^', 'LineWidth', 1.5, 'MarkerSize', 6);
% Theoretical Curves
semilogy(SNR_dB, BER_OOK_theory,  'b--', 'LineWidth', 1.5);
semilogy(SNR_dB, BER_PRK_theory,  'r--', 'LineWidth', 1.5);
semilogy(SNR_dB, BER_BFSK_theory, 'g--', 'LineWidth', 1.5);
grid on;
xlabel('E_b / N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('Part I: Performance of OOK, PRK, and BFSK Modulation Techniques');
legend('OOK Sim', 'PRK Sim', 'BFSK Sim', ...
       'OOK Theory', 'PRK Theory', 'BFSK Theory', ...
       'Location', 'southwest');
axis([0 18 1e-7 1]);


