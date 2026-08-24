clear; clc; close all;

% 1. Simulation Parameters
N = 1.2e6;                      % Total number of bits
SNR_dB = 0:3:60;                % Eb/N0 range in dB
SNR_lin = 10.^(SNR_dB / 10);    % Linear scale Eb/N0
qfunc = @(x) 0.5 * erfc(x / sqrt(2)); % Custom qfunc implementation
bits = randi([0, 1], 1, N);     % Random binary sequence

% creating space for BER vectors
BER_2ASK_sim = zeros(1, length(SNR_dB));
BER_4ASK_sim = zeros(1, length(SNR_dB));
BER_8ASK_sim = zeros(1, length(SNR_dB));

% 2. 2-ASK Simulation (M = 2, k = 1 bit/symbol) 
k2 = 1;
s_2ASK = 2 * bits - 1;
P_2ASK = mean(s_2ASK.^2);       % Average power = 1

for i = 1:length(SNR_dB)
    % adding noise 
    sigma = sqrt(P_2ASK / (2 * k2 * SNR_lin(i)));
    r = s_2ASK + sigma * randn(1, N);
    % detection 
    bits_hat_2ASK = (r > 0);
    BER_2ASK_sim(i) = sum(bits ~= bits_hat_2ASK) / N;
end

% 3. 4-ASK Simulation (M = 4, k = 2 bits/symbol)
k4 = 2;
bits_4ASK = reshape(bits, k4, [])';
s_4ASK = zeros(1, N/k4);
for n = 1:(N/k4)
    b = bits_4ASK(n, :);
    if     isequal(b, [0 0]), s_4ASK(n) = -3;
    elseif isequal(b, [0 1]), s_4ASK(n) = -1;
    elseif isequal(b, [1 1]), s_4ASK(n) = +1;
    elseif isequal(b, [1 0]), s_4ASK(n) = +3;
    end
end
P_4ASK = mean(s_4ASK.^2);       % Average power = 5
% detection
for i = 1:length(SNR_dB)
    sigma = sqrt(P_4ASK / (2 * k4 * SNR_lin(i))); % Includes P_4ASK
    r = s_4ASK + sigma * randn(1, N/k4);
    
    bits_hat = zeros(N/k4, k4);
    for n = 1:(N/k4)
        if     r(n) < -2, bits_hat(n, :) = [0 0];
        elseif r(n) <  0, bits_hat(n, :) = [0 1];
        elseif r(n) <  2, bits_hat(n, :) = [1 1];
        else,             bits_hat(n, :) = [1 0];
        end
    end
    
    bits_hat_flat = reshape(bits_hat', 1, []);
    BER_4ASK_sim(i) = sum(bits ~= bits_hat_flat) / N;
end

% 4. 8-ASK Simulation (M = 8, k = 3 bits/symbol)
k8 = 3;
bits_8ASK = reshape(bits, k8, [])';

s_8ASK = zeros(1, N/k8);
for n = 1:(N/k8)
    b = bits_8ASK(n, :);
    if     isequal(b, [0 0 0]), s_8ASK(n) = -7;
    elseif isequal(b, [0 0 1]), s_8ASK(n) = -5;
    elseif isequal(b, [0 1 1]), s_8ASK(n) = -3;
    elseif isequal(b, [0 1 0]), s_8ASK(n) = -1;
    elseif isequal(b, [1 1 0]), s_8ASK(n) = +1;
    elseif isequal(b, [1 1 1]), s_8ASK(n) = +3;
    elseif isequal(b, [1 0 1]), s_8ASK(n) = +5;
    elseif isequal(b, [1 0 0]), s_8ASK(n) = +7;
    end
end
P_8ASK = mean(s_8ASK.^2);       % Average power = 21

for i = 1:length(SNR_dB)
    sigma = sqrt(P_8ASK / (2 * k8 * SNR_lin(i))); % Includes P_8ASK
    r = s_8ASK + sigma * randn(1, N/k8);
    bits_hat = zeros(N/k8, k8);
    for n = 1:(N/k8)
        if     r(n) < -6, bits_hat(n, :) = [0 0 0];
        elseif r(n) < -4, bits_hat(n, :) = [0 0 1];
        elseif r(n) < -2, bits_hat(n, :) = [0 1 1];
        elseif r(n) <  0, bits_hat(n, :) = [0 1 0];
        elseif r(n) <  2, bits_hat(n, :) = [1 1 0];
        elseif r(n) <  4, bits_hat(n, :) = [1 1 1];
        elseif r(n) <  6, bits_hat(n, :) = [1 0 1];
        else,             bits_hat(n, :) = [1 0 0];
        end
    end
    bits_hat_flat = reshape(bits_hat', 1, []);
    BER_8ASK_sim(i) = sum(bits ~= bits_hat_flat) / N;
end


% 5. Theoretical BER Calculations for M-ASK
BER_2ASK_theory = qfunc(sqrt(2 * SNR_lin));
BER_4ASK_theory = (2*(4-1)/(4*k4)) * qfunc(sqrt((6*k4/(4^2 - 1)) * SNR_lin));
BER_8ASK_theory = (2*(8-1)/(8*k8)) * qfunc(sqrt((6*k8/(8^2 - 1)) * SNR_lin));
% 6. Plotting Results
figure('Name', 'Part II: 2-ASK vs 4-ASK vs 8-ASK', 'NumberTitle', 'off');
semilogy(SNR_dB, BER_2ASK_sim, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(SNR_dB, BER_4ASK_sim, 'm-s', 'LineWidth', 1.5, 'MarkerSize', 6);
semilogy(SNR_dB, BER_8ASK_sim, 'g-^', 'LineWidth', 1.5, 'MarkerSize', 6);
semilogy(SNR_dB, BER_2ASK_theory, 'b--', 'LineWidth', 1.5);
semilogy(SNR_dB, BER_4ASK_theory, 'm--', 'LineWidth', 1.5);
semilogy(SNR_dB, BER_8ASK_theory, 'g--', 'LineWidth', 1.5);
grid on;
xlabel('E_b / N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('Part II: Performance Comparison of 2-ASK, 4-ASK, and 8-ASK');
legend('2ASK Sim', '4ASK Sim', '8ASK Sim', ...
       '2ASK Theory', '4ASK Theory', '8ASK Theory', ...
       'Location', 'southwest');
axis([0 21 1e-7 1]);
