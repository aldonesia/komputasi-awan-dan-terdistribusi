## Analisis 1 Instance - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

## 1. Bukti Distribusi Beban (Load Distribution Evidence)

Pengujian dilakukan dengan mengirimkan 300 request menggunakan concurrency 30 thread melalui Nginx Load Balancer.

Pada pengujian menggunakan 3 instance, hasil load test menunjukkan bahwa setiap instance menerima 100 request. Seluruh 300 request berhasil diproses tanpa kegagalan.

![Load Test 3 Instance](bukti/3.Instance_load_test.png)

Ketika jumlah instance ditambahkan menjadi 4, setiap instance menerima 75 request. Hal ini menunjukkan bahwa Nginx berhasil membagi beban secara merata ke seluruh instance yang tersedia.

![Load Test 4 Instance](bukti/4.Instance_load_test.png)

Hasil tersebut membuktikan bahwa penambahan instance dapat mengurangi jumlah request yang ditangani oleh setiap instance. Ibarat terdapat 20 request yang masuk, dengan 4 instance masing-masing dapat menangani 5 request apabila pembagiannya merata.

## 2. Perbandingan Horizontal Scaling dan Vertical Scaling

Berdasarkan hasil pengujian, diperoleh perbandingan berikut:

| Parameter | Vertical (1) | Horizontal (3) | Horizontal (4) |
|---|---:|---:|---:|
| Total request | 300 | 300 | 300 |
| Request berhasil | 300 | 300 | 300 |
| Request gagal | 0 | 0 | 0 |
| Latensi rata-rata | 471,55 ms | 64,34 ms | 58,64 ms |
| Throughput | 24,74 | 429,12 | 460,67 req/s |

Pada Vertical Scaling, seluruh request ditangani oleh satu instance meskipun telah diberikan resource sebesar 2 CPU dan RAM 1 GB. Sementara itu, Horizontal Scaling memungkinkan request dibagi ke beberapa instance sehingga beban tidak terpusat pada satu server.

Hasil pengujian menunjukkan bahwa Horizontal Scaling dengan 4 instance memiliki latensi lebih rendah dan throughput lebih tinggi dibandingkan dua skenario lainnya.

Menurut saya, Horizontal Scaling lebih sesuai untuk kasus TicketGo karena lonjakan pengguna dapat dibagi ke beberapa instance melalui Load Balancer. Namun, hasil simulasi ini belum membuktikan bahwa sistem mampu menangani satu juta pengguna dalam satu menit karena pengujian masih terbatas pada 300 request.

## 3. Keterbatasan Simulasi dan Auto-Scaling

Simulasi menggunakan Docker Compose masih memiliki keterbatasan karena penambahan instance dilakukan secara manual dengan mengubah konfigurasi `docker-compose.yml` dan `nginx.conf`.

Berbeda dengan layanan cloud seperti AWS Auto Scaling Group yang dapat menambah atau mengurangi instance berdasarkan metrik penggunaan resource, seperti CPU dan jumlah request.

Agar proses tersebut dapat berjalan otomatis, diperlukan beberapa komponen:

| Komponen | Fungsi |
|---|---|
| Metric Collector | Mengumpulkan data penggunaan CPU, memori, dan request. |
| Auto-Scaler | Menentukan kapan instance perlu ditambah atau dikurangi. |
| Health Check | Memeriksa kondisi instance. |
| Load Balancer | Membagikan trafik ke instance yang tersedia. |
| Scaling Policy | Mengatur batas dan kondisi penambahan instance. |

Pada penerapan TicketGo, penambahan instance juga perlu memperhatikan sinkronisasi data transaksi agar tidak terjadi pemesanan tiket ganda. Selain itu, Waiting Room dapat digunakan untuk mengatur antrean pengguna ketika penjualan tiket dibuka.

Penggunaan Auto Scaling juga membantu menghemat biaya karena jumlah instance dapat disesuaikan dengan kondisi trafik. Ketika trafik meningkat, instance ditambahkan, sedangkan ketika trafik menurun, instance dapat dikurangi.

Dengan demikian, simulasi ini memberikan gambaran dasar penerapan Horizontal Scaling dan Load Balancing, tetapi masih membutuhkan mekanisme otomatis dan pengelolaan data yang lebih baik untuk diterapkan pada lingkungan production.

## Kesimpulan

Berdasarkan pengujian, Nginx berhasil mendistribusikan 300 request secara merata ke 3 maupun 4 instance. Hasil eksperimen menunjukkan bahwa Horizontal Scaling memberikan performa lebih baik dibandingkan satu instance dengan resource lebih besar pada lingkungan pengujian ini.

Oleh karena itu, Horizontal Scaling yang dikombinasikan dengan Load Balancer dan Auto Scaling merupakan pendekatan yang lebih sesuai untuk menghadapi lonjakan trafik seperti pada kasus TicketGo.