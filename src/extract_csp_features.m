function features = extract_csp_features(X, W_cell, m, segPoints)
% EXTRACT_CSP_FEATURES Projects EEG trials onto learned CSP spatial filters
% and computes normalized log-variance features.
%
% Inputs:
%   X         : [times x channels x trials] EEG data tensor
%   W_cell    : {1 x nSegments} cell array of CSP matrices [channels x channels]
%   m         : Number of filter pairs (selects first m and last m rows of W)
%   segPoints : Number of time samples per segment
%
% Output:
%   features  : [trials x (2*m) x nSegments] log-variance feature tensor

    nTrials   = size(X, 3);
    nSegments = length(W_cell);
    features  = zeros(nTrials, 2 * m, nSegments);

    for s = 1:nSegments
        W = W_cell{s};
        % Select the m most discriminative filters from each end of the spectrum
        W_selected = [W(1:m, :); W(end - m + 1:end, :)]; % [2m x channels]
        idx = (s - 1) * segPoints + 1 : s * segPoints;

        for t = 1:nTrials
            E_seg = X(idx, :, t)';              % [channels x segPoints]
            E_seg = E_seg - mean(E_seg, 2);     % Zero-mean per channel
            Z = W_selected * E_seg;             % Spatially filtered signal [2m x segPoints]

            % Normalized log-variance feature vector
            variances = var(Z, 0, 2);
            features(t, :, s) = log(variances ./ (sum(variances) + eps));
        end
    end
end
