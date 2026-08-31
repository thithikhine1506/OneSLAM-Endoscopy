# VisDrone Edge AI Pipeline: YOLOv8 Deployment on Apple Silicon

An end-to-end edge computer vision pipeline for real-time object detection on aerial drone footage using the VisDrone dataset. Features multi-format export (PyTorch, ONNX, CoreML), hardware profiling, and an optimized CoreML engine running on Apple Silicon.

- **Original Dataset**: [VisDrone Dataset on Kaggle](https://www.kaggle.com/datasets/abhimanyubhowmik1/visdrone)

---

## Performance Benchmark (Apple M4)

Benchmarks evaluated using 640x640 input frames across 50 iterations following a 10-pass warm-up sequence:

| Export Format | Hardware Execution Engine | Latency (ms) | Throughput (FPS) | Speedup vs Baseline |
| :--- | :--- | :--- | :--- | :--- |
| **PyTorch (`.pt`)** | MPS GPU / CPU | 59.52 ms | 16.8 FPS | 1.0x (Baseline) |
| **ONNX Runtime (`.onnx`)** | CPU Execution Provider | 148.13 ms | 6.8 FPS | 0.4x |
| **CoreML (`.mlpackage`)** | **Apple Neural Engine (ANE)** | **8.45 ms** | **118.3 FPS** | **7.0x Faster** |

---

## Quick Start & CLI Usage

### 1. Environment Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Run Local CoreML Inference

```bash
python scripts/run_inference.py --source data/raw/VisDrone/VisDrone2019-DET-test-dev/images/9999979_00000_d_0000048.jpg
```

### 3. Run Benchmark Suite

```bash
python src/models/benchmark.py
```

### Integration Testing

Automated test suite covers model presence, input schema validity, and inference execution:

```bash
pytest tests/test_inference_cli.py -v
```

---

## Repository Layout

```text
visdrone-edge-pipeline/
├── .github/
│   └── workflows/
│       └── ci.yml             # GitHub Actions continuous integration pipeline
├── configs/                   # Dataset configuration files
├── data/                      # VisDrone dataset directory (git-ignored)
├── runs/
│   └── detect/
│       └── models/            # Exported ONNX and CoreML model weights
├── scripts/
│   └── run_inference.py       # Production CLI entrypoint
├── src/
│   └── models/
│       ├── infer_coreml.py    # CoreML engine class with ANE warm-up logic
│       └── benchmark.py       # Multi-runtime benchmark harness
├── tests/
│   └── test_inference_cli.py  # PyTest automated test suite
├── Dockerfile.arm64           # Native ARM64 container definition
├── requirements.txt           # Python dependency specifications
└── README.md                  # Project documentation
```
