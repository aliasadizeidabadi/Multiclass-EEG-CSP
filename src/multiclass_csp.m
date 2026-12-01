function [feat_train, feat_test, CSP_filters] = multiclass_csp(EEG_train, EEG_test, opts)
% MULTICLASS_CSP Computes Common Spatial Patterns (CSP) filters and log-variance
% features for binary or multiclass EEG data (full-trial or segmented).
%
% Mathematical Formulation:
%   Given normalized spatial covariance matrices C1 and C2 for two classes,
%   the composite covariance is C_total = C1 + C2 = U * D * U'.
%   Whitening transformation: P = D^(-1/2) * U'.
%   Transformed covariance:   S1 = P * C1 * P' = B * Lambda * B'.
%   Spatial filter matrix:    W = B' * P.
%
% Inputs:
%   EEG_train : struct with fields:
%               .x -> [times x channels x trials] training EEG tensor
%               .y -> [trials x 1] class labels
%   EEG_test  : struct with fields:
%               .x -> [times x channels x trials] testing EEG tensor
%               .y -> [trials x 1] class labels (optional)
%   opts      : struct with fields:
%               .strategy -> 'OvO' (One-vs-One) or 'OvR' (One-vs-Rest) [default: 'OvO']
%               .m        -> Number of spatial filter pairs (2*m features per pair) [default: 2]
%               .fs       -> Sampling frequency in Hz (required if seg_len is set)
%               .seg_len  -> Segment length in seconds (empty/0 for full trial) [default: []]
%               .reg      -> Diagonal regularization for numerical stability [default: 1e-6]
%
% Outputs:
%   feat_train  : struct (.data, .y)
%                 - Full trial: .data is [trials x nFeatures]
%                 - Segmented:  .data is [trials x nFeatures x nSegments]
%   feat_test   : struct (.data, .y) with the same shape convention
%   CSP_filters : cell array of spatial filter matrices W [channels x channels]
%
% Author: Ali Asadi Zeidabadi (Shahid Beheshti University)
% License: MIT

    %% 1. Parse and validate options
    if nargin < 3, opts = struct(); end
    if ~isfield(opts, 'strategy'), opts.strategy = 'OvO'; end
    if ~isfield(opts, 'm'),        opts.m = 2; end
    if ~isfield(opts, 'seg_len'),  opts.seg_len = []; end
    if ~isfield(opts, 'reg'),      opts.reg = 1e-6; end

    [nTimes, nChannels, nTrain] = size(EEG_train.x);
    nTest = size(EEG_test.x, 3);
    classLabels = unique(EEG_train.y);
    nClasses = length(classLabels);

    if 2 * opts.m > nChannels
        error('2*m (%d) cannot exceed the number of EEG channels (%d).', 2*opts.m, nChannels);
    end

    % Determine segmentation mode
    isSegmented = ~isempty(opts.seg_len) && opts.seg_len > 0;
    if isSegmented
        if ~isfield(opts, 'fs') || isempty(opts.fs)
            error('Sampling frequency (opts.fs) must be provided when using segmentation.');
        end
        segPoints = floor(opts.seg_len * opts.fs);
        nSegments = floor(nTimes / segPoints);
        if nSegments < 1
            error('Segment length exceeds trial duration.');
        end
    else
        segPoints = nTimes;
        nSegments = 1;
    end

    %% 2. Compute normalized spatial covariance matrices for training trials
    trialCov = zeros(nChannels, nChannels, nTrain, nSegments);
    for t = 1:nTrain
        E = EEG_train.x(:, :, t)'; % [channels x times]
        for s = 1:nSegments
            idx = (s - 1) * segPoints + 1 : s * segPoints;
            E_seg = E(:, idx);
            % Center each channel (zero-mean) before covariance
            E_seg = E_seg - mean(E_seg, 2);
            EE = E_seg * E_seg';
            tr = trace(EE);
            if tr > 0
                trialCov(:, :, t, s) = EE / tr;
            end
        end
    end

    %% 3. Define binary sub-problems based on strategy (OvO vs OvR)
    pairs = {};
    if nClasses == 2
        % Binary case: only one spatial filter set is required
        pairs{1} = {classLabels(1), classLabels(2)};
    elseif strcmpi(opts.strategy, 'OvO')
        idx = 0;
        for c1 = 1:nClasses - 1
            for c2 = c1 + 1:nClasses
                idx = idx + 1;
                pairs{idx} = {classLabels(c1), classLabels(c2)};
            end
        end
    elseif strcmpi(opts.strategy, 'OvR')
        for c = 1:nClasses
            pairs{c} = {classLabels(c), setdiff(classLabels, classLabels(c))};
        end
    else
        error('Unknown strategy "%s". Use "OvO" or "OvR".', opts.strategy);
    end

    nSubProblems = length(pairs);
    CSP_filters = cell(nSubProblems, nSegments);

    trainData = zeros(nTrain, 2 * opts.m * nSubProblems, nSegments);
    testData  = zeros(nTest,  2 * opts.m * nSubProblems, nSegments);

    %% 4. Compute CSP filters and extract features
    for p = 1:nSubProblems
        grp1 = ismember(EEG_train.y, pairs{p}{1});
        grp2 = ismember(EEG_train.y, pairs{p}{2});

        for s = 1:nSegments
            C1 = mean(trialCov(:, :, grp1, s), 3);
            C2 = mean(trialCov(:, :, grp2, s), 3);

            % Enforce symmetry and add small regularization for numerical stability
            C1 = 0.5 * (C1 + C1');
            C2 = 0.5 * (C2 + C2');
            C_total = C1 + C2 + opts.reg * eye(nChannels);

            % Whitening transformation
            [Ut, Dt] = eig(C_total);
            [eigVals, order] = sort(real(diag(Dt)), 'descend');
            Ut = real(Ut(:, order));
            eigVals = max(eigVals, eps); % Guard against zero/negative eigenvalues
            P = diag(1 ./ sqrt(eigVals)) * Ut';

            % Transform class 1 covariance and perform eigendecomposition
            S1 = P * C1 * P';
            S1 = 0.5 * (S1 + S1');
            [U1, D1] = eig(S1);
            [~, order1] = sort(real(diag(D1)), 'descend');
            U1 = real(U1(:, order1));

            % Final spatial filter matrix (rows are spatial filters)
            CSP_filters{p, s} = U1' * P;
        end

        % Extract log-variance features using training-derived filters
        f_tr = extract_csp_features(EEG_train.x, CSP_filters(p, :), opts.m, segPoints);
        f_te = extract_csp_features(EEG_test.x,  CSP_filters(p, :), opts.m, segPoints);

        colIdx = (p - 1) * 2 * opts.m + 1 : p * 2 * opts.m;
        trainData(:, colIdx, :) = f_tr;
        testData(:, colIdx, :)  = f_te;
    end

    %% 5. Format outputs
    if ~isSegmented
        trainData = squeeze(trainData);
        testData  = squeeze(testData);
        if nTrain == 1, trainData = trainData(:)'; end
        if nTest == 1,  testData  = testData(:)';  end
    end

    feat_train.data = trainData;
    feat_train.y    = EEG_train.y;

    feat_test.data = testData;
    if isfield(EEG_test, 'y')
        feat_test.y = EEG_test.y;
    end
end
