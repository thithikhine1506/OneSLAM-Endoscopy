# OneSLAM to Map Them All:OneSLAM on a non-endoscopic scene: a small reproduction study

This repository documents running [OneSLAM](https://github.com/arcadelab/OneSLAM)
(Teufel et al., IJCARS 2024) on a hand-held video of a watermelon — a scene
outside domain the original paper evaluates.


## The sequence

Hand-held iPhone video of a watermelon, filmed by the author. 991 frames at
30 fps, 720x1280 (portrait). Matte, evenly textured rind with a repetitive
stripe pattern — no specular highlights of the kind found on tissue.

Assumed intrinsics (no calibration was performed; see
[Limitations](#limitations)):

```json
{"fx": 960.0, "fy": 960.0, "cx": 360.0, "cy": 640.0, "fps": 30}
```

## Reproducing

OneSLAM carries no license file, so its source is not redistributed here. Clone
it yourself and apply the patch:

```bash
git clone --recursive https://github.com/arcadelab/OneSLAM.git
cd OneSLAM
git checkout 05c1543
git -C submodules/cotracker checkout 8d36403   # CoTracker v1.0
git apply /path/to/patches/001-record-run-config.diff
```

Extract frames from the source video:

```bash
./scripts/extract_frames.sh watermelon.mp4 data/watermelon
cp configs/watermelon_calibration.json data/watermelon/calibration.json
```

Run the published configuration:

```bash
python run_slam.py \
  --data_root ../data/watermelon \
  --point_sampler uniform \
  --tracked_point_num_max 6000 \
  --minimum_new_points 300 \
  --point_resample_cooldown 0 \
  --keyframe_subsample 4 \
  --name watermelon_final2
```

Expect ~19.4K points and a coherence ratio near 3.0 — **not** the exact figures
below. See finding 4.

## Results

All runs: 991 frames, 247 keyframes, `keyframe_subsample=4`,
`tracked_point_num_max=6000`, `minimum_new_points=300`,
`point_resample_cooldown=0`, `seed=42`.

| Run | Sampler | RANSAC + update pose | Points | Coherence ratio | Spikes | Outcome |
|---|---|---|---|---|---|---|
| `watermelon_final2` | uniform | no | 19,391 | 3.0 | 0 | published |
| `watermelon_final` | uniform | no | 19,380 | 3.0 | 0 | repeat of above |
| `v4` | uniform | yes | 19,382 | 7.2 | 2 | one pose outlier |
| `v1` | sift | yes | 17,972 | 8936 | 65 | incoherent |
| `v2` | sift | no | — | — | — | g2o Cholesky failure at 94% |

**Coherence ratio** is p99 / median of inter-keyframe step length. **Spikes**
counts steps exceeding 10x the median. Both are computed by
[`scripts/coherence_check.py`](scripts/coherence_check.py). Note that the
pairwise divergence table that script prints is only meaningful between repeats
of the *same* configuration.

Throughput on an NVIDIA A100 80GB, for the published configuration: 0.86 FPS
overall, 3.37 FPS tracking, 0.10 FPS mapping. The paper reports two to four
effective FPS overall and notes that localization and mapping run at
significantly different speeds; the mapping figure here is roughly an order of
magnitude below the tracking figure.


## Repository contents

```
patches/    patch against OneSLAM 05c1543 recording run configuration
scripts/    frame extraction, trajectory coherence check
configs/    camera intrinsics used
results/    per-run point clouds, trajectories, captured arguments
docs/       environment setup, module list
```

Intermediate pickles (`pose_point_map.pickle` and similar) are not included;
they are large and reproducible from the runs.

## Citing OneSLAM

Teufel T, Shu H, Soberanis-Mukul RD, Mangulabnan JE, Sahu M, Vedula SS, Ishii M,
Hager G, Taylor RH, Unberath M. *OneSLAM to map them all: a generalized approach
to SLAM for monocular endoscopic imaging based on tracking any point.*
International Journal of Computer Assisted Radiology and Surgery,
19:1259–1266, 2024. https://doi.org/10.1007/s11548-024-03171-6

## License

Code and documentation in this repository: see [LICENSE](LICENSE).
The watermelon video was filmed by the author and is released under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

OneSLAM itself is not redistributed here and is not covered by this license.
