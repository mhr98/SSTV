
% SSTV_Decod: This program used for decoding real PD120 SSTV signal.
% Copyright (C) 2026  Mohammad Safa
% GitHub Repository: https://github.com/mhr98/SSTV
%
% This program is free software: you can redistribute it and/or modify
% it under the terms of the GNU General Public License as published by
% the Free Software Foundation, either version 3 of the License, or
% (at your option) any later version.
% 
% This program is distributed in the hope that it will be useful,
% but WITHOUT ANY WARRANTY; without even the implied warranty of
% MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
% GNU General Public License for more details.
% 
% You should have received a copy of the GNU General Public License
% along with this program.  If not, see <https://www.gnu.org/licenses/>.

%% Main Parameters
Fs=250e3;   % sampling frequency

Img_Width=640; % PD120
Img_Width_samples=0.1216*Fs; % The length of 640 pixels in samples
samples_per_line = (0.02+4*0.1216)*Fs; % Each line is divided to: Sync_Y1_Cr_Cb_Y2

Input_signal=out.Out;       % Loding signal from workspace
Input_signal=Input_signal';
Input_signal =(Input_signal-mean(Input_signal))/max(abs(Input_signal)); % Normalization

%% Extract frequency information (Demodulation)

    % Find sinosuidal peaks
    [peak_val, peak_indices] = findpeaks(Input_signal);
    
    % Seperate the current and previeus peak
    In=peak_indices(2:end);
    In_1=peak_indices(1:end-1);
    
    % Find the frequncy (1/T)
    Freq = 1./((In - In_1)/Fs);

    % Plot Signal In time
    figure 
    plot(Input_signal)
    hold on; grid on;
    plot(peak_indices, peak_val,'r.','MarkerSize',20)
    hold off

    % Plot Demodulated signal
    figure 
    plot(Freq);  grid on;

%% Line sync for each line
t1=0:1/Fs:0.02; % sync Signal time
Line_Sync_Signal = exp(1i*2*pi*1200*t1); % Sync signal 0.02 sec, 1200 Hz

%correlation
[y_corr,lags]=xcorr(Input_signal, Line_Sync_Signal);
y_corr=y_corr(lags>=0);

% extract peak values
min_peak_distance = round(0.9*samples_per_line); % Expected line length
[peak_val, peak_indices] = findpeaks(abs(y_corr), ...
    'MinPeakHeight', 0.3*max(abs(y_corr)),'MinPeakDistance', min_peak_distance);

% Validate peak spacing
peak_diff = diff(peak_indices);
valid_peaks = peak_indices([true, abs(peak_diff - samples_per_line) < 0.1 * samples_per_line]);

figure
plot(abs(y_corr))
hold on
plot(peak_indices, peak_val,'r.','MarkerSize',20)
hold off


%% Decoding extracting Y Cr Cb
num_lines = numel(valid_peaks);
Y = zeros(2*num_lines, Img_Width); 
Cb = zeros(num_lines, Img_Width);
Cr = zeros(num_lines, Img_Width);

k=1;
for i = 1:num_lines-2 

    %%%%%%% Extract Y1 %%%%%%
    start_idx = valid_peaks(i)+5000;  % 5000 is the length of the sync signal in samples (0.02*Fs)
    end_idx1 = start_idx + Img_Width_samples - 1;
    
    line640=Ext_line(start_idx, end_idx1, Input_signal, Fs, Img_Width);
    Y(k,:)=line640;
    k=k+1;

    %%%%%%% Extract Cr %%%%%%
    start_idx = end_idx1;
    end_idx1 = start_idx + Img_Width_samples - 1;

    line640=Ext_line(start_idx, end_idx1, Input_signal, Fs, Img_Width);
    Cr(i,:)=line640;

    %%%%%%% Extract Cb %%%%%%
    start_idx = end_idx1;
    end_idx1 = start_idx + Img_Width_samples - 1;

    line640=Ext_line(start_idx, end_idx1, Input_signal, Fs, Img_Width);
    Cb(i,:)=line640;

    %%%%%%% Extract Y2 %%%%%%
    start_idx = end_idx1;
    end_idx1 = start_idx + Img_Width_samples - 1;

    line640=Ext_line(start_idx, end_idx1, Input_signal, Fs, Img_Width);
    Y(k,:)=line640;
    k=k+1;
end

%% Print Image
[RGBImage, BWImage] = PD120Dec(Cr, Cb, Y);

% Display the image
figure
imshow(RGBImage);

figure
imshow(BWImage);





