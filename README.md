<!-- هدر گرافیکی موج‌دار -->
<div align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f2027,50:203a43,100:2c5364&height=200&section=header&text=Multiclass%20EEG%20CSP&fontSize=42&fontColor=ffffff&animation=fadeIn&fontAlignY=38&desc=Common%20Spatial%20Patterns%20Toolbox%20for%20MATLAB&descAlignY=62&descSize=16" width="100%" />
</div>

<!-- زیرعنوان تایپینگ با فونت Times New Roman -->
<div align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Times+New+Roman&weight=700&size=22&duration=3500&pause=1000&color=38BDF8&center=true&vCenter=true&width=750&lines=Numerically+Stable+Multiclass+CSP+for+EEG+%26+BCI;Supports+One-vs-One+(OvO)+and+One-vs-Rest+(OvR);Full-Trial+and+Time-Segmented+Feature+Extraction" alt="Typing SVG" />
</div>

<!-- بج‌های رنگی -->
<div align="center">
  <img src="https://img.shields.io/badge/MATLAB-R2018b%2B-0076A8?style=for-the-badge&logo=mathworks&logoColor=white" alt="MATLAB" />
  <img src="https://img.shields.io/badge/Domain-EEG%20%2F%20BCI-38BDF8?style=for-the-badge" alt="EEG BCI" />
  <img src="https://img.shields.io/badge/Strategy-OvO%20%7C%20OvR-8B5CF6?style=for-the-badge" alt="OvO OvR" />
  <img src="https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge" alt="MIT License" />
</div>

<p align="center">
  <b>A clean, modular, and numerically stable MATLAB implementation of Common Spatial Patterns (CSP) for binary and multiclass EEG signal processing and Brain-Computer Interface (BCI) applications.</b>
</p>

---

## ✨ Key Features

- 🎯 **Multiclass & Binary Support:** Seamlessly handles binary classification as well as **One-vs-One (OvO)** and **One-vs-Rest (OvR)** multiclass decomposition.
- ⏱️ **Full-Trial & Segmented Modes:** Extract log-variance features across the entire trial or across non-overlapping temporal windows for time-resolved decoding.
- 🛡️ **Numerical Stability:** Enforces zero-mean channel centering, covariance symmetry, and diagonal regularization ($\lambda I$) to prevent singular or ill-conditioned whitening matrices on real EEG data.
- 🔒 **Zero Data Leakage:** Spatial filters are learned strictly from training trials and projected onto unseen test trials.
- ⚡ **Ready-to-Run Demo:** Includes a self-contained synthetic 4-class EEG script (`demo_csp.m`) for immediate testing.

---

## 🔄 Processing Pipeline

```mermaid
flowchart LR
    A[Raw EEG Tensor<br/>Times × Channels × Trials] --> B{Segmentation?}
    B -->|Full Trial| C[Zero-Mean &<br/>Normalized Covariance]
    B -->|Windowed| C
    C --> D[Composite Covariance<br/>& Whitening P]
    D --> E[Eigendecomposition<br/>Spatial Filters W]
    E --> F[Select Top m &<br/>Bottom m Filters]
    F --> G[Normalized<br/>Log-Variance Features]
```

---

## ⚖️ Strategy Comparison: OvO vs. OvR

For $N$ classes and $m$ spatial filter pairs per binary sub-problem ($2m$ features per sub-problem):

| Strategy | Sub-Problems | Feature Dimension (Full Trial) | Pros | Cons |
| :--- | :---: | :---: | :--- | :--- |
| **One-vs-One (`OvO`)** | $\frac{N(N-1)}{2}$ | $m \cdot N(N-1)$ | Pure class pairs yield sharper spatial separation | Higher computational cost for large $N$ |
| **One-vs-Rest (`OvR`)** | $N$ | $2m \cdot N$ | Fast and scalable for many classes | "Rest" class is heterogeneous, which may reduce separability |

---

## 📂 Repository Structure

```text
Multiclass-EEG-CSP/
├── src/
│   ├── multiclass_csp.m          # Core CSP training, whitening & feature pipeline
│   └── extract_csp_features.m    # Spatial projection & log-variance extraction
├── demo_csp.m                    # Runnable synthetic 4-class EEG example
├── LICENSE                       # MIT License
└── README.md                     # Documentation
```

---

## 🚀 Quick Start & Demo

### Option 1: Run the Built-in Demo (Recommended)
Test the toolbox immediately on a synthetic 4-class EEG dataset without needing external data:

1. **Download or clone the repository:**
   ```bash
   git clone [https://github.com/aliasadizeidabadi/Multiclass-EEG-CSP.git](https://github.com/aliasadizeidabadi/Multiclass-EEG-CSP.git)
   ```
   *(Or click the green **Code** button above → **Download ZIP** and extract it.)*
2. **Open MATLAB** and set the extracted `Multiclass-EEG-CSP` folder as your **Current Folder**.
3. **Run the demo script** by typing `demo_csp` in the Command Window (or opening `demo_csp.m` and pressing **Run / F5**).

**Expected Output:**
```text
OvO Full-Trial Train Features: [80 x 24]
OvR Segmented Train Features:  [80 x 16 x 4]
```

### Option 2: Use with Your Own EEG Data
```matlab
addpath('src');

% Configure CSP options
opts.strategy = 'OvO';   % 'OvO' (One-vs-One) or 'OvR' (One-vs-Rest)
opts.m        = 2;       % Number of filter pairs (2*m features per sub-problem)
opts.fs       = 250;     % Sampling frequency in Hz (required if seg_len > 0)
opts.seg_len  = 0.5;     % Segment length in seconds (set [] for full-trial CSP)
opts.reg      = 1e-6;    % Diagonal regularization for numerical stability

% Compute CSP spatial filters and extract features
[feat_train, feat_test, CSP_filters] = multiclass_csp(EEG_train, EEG_test, opts);
```

---

## 📋 API Reference

### Inputs
| Argument | Type | Shape / Description |
| :--- | :--- | :--- |
| `EEG_train.x` | `double` | `[times × channels × trials]` — Training EEG data tensor |
| `EEG_train.y` | `double` | `[trials × 1]` — Class labels for training trials |
| `EEG_test.x` | `double` | `[times × channels × trials]` — Testing EEG data tensor |
| `EEG_test.y` | `double` | `[trials × 1]` — *(Optional)* Class labels for testing trials |
| `opts.strategy` | `char` | `'OvO'` *(default)* or `'OvR'` |
| `opts.m` | `int` | Number of filter pairs per sub-problem *(default: `2`, must satisfy $2m \le \text{channels}$)* |
| `opts.fs` | `double` | Sampling rate in Hz *(required only for segmented mode)* |
| `opts.seg_len` | `double` | Segment duration in seconds *(default: `[]` for full trial)* |
| `opts.reg` | `double` | Diagonal regularization constant *(default: `1e-6`)* |

### Outputs
| Output | Description |
| :--- | :--- |
| `feat_train.data` | `[trials × nFeatures]` (full trial) or `[trials × nFeatures × nSegments]` (segmented) |
| `feat_test.data` | Same shape convention as `feat_train.data` |
| `CSP_filters` | Cell array of learned spatial filter matrices $W$ (`[channels × channels]`) |

---

## 📐 Mathematical Formulation

Given two classes with mean normalized spatial covariance matrices $C_1$ and $C_2$, the regularized composite covariance is decomposed as:

$$C_{\text{total}} = C_1 + C_2 + \lambda I = U_t D_t U_t^\top$$

The whitening transformation matrix $P = D_t^{-1/2} U_t^\top$ equalizes the variance across all directions. Transforming $C_1$ into the whitened space gives:

$$S_1 = P C_1 P^\top = U_1 \Lambda U_1^\top$$

The spatial filter matrix is then obtained as:

$$W = U_1^\top P$$

By selecting the first $m$ and last $m$ rows of $W$ ($W_{\text{sel}} \in \mathbb{R}^{2m \times C}$), each EEG trial $E$ is projected as $Z = W_{\text{sel}} E$, and the normalized log-variance feature vector is computed as:

$$f_p = \log\left(\frac{\text{var}(Z_p)}{\sum_{i=1}^{2m} \text{var}(Z_i)}\right), \quad p = 1, \dots, 2m$$

---

## 📚 References

1. Ramoser, H., Müller-Gerking, J., & Pfurtscheller, G. (2000). *Optimal spatial filtering of single trial EEG during imagined hand movement*. IEEE Transactions on Rehabilitation Engineering, 8(4), 441–446.
2. Blankertz, B., Tomioka, R., Lemm, S., Kawanabe, M., & Müller, K. R. (2008). *Optimizing spatial filters for robust EEG single-trial analysis*. IEEE Signal Processing Magazine, 25(1), 41–56.
3. Naeem, M., Brunner, C., Leeb, R., Graimann, B., & Pfurtscheller, G. (2006). *Separability of four-class motor imagery data using independent components analysis*. Journal of Neural Engineering, 3(3), 208.

---

## 📝 Citation

If you find this repository helpful in your research, please consider citing it:

```bibtex
@software{asadi_zeidabadi_multiclass_eeg_csp,
  author       = {Ali Asadi Zeidabadi},
  title        = {Multiclass-EEG-CSP: Numerically Stable Common Spatial Patterns Toolbox for MATLAB},
  url          = {[https://github.com/aliasadizeidabadi/Multiclass-EEG-CSP](https://github.com/aliasadizeidabadi/Multiclass-EEG-CSP)},
  year         = {2026}
}
```

<!-- فوتر گرافیکی -->
<div align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f2027,50:203a43,100:2c5364&height=90&section=footer" width="100%" />
</div>
