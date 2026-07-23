% This function is used to decode the SSTV signals by
% converting the YCrCb information to RGB values.
% the output is RGB image matrix and BW image matrix that 
% contain only the Y information.

function [RGBImage, BWImage]  = PD120Dec(Cr, Cb, Y)

    % repeat each row 2 times
    Cr = repelem(Cr, 2, 1);
    Cb = repelem(Cb, 2, 1);
    
    Y=(Y-1500)/800;     % 0=>1500 Hz, 1=>2300 Hz
    Cr=(Cr-1900)/400;   % 1900=>0, 2300=>1, 1500=>-1 
    Cb=(Cb-1900)/400;
    
    MAT_R = Cr + Y;                 % given Cr=R-Y
    MAT_B = Cb + Y;                 % given Cb=B-Y
    MAT_G = Y - 0.51*Cr - 0.19*Cb;  % given Y = 0.3R + 0.59G + 0.11B
    
    % Concatenate along the 3rd dimension (dim=3)
    RGBImage = cat(3, MAT_R, MAT_G, MAT_B);

    % Row Y for BW image
    BWImage = Y;
end