"""
Tugas 10 - Load Test Sederhana

Mengirim banyak request konkuren ke Load Balancer (http://localhost:8080)
dan menghitung berapa kali masing-masing instance app menangani request,
untuk membuktikan distribusi beban.
"""

import time
import urllib.request
import urllib.error
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed

URL = "http://localhost:8080/"
TOTAL_REQUESTS = 300
MAX_WORKERS = 30


def send_request(_: int):
    start = time.perf_counter()
    try:
        with urllib.request.urlopen(URL, timeout=5) as resp:
            content = resp.read().decode("utf-8").strip()
            elapsed = time.perf_counter() - start
            # Format diharapkan: "Handled by instance: app1"
            instance = content.split(":")[-1].strip() if ":" in content else content
            return True, instance, elapsed
    except urllib.error.URLError as e:
        elapsed = time.perf_counter() - start
        return False, f"ERROR ({e.reason})", elapsed
    except Exception as e:
        elapsed = time.perf_counter() - start
        return False, f"ERROR ({e})", elapsed


def main():
    start_all = time.perf_counter()
    counts = Counter()
    success_count = 0
    fail_count = 0
    latencies = []

    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        futures = [executor.submit(send_request, i) for i in range(TOTAL_REQUESTS)]
        for fut in as_completed(futures):
            ok, label, elapsed = fut.result()
            latencies.append(elapsed)
            if ok:
                success_count += 1
            else:
                fail_count += 1
            counts[label] += 1

    total_time = time.perf_counter() - start_all
    avg_latency_ms = (sum(latencies) / len(latencies)) * 1000 if latencies else 0.0
    max_latency_ms = (max(latencies) * 1000) if latencies else 0.0

    print("=== HASIL LOAD TEST ===")
    print(f"Total Request : {TOTAL_REQUESTS} (Concurrency: {MAX_WORKERS})")
    print(f"Berhasil      : {success_count}")
    print(f"Gagal         : {fail_count}")
    print(f"Total Waktu   : {total_time:.2f} detik")
    print(f"Rata-rata Lat.: {avg_latency_ms:.2f} ms (Max: {max_latency_ms:.2f} ms)")
    print("\nDistribusi per Instance:")
    for inst, total in sorted(counts.items()):
        pct = (total / TOTAL_REQUESTS) * 100
        print(f"  - {inst}: {total} request ({pct:.1f}%)")


if __name__ == "__main__":
    main()