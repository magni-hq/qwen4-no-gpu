# Qwen4-35B with no GPU

[![Two grids of dots, one dot per token. ik_llama.cpp finishes in 7.0 seconds, stock llama.cpp in 12.3.](film.png)](film.mp4)

Click the picture for the real-time film.

Qwen4-35B-A3B answering on 8 Xeon cores. One request at a time, full 8-bit weights, no GPU in the machine.

| | Stock llama.cpp | ik_llama.cpp |
|---|---|---|
| Reading the prompt | 87.8 tok/s | **348.9 tok/s** (3.97x) |
| Writing the answer | 19.9 tok/s | **23.0 tok/s** (1.15x) |
| GSM8K, first 200 | 91.5% | 92.0% |

The faster engine is [ik_llama.cpp](https://github.com/ikawrakow/ik_llama.cpp), an open-source fork of [llama.cpp](https://github.com/ggml-org/llama.cpp). We did not write it. We measured both on the same machine in the same session.

## Run it

You need a Linux machine with 128 GB of RAM and a Xeon with AMX (Sapphire Rapids or newer). We used an AWS `r7i.4xlarge`, which cost $0.39 an hour as a spot instance on 2026-12-07.

```bash
bash run.sh
```

It builds both engines at the commits we measured, downloads the weights, and runs them in the order A B B A A B. `run.sh` is the speed half of our measurement script, with the paths changed. The shortened version has not been run end to end yet.

Every measured run is in [results.json](results.json).

## What to know before you quote this

- The numbers are medians of three runs of `llama-bench`, 512 tokens in and 128 out.
- It is one user at a time. We have no fair result for several users at once.
- Cheap per hour is not cheap per token: at 23 tok/s, $0.39 an hour is about $4.75 per million output tokens.
- The film plays in real time. It is drawn from the measured speeds above, not recorded from a screen.
