# Tugas 10 (Pekan 10) - Arsitektur Cloud yang Skalabel

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                            |
|--------------------------------|--------------|-------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Implementasi kode program, konfigurasi Docker Compose dan Nginx, load testing, troubleshooting, dokumentasi bukti pengujian, dan analisis 4 instance. |
| Erastus Liubeta Septian        | 103072400020 |                                                                                                                                                       |
| Assyifa Dwi Safitri            | 103072400064 |                                                                                                                                                       |
| Amirah Essary Yunsarah Sujuthi | 103072400077 |                                                                                                                                                       |

## Pembagian Tanggung Jawab

### Rovino Ramadhani

1. Melengkapi skeleton code dan seluruh bagian TODO pada `app/app.py`, `nginx/nginx.conf`, `docker-compose.yml`, dan
   `load_test.py`.
3. Mengimplementasikan Horizontal Scaling dengan tiga dan empat instance serta Vertical Scaling dengan satu instance.
4. Mengatur alokasi CPU dan RAM pada setiap skenario pengujian.
5. Mengembangkan load test dengan pengukuran distribusi request, latensi, throughput, dan success rate.
6. Melakukan pengujian terhadap ketiga skenario scaling.
7. Melakukan troubleshooting terhadap permasalahan konfigurasi Nginx, Docker Compose, dan orphan containers.
8. Mengumpulkan screenshot konfigurasi, status container, dan hasil load test sebagai bukti pengujian.
9. Menyusun analisis empat instance, termasuk penerapan pada TicketGo, keterbatasan manual scaling, serta efisiensi
   resource dan biaya pada lingkungan production.




# Jawaban Kelompok
## Analisis 3 Instance - Ditulis oleh Assyifa Dwi Safitri

## Analisis 4 Instance - Ditulis Oleh Rovino Ramadhani

Dengan menggunakan 4 instance, beban trafik yang sebelumnya ditangani oleh tiga instance dapat dibagi menjadi lebih
ringan. Ibarat terdapat 20 request yang masuk, dengan 4 instance masing-masing dapat menangani 5 request. Hasil
load test juga menunjukkan bahwa setiap instance mendapatkan jumlah request yang sama. Hal ini menjadi bukti bahwa Load
Balancer penting agar beban tidak menumpuk pada salah satu instance.

Namun, hasil tersebut belum tentu bisa dikatakan bagus karena pengujian dilakukan secara local menggunakan MacBook M3
Pro dengan RAM 36 GB. Spesifikasi tersebut belum tentu sebanding dengan server production yang kapasitas CPU dan RAM-nya
disesuaikan dengan kebutuhan aplikasi.

Load Balancer pada simulasi ini sudah bekerja sesuai kebutuhan, tetapi pada production tentu berbeda, apalagi jika
menggunakan banyak server yang berada di negara berbeda. Simulasi ini lebih menggambarkan bagaimana trafik dibagi
antar-container, mirip dengan konsep distribusi trafik antar-replika pada Kubernetes.

Terdapat beberapa hal yang perlu diperhatikan apabila konsep ini diterapkan pada TicketGo:

1. Sinkronisasi data

   Penambahan instance dapat membantu menangani trafik, tetapi perlu memperhatikan sinkronisasi data. Jangan sampai
   trafik berhasil ditangani dengan baik, tetapi terjadi masalah pada ketersediaan tiket karena data yang tidak sinkron
   antar-instance.

2. Manual Scaling

   Penambahan instance masih dilakukan secara manual melalui VS Code atau menggunakan `nano` apabila dilakukan langsung
   pada Linux Server. Cara ini kurang efektif karena trafik dapat meningkat secara tiba-tiba tanpa diprediksi oleh
   developer maupun DevOps. Di sinilah Kubernetes dengan fitur auto-scaling dapat digunakan untuk menyesuaikan jumlah
   replika berdasarkan kebutuhan.

3. Waiting Room

   Penambahan instance saja belum cukup untuk menangani kasus TicketGo. Akan lebih baik jika menggunakan Waiting Room
   seperti yang disediakan Cloudflare untuk membatasi jumlah pengguna yang masuk secara bersamaan.

   Konsepnya juga bisa dikombinasikan dengan sistem seperti aplikasi KAI, yaitu pengguna diberikan waktu tertentu untuk
   menyelesaikan pembayaran setelah melakukan pemesanan tiket.

Dari sisi penggunaan resource, ketika trafik sedang sepi, bisa saja dua instance sudah cukup untuk menangani seluruh
trafik, sedangkan dua instance lainnya menganggur. Sebaliknya, ketika trafik naik secara tiba-tiba, belum tentu 4
instance cukup untuk menangani seluruh request.

Instance yang dibuat tetapi tidak digunakan secara optimal juga dapat menjadi masalah dari sisi biaya. Apalagi jika
menggunakan layanan seperti AWS dengan sistem pay-as-you-go, perusahaan tetap berpotensi mengeluarkan biaya untuk
instance yang menganggur. Tanpa auto-scaling, perusahaan bisa mengalami pemborosan biaya server hanya untuk menangani
penjualan tiket dalam satu waktu tertentu.
## Analisis 1 Instance - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

## Analisis Horizontal & Vertical Scaling - Ditulis Oleh Erastus Liubeta Septian
## Kesimpulan Kelompok

