% The function Ext_line is used to extract the pixeles value from
% % given signal with specified start and end index.
% % It perform the demodulation first and resample the signal
% % with the image size by interpolating the signal
% 
% start_idx: the start index
% end_idx1: the end index
% Input_signal: the input SSTV signal
% Fs: sampling frequerncy
% pixels_per_line: the image width (640 for PD120)

function [line640]=Ext_line(start_idx, end_idx1, Input_signal,Fs, pixels_per_line)
% extract line samples

    % extract line samples
    line_samples = Input_signal(start_idx:end_idx1);
    line_samples =(line_samples-mean(line_samples))/max(abs(line_samples));
    
    % find the peakes of the sinosuidal signal
    [~, peak_indices] = findpeaks(line_samples);
    
    % seperate the current and previeus peak
    In=peak_indices(2:end);
    In_1=peak_indices(1:end-1);
    
    % Find the frequncy (1/T)
    Freq = 1./((In - In_1)/Fs);
    
    % Resample to pixel resolution
    L=length(Freq);

    vq1 = interp1((1:L)*pixels_per_line/L,Freq,1:pixels_per_line);
    line640=vq1; % output after interpolation to 640 pixels

end