# Multiclass Common Spatial Patterns (CSP) for EEG

A clean, numerically stable MATLAB implementation of **Common Spatial Patterns (CSP)** for binary and multiclass EEG signal processing and Brain-Computer Interface (BCI) applications.

## Features
- **Multiclass Strategies:** Supports both **One-vs-One (OvO)** and **One-vs-Rest (OvR)** decomposition, with automatic handling of binary classification.
- **Full-Trial & Segmented Modes:** Extracts CSP log-variance features across the entire trial or across non-overlapping temporal segments.
- **Numerical Stability:** Enforces covariance matrix symmetry, zero-mean channel centering, and diagonal regularization to prevent singular/ill-conditioned whitening matrices.
- **Zero Data Leakage:** Spatial filters are learned strictly from training trials and applied to test trials.

## Mathematical Overview
For two classes with mean normalized spatial covariance matrices $C_1$ and $C_2$, the composite covariance matrix is:
$$C_{\text{total}} = C_1 + C_2 = U_t D_t U_t^\top$$

The whitening transformation matrix $P = D_t^{-1/2} U_t^\top$ equalizes the variances in the space spanned by $U_t$. Applying $P$ to $C_1$ yields $S_1 = P C_1 P^\top = U_1 \Lambda U_1^\top$, and the spatial filter matrix is:
$$W = U_1^\top P$$

Selecting the top $m$ and bottom $m$ rows of $W$ produces $2m$ spatial filters that simultaneously maximize variance for one class while minimizing it for the other. For each projected trial $Z = W_{\text{sel}} E$, the log-variance features are computed as:
$$f_p = \log\left(\frac{\text{var}(Z_p)}{\sum_{i=1}^{2m} \text{var}(Z_i)}\right)$$

## Quick Start
```matlab
addpath('src');

opts.strategy = 'OvO';   % 'OvO' or 'OvR'
opts.m = 2;              % Number of filter pairs (2*m features per sub-problem)
opts.fs = 250;           % Sampling rate (Hz)
opts.seg_len = 0.5;      % Set to [] for full-trial CSP

[feat_train, feat_test, CSP_filters] = multiclass_csp(EEG_train, EEG_test, opts);
