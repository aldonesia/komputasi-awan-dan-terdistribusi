## Kesimpulan Kelompok

Berdasarkan hasil pengujian, penggunaan Nginx sebagai Load Balancer berhasil mendistribusikan trafik secara merata tanpa
kegagalan request. Horizontal Scaling menghasilkan latensi yang lebih rendah dan throughput yang lebih tinggi
dibandingkan Vertical Scaling pada simulasi ini.

Namun, penambahan instance secara manual masih memiliki keterbatasan dalam menghadapi perubahan trafik yang tidak dapat
diprediksi. Oleh karena itu, penerapan auto-scaling diperlukan agar kapasitas sistem dapat menyesuaikan kebutuhan trafik
secara otomatis, sekaligus menjaga ketersediaan layanan dan efisiensi penggunaan resource pada lingkungan production.