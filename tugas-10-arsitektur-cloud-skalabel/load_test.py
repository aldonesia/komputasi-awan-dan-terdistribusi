"""
Tugas 10 - Load Test Sederhana

Mengirim banyak request konkuren ke Load Balancer (http://localhost:8080)
dan menghitung berapa kali masing-masing instance app menangani request,
untuk membuktikan distribusi beban.
"""

import threading
import time
import urllib.request
from collections import Counter

TARGET_URL = "http://localhost:8080/"
TOTAL_REQUESTS = 300
CONCURRENCY = 30

hasil = Counter()
lock = threading.Lock()
latensi = []


def kirim_request():
    # TODO 1: lakukan GET request ke TARGET_URL, baca body response
    # (yang berisi INSTANCE_ID dari app/app.py), lalu update `hasil`
    # (Counter) dengan lock supaya thread-safe.
    start_request = time.perf_counter()

    try:
        with urllib.request.urlopen(TARGET_URL, timeout=5) as resp:
            body = resp.read().decode()
            # TODO 2: ekstrak instance_id dari `body` sesuai format response
            # yang kalian buat di app.py, lalu:
            # with lock:
            #     hasil[instance_id] += 1
            instance_id = body.split(": ", 1)[1].strip()
            durasi_request = time.perf_counter() - start_request

            with lock:
                hasil[instance_id] += 1
                latensi.append(durasi_request)

    except Exception as e:
        with lock:
            hasil["ERROR"] += 1


def main():
    print(f"Mengirim {TOTAL_REQUESTS} request dengan concurrency {CONCURRENCY} ...")
    start = time.perf_counter()

    threads = []
    for _ in range(TOTAL_REQUESTS):
        t = threading.Thread(target=kirim_request)
        threads.append(t)
        t.start()
        # TODO 3: batasi jumlah thread aktif bersamaan sesuai CONCURRENCY
        # (mis. dengan semaphore, atau proses batch per CONCURRENCY thread).
        if len(threads) >= CONCURRENCY:
            for thread in threads:
                thread.join()
            threads.clear()

    for t in threads:
        t.join()

    durasi = time.perf_counter() - start
    print(f"\nSelesai dalam {durasi:.2f} detik")
    print("Distribusi beban per instance:")
    for instance_id, jumlah in hasil.most_common():
        print(f"  {instance_id}: {jumlah} request")

    # Menghitung hasil pengujian
    gagal = hasil["ERROR"]
    berhasil = sum(hasil.values()) - gagal
    rata_rata_latensi = sum(latensi) / len(latensi) if latensi else 0
    throughput = berhasil / durasi if durasi > 0 else 0

    print("\nStatistik pengujian:")
    print(f"  Total request: {TOTAL_REQUESTS}")
    print(f"  Request berhasil: {berhasil}")
    print(f"  Request gagal: {gagal}")
    print(f"  Success rate: {berhasil / TOTAL_REQUESTS * 100:.2f}%")
    print(f"  Rata-rata latensi: {rata_rata_latensi * 1000:.2f} ms")
    print(f"  Throughput: {throughput:.2f} request/detik")


if __name__ == "__main__":
    main()
