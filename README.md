# OneSLAM to Map Them All:OneSLAM on a non-endoscopic scene: a small reproduction study

This repository documents running [OneSLAM](https://github.com/arcadelab/OneSLAM)
(Teufel et al., IJCARS 2024) on a hand-held video of a watermelon — a scene
outside every domain the original paper evaluates.

The point is not the reconstruction itself. It is what had to be discovered to
get one, and what the pipeline does not tell you along the way.

## Summary of findings

1. **Point sampler choice decides whether the run is viable at all.** On this
   sequence, SIFT sampling fails in both localization configurations — producing
   either a trajectory with 65 out-and-back teleports, or a hard `g2o` Cholesky
   failure at 94% of frames. UNIFORM sampling at the identical point budget is
   stable.
2. **Point count does not rank reconstruction quality.** The broken SIFT run
   produced 17,972 points; the stable UNIFORM run produced 19,384. Ranking by
   map size alone would not separate them.
3. **`--update_localized_pose` injects isolated pose outliers without corrupting
   the map.** One keyframe jumps ~178x the median step and returns; the map is
   unchanged to within 2 points.
4. **Results are not reproducible under a fixed seed.** Three runs with identical
   arguments and `seed=42` produced 19,380 / 19,384 / 19,391 points, with maximum
   per-pose divergence of 0.27–0.75 against a median inter-keyframe step of ~0.18.
5. **`run_slam.py` records timing but not configuration.** A completed experiment
   directory contains no record of the arguments that produced it. A patch fixing
   this is in [`patches/`](patches/).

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
