#!/bin/bash
# Stock llama.cpp (A) against ik_llama.cpp (B) on Qwen4-35B-A3B Q8_0, CPU only. Order A B B A A B, one session.
set -euo pipefail
W=${WORK:-$PWD/work}; T=${THREADS:-$(nproc)}; mkdir -p "$W/out"; cd "$W"
sudo apt-get update -qq && sudo apt-get install -y -qq build-essential cmake git python3-venv
[ -x venv/bin/hf ] || { python3 -m venv venv && venv/bin/pip -q install -U "huggingface_hub[hf_xet]"; }
venv/bin/hf download unsloth/Qwen4-35B-A3B-GGUF --include "Q8_0/*" --local-dir model
build(){ # name url commit
  [ -x "$1/build/bin/llama-bench" ] && return
  [ -d "$1" ] || git clone -q "$2" "$1"
  git -C "$1" checkout -q "$3"
  cmake -S "$1" -B "$1/build" -DGGML_NATIVE=ON -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release
  cmake --build "$1/build" -j"$(nproc)" --target llama-bench
}
build A https://github.com/ggml-org/llama.cpp 56354d960f6da37d0de1d52f3cc5254b24298423
build B https://github.com/ikawrakow/ik_llama.cpp d4d74c52acccec14581266c0f63c75b8b567f17f
M=model/Q8_0/Qwen4-35B-A3B-Q8_0-00001-of-00002.gguf; i=0
for a in A B B A A B; do
  i=$((i+1)); if [ $a = A ]; then load="-lm none"; else load="-mmp 0"; fi   # both: weights fully in RAM
  sync; echo 3 | sudo tee /proc/sys/vm/drop_caches >/dev/null
  echo "run $i: $a"; "$a/build/bin/llama-bench" -m $M -t "$T" -ngl 0 -fa 1 $load -p 512 -n 128 -r 3 | tee "out/$i-$a.txt"
done
