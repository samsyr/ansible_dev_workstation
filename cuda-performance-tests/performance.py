import time

import torch


def benchmark(n, dtype):
    x = torch.randn(n, n, device="cuda", dtype=dtype)
    for _ in range(5):
        y = x @ x
    torch.cuda.synchronize()

    start = time.perf_counter()
    y = x @ x
    torch.cuda.synchronize()
    elapsed = time.perf_counter() - start
    tflops = 2 * n**3 / elapsed / 1e12
    print(f"{n}x{n} {dtype}: {elapsed:.4f}s, {tflops:.2f} TFLOPS")


if __name__ == "__main__":
    print("torch:", torch.__version__)
    print("torch.version.cuda:", torch.version.cuda)
    available = torch.cuda.is_available()
    print("cuda available:", available)
    if not available:
        raise SystemExit("ERROR: PyTorch cannot access CUDA")

    print("device:", torch.cuda.get_device_name(0))
    print("capability:", torch.cuda.get_device_capability(0))
    benchmark(8192, torch.float32)
    for size in (4096, 8192, 12288):
        benchmark(size, torch.float16)
    print("reserved GB:", torch.cuda.memory_reserved() / 1024**3)
