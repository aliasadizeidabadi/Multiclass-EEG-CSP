%% Demo: Multiclass Common Spatial Patterns (CSP) for EEG
clear; clc;
addpath('src');

% Generate synthetic 4-class EEG dataset [times x channels x trials]
rng(42);
fs = 250;          % Sampling rate (Hz)
nTimes = 500;      % 2 seconds per trial
nChannels = 22;
nTrain = 80;
nTest  = 40;

EEG_train.x = randn(nTimes, nChannels, nTrain);
EEG_train.y = repelem((1:4)', nTrain/4);

EEG_test.x  = randn(nTimes, nChannels, nTest);
EEG_test.y  = repelem((1:4)', nTest/4);

%% Example 1: Full-Trial One-vs-One (OvO) CSP
opts_ovo.strategy = 'OvO';
opts_ovo.m = 2; % 2*2 = 4 features per pair -> 6 pairs * 4 = 24 features

[f_tr_ovo, f_te_ovo, W_ovo] = multiclass_csp(EEG_train, EEG_test, opts_ovo);
fprintf('OvO Full-Trial Train Features: [%d x %d]\n', size(f_tr_ovo.data));

%% Example 2: Segmented One-vs-Rest (OvR) CSP
opts_ovr.strategy = 'OvR';
opts_ovr.m = 2;
opts_ovr.fs = fs;
opts_ovr.seg_len = 0.5; % 0.5-second non-overlapping segments (4 segments)

[f_tr_ovr, f_te_ovr, W_ovr] = multiclass_csp(EEG_train, EEG_test, opts_ovr);
fprintf('OvR Segmented Train Features:  [%d x %d x %d]\n', size(f_tr_ovr.data));
