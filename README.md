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
