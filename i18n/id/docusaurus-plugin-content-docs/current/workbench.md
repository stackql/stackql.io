---
title: StackQL Workbench
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - stackql workbench
  - aplikasi desktop
  - editor kueri
  - ide sql
  - obrolan
  - agen ai
  - mcp
  - github copilot
description: StackQL Workbench adalah aplikasi desktop untuk Windows dan macOS dengan antarmuka obrolan, penjelajah provider, editor kueri, Query Library, dan log aktivitas.
image: "/img/workbench/workbench-chat-chart.png"
slug: /workbench
---

StackQL Workbench adalah aplikasi desktop untuk Windows dan macOS yang berjalan di atas mesin `stackql` yang terinstal di komputer yang sama. Aplikasi ini menyediakan dua cara untuk bekerja dengan provider: antarmuka obrolan, tempat model menulis dan menjalankan pernyataan StackQL di bawah kontrol keamanan mesin, dan editor kueri dengan penjelajah provider untuk pernyataan yang Anda tulis sendiri. Keduanya menampilkan setiap pernyataan sebagai SQL dan mencatatnya di log aktivitas.

Workbench diinstal oleh penginstal MSI Windows dan PKG macOS StackQL, di samping biner `stackql`. Kode sumbernya ada di [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench) di GitHub (lisensi MIT).

## Instalasi {#installing}

Workbench tidak memiliki penginstal sendiri. Instal StackQL dengan MSI atau PKG dari [halaman instalasi](/installing-stackql), dan Workbench ikut terinstal bersamanya.

| Platform | Penginstal | Yang dibutuhkan Workbench |
|---|---|---|
| Windows x64 dan arm64 | `stackql_windows_amd64.msi` atau `stackql_windows_arm64.msi`, yang menginstal `stackql-workbench.exe` di samping `stackql.exe`, dengan pintasan **StackQL Workbench** di menu Mulai dan di desktop. Paket Chocolatey menginstal MSI yang sama. | Runtime Microsoft Edge WebView2, yang merupakan bagian dari Windows 11 dan sudah ada di sebagian besar komputer Windows 10. Jika runtime ini tidak ada, Workbench memberi tahu hal tersebut saat dimulai, dengan tautan ke petunjuk instalasi dari Microsoft. |
| macOS, Apple Silicon dan Intel | `stackql_darwin_multiarch.pkg`, yang menginstal `StackQL Workbench.app` ke `/Applications` dan `stackql` ke `/usr/local/bin` | macOS 13 atau yang lebih baru. Di macOS yang lebih lama, PKG hanya menginstal `stackql`. |

Arsip ZIP, Homebrew, skrip instalasi PowerShell, dan paket Linux hanya menginstal `stackql`. Penginstal menyertakan Workbench mulai StackQL [v1.1.959](https://github.com/stackql/stackql/releases/tag/v1.1.959). [v1.2.1028](https://github.com/stackql/stackql/releases/tag/v1.2.1028) menyertakan Workbench 0.2.0.

Workbench menggunakan mesin yang diinstal bersamanya: `stackql.exe` di folder yang sama di Windows, `/usr/local/bin/stackql` di macOS. Jalur yang ditetapkan di **Settings** menggantikannya. Variabel lingkungan `STACKQL_BIN` tidak digunakan oleh aplikasi yang terinstal, dan bilah status memberi tahu hal itu jika variabel tersebut ditetapkan.

## Jendela {#the-window}

Workbench terbuka di tampilan obrolan. Menu samping digunakan untuk beralih antara **Chat**, **Explorer**, **Library**, dan **Activity**, serta untuk membuka **Settings**. Bilah menu (**File**, **Edit**, **View**, **Query**, **Providers**, **Help**) menyediakan pilihan yang sama, dan **View** mengatur tema: terang, gelap, atau mengikuti pengaturan sistem.

Bilah status menampilkan keadaan mesin, versinya, dan alamat listener protokol komunikasi Postgres milik mesin di `127.0.0.1`. Mengklik alamat tersebut akan menyalin string koneksi, `postgres://stackql@127.0.0.1:<port>/stackql?sslmode=disable`, yang dapat digunakan oleh klien Postgres mana pun di komputer yang sama selama Workbench berjalan. Mengklik keadaan mesin akan menampilkan biner mesin, folder datanya, dan tombol **Restart**.

Workbench terhubung ke mesin melalui dua kanal terpisah. Penjelajah dan editor kueri mengirim pernyataan ke [`stackql srv`](/command-line-usage/srv) melalui protokol komunikasi Postgres di `127.0.0.1`. Obrolan menggunakan [server MCP](/command-line-usage/mcp) milik mesin, `stackql mcp`, melalui stdio. Workbench sendiri yang memulai dan menghentikan kedua proses tersebut; tidak ada yang tetap berjalan setelah aplikasi ditutup.

## Obrolan {#chat}

Ajukan pertanyaan tentang provider Anda dalam bahasa alami. Asisten mencari tahu apa yang disediakan provider, menulis pernyataan StackQL, dan menjalankannya melalui [alat MCP](/mcp) milik mesin, lalu menjawab.

![Giliran obrolan di StackQL Workbench yang dijawab dengan diagram batang](/img/workbench/workbench-chat-chart.png)

Selain jawabannya, sebuah giliran dapat menampilkan:

- **Langkah**: apa yang dilakukan asisten dalam prosesnya, setiap panggilan alat dengan SQL atau argumennya, jumlah baris, dan durasinya. Daftar ini terbuka selama giliran berjalan dan tertutup saat giliran selesai. Baris judulnya menampilkan penggunaan token giliran tersebut seperti yang dilaporkan oleh penyedia model: token masuk, berapa banyak di antaranya yang dibaca dari cache prompt, dan token keluar.
- **Kumpulan hasil**: baris yang menjadi dasar jawaban, dalam bentuk tabel. Klik kolom untuk mengurutkan berdasarkan kolom tersebut. Kontrol pada kartu menampilkan pernyataan, mengunduh baris sebagai CSV, atau membukanya di grid hasil pada penjelajah.
- **Diagram**: minta diagram, plot, atau tren, dan asisten akan menggambarnya dari hasil: diagram batang, garis, area, lingkaran, atau sebar. **Chart** dan **Table** beralih antara dua tampilan dari baris yang sama.

![Langkah giliran obrolan dalam keadaan terbuka, dengan SQL yang dijalankan asisten dan tabel hasilnya](/img/workbench/workbench-chat-steps.png)

Chip di atas giliran menampilkan backend dan model yang digunakan, mode keamanan, dan, untuk agen yang didelegasikan, alat yang diberikan kepadanya. Pernyataan yang gagal dalam proses menuju jawaban tidak dicantumkan di percakapan: asisten memperbaikinya lalu melanjutkan, dan kegagalan tersebut ditulis ke log aplikasi (**Help -> Show Log File**). Tampilan [Aktivitas](#activity) mencantumkan setiap pernyataan yang dijalankan asisten, baik yang gagal maupun tidak. Di bawah percakapan kosong, Workbench menyarankan pertanyaan yang diambil dari entri [Query Library](#query-library) untuk provider yang telah Anda instal.

### Backend model {#model-backends}

Obrolan memerlukan backend model. Penjelajah, editor kueri, Query Library, dan log aktivitas berfungsi tanpa backend model. Saat pertama kali Anda mengirim pesan tanpa backend yang ditetapkan, pengaturan backend model akan terbuka (**File -> Model Backend...**).

| Backend | Login | Catatan |
|---|---|---|
| GitHub Copilot | Login yang sudah dimiliki GitHub Copilot CLI di komputer ini. Instal CLI tersebut dan jalankan `copilot login` sekali. Workbench tidak pernah melihat login tersebut. | Permintaan dihitung dalam penggunaan paket Copilot Anda. **List models** menampilkan setiap model beserta biaya satu permintaan. CLI hanya diberi alat mesin dan tidak ada yang lain: tanpa shell dan tanpa akses file. |
| Gemini | Kunci API | **List models** membaca model yang dapat digunakan oleh kunci tersebut. |
| Anthropic | Kunci API | Sama seperti di atas. |
| OpenAI-compatible | Kunci API, atau tanpa kunci untuk server lokal | Mencakup OpenAI dan server inferensi lokal yang mengimplementasikan Chat Completions API. Tetapkan URL dasar server. |

Kunci API disimpan di penyimpanan rahasia sistem operasi (Windows Credential Manager, macOS Keychain), satu per backend, dan tidak pernah ditulis ke file pengaturan atau ditampilkan di aplikasi. Dengan backend berbasis kunci API, kueri yang tidak saling bergantung dan diminta model dalam satu langkah dijalankan secara bersamaan.

Backend GitHub Copilot memiliki pengaturan eksperimental, nonaktif secara default, yang memungkinkan agen menyerahkan bagian dari permintaan yang mencakup beberapa provider, layanan, atau sumber daya kepada subagen. Subagen mendapatkan alat mesin dan mode keamanan yang sama, dan tidak ada yang lain.

![Bagian backend model di pengaturan StackQL Workbench](/img/workbench/workbench-settings-model-backend.png)

### Mode keamanan dan persetujuan {#safety-modes-and-approvals}

Mode keamanan dipilih di samping kotak pesan dan diteruskan ke server MCP milik mesin sebagai [mode server](/command-line-usage/mcp#server-modes). Mesin mengklasifikasikan setiap pernyataan dan menegakkan mode tersebut; Workbench tidak menjalankan pengklasifikasi sendiri.

| Mode | `SELECT` dan metadata | `INSERT`, `UPDATE`, `REPLACE` | `DELETE` | `EXEC` |
|---|---|---|---|---|
| Read only | dijalankan | ditolak | ditolak | ditolak |
| Safe (default) | dijalankan | perlu persetujuan | perlu persetujuan | perlu persetujuan |
| Delete safe | dijalankan | dijalankan | perlu persetujuan | perlu persetujuan |
| Full access | dijalankan | dijalankan | dijalankan | dijalankan |

Dengan backend berbasis kunci API, pernyataan yang memerlukan persetujuan muncul sebagai kartu persetujuan pada langkah yang mengusulkannya, dengan SQL persis seperti yang akan dijalankan, dan hanya dijalankan jika Anda menyetujuinya. GitHub Copilot CLI tidak meneruskan permintaan persetujuan dari mesin, sehingga dengan backend tersebut pernyataan yang memerlukan persetujuan ditolak oleh mesin alih-alih dimintakan persetujuan. Pernyataan yang tidak memerlukan persetujuan tetap dijalankan.

## Penjelajah dan editor kueri {#explorer-and-query-editor}

Tampilan **Explorer** berisi pohon provider, editor kueri, dan grid hasil.

![Penjelajah StackQL Workbench dengan provider github yang diperluas, kueri di editor, dan hasilnya](/img/workbench/workbench-explorer.png)

Pohon mencantumkan provider yang terinstal dan, di bawah setiap provider, layanan, sumber daya, field, dan metodenya. Metode menampilkan verba SQL miliknya (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `EXEC`), **Inputs** dengan input wajib yang ditandai, dan **Outputs**. Pohon dibaca dari mesin dengan pernyataan `SHOW` dan `DESCRIBE` saat Anda membukanya. Provider yang memiliki versi lebih baru di registri diberi penanda **UPDATE**. Dari penjelajah, Anda juga dapat:

- menambahkan provider dari registri (**Providers -> Add from Registry...**), atau memperbarui provider dari menu konteksnya
- melompat ke sumber daya berdasarkan nama dengan **Go to Resource** (Ctrl+P), atau memfilter pohon
- membuat pernyataan dari menu konteks sumber daya (**Generate SELECT**) atau metode (**Generate SELECT statement**, **Generate INSERT statement**, dan seterusnya). Pernyataan tersebut terbuka di tab editor baru sebagai template, dengan `<name>` di tempat yang memerlukan nilai, dan tidak dijalankan
- menjalankan `DESCRIBE EXTENDED` pada sumber daya, menyisipkan nama field ke editor, atau menyalin nama yang memenuhi syarat

Editor memiliki tab, penyorotan sintaksis SQL, dan pelengkapan nama provider, layanan, sumber daya, dan field dari apa yang telah dimuat oleh penjelajah. **Run** (Ctrl+Enter) menjalankan pernyataan di editor satu per satu; Ctrl+Shift+Enter menjalankan teks yang dipilih atau pernyataan di posisi kursor. Riwayat pernyataan mencantumkan apa yang telah Anda jalankan, mulai dari yang terbaru, dan membuka pernyataan di tab baru. **Copy as CLI** menyalin perintah `stackql exec` untuk pernyataan tersebut, untuk PowerShell di Windows dan shell POSIX di macOS.

Di grid hasil, klik kolom untuk mengurutkan berdasarkan kolom tersebut. Nilai JSON bersarang terbuka di penampil sel dengan pemformatan rapi dan opsi salin. Hasil dapat diekspor sebagai CSV atau JSON, atau disalin sebagai tabel Markdown. **Messages** menampilkan pemberitahuan mesin untuk pernyataan tersebut, tempat alasan provider atas hasil yang kosong muncul. Mesin tidak dapat membatalkan pernyataan yang sedang berjalan, sehingga kueri yang berjalan lama menawarkan **Stop waiting**, dan pernyataan tersebut mungkin tetap selesai di mesin.

## Query Library {#query-library}

Tampilan **Library** mencantumkan entri [Query Library StackQL](pathname:///docs/query-library/), yang dikelompokkan berdasarkan kasus penggunaan, dengan pencarian dan opsi untuk hanya menampilkan entri dengan provider yang sudah terinstal. Entri menampilkan deskripsi, provider, nilai yang perlu diisi, serta kueri dan variasinya. **Open in editor** membuka pernyataan di tab editor baru, dengan `{{name}}` di tempat nilai harus diisi. Tidak ada yang diisi atau dijalankan.

![Query Library di StackQL Workbench dengan sebuah entri terbuka](/img/workbench/workbench-library.png)

Query Library diambil dari repositori Query Library dan disimpan di cache; jika repositori tidak dapat dijangkau, salinan dari cache ditampilkan dan ditandai sebagai salinan cache.

## Aktivitas {#activity}

Tampilan **Activity** mencantumkan setiap pernyataan yang dijalankan dari editor dan setiap panggilan alat yang dilakukan asisten, mulai dari yang terbaru, dengan waktu, siapa yang menjalankannya (**You** atau **Agent**), mode keamanan, pernyataan, durasi, jumlah baris, dan hasil akhirnya (dijalankan, gagal, ditolak, disetujui, tidak disetujui, atau berhenti menunggu). Daftar ini dapat difilter berdasarkan siapa yang menjalankan pernyataan dan berdasarkan hasil akhir, dan daftar yang ditampilkan dapat disimpan sebagai JSONL.

![Log aktivitas StackQL Workbench](/img/workbench/workbench-activity.png)

Entri asisten berasal dari [log audit](/command-line-usage/mcp#audit-log) MCP milik mesin, sehingga hasil akhirnya adalah keputusan mesin itu sendiri. Log audit tidak mencatat jumlah baris, sehingga baris agen tidak menampilkannya.

## Kredensial {#credentials}

Kredensial provider adalah variabel lingkungan yang dibaca oleh mesin, sama seperti untuk perintah `stackql`. Lihat dokumentasi setiap provider untuk variabel yang dibutuhkannya. Workbench menampilkan variabel mana yang telah ditetapkan dan tidak pernah menampilkan nilainya.

- **Windows**: mesin mendapatkan variabel dari akun pengguna Anda dan dari komputer. Variabel yang ditetapkan saat Workbench terbuka, dengan `setx` atau di pengaturan sistem, digunakan setelah Anda memilih **Providers -> Reload Credentials**, yang memulai ulang mesin. Workbench tidak perlu ditutup.
- **macOS**: aplikasi yang dimulai dari Finder atau Dock tidak melihat variabel yang diekspor di profil shell, jadi gunakan file kredensial.

File kredensial ditetapkan di **Settings -> Credentials file** dan diteruskan ke mesin dengan flag [`--env.file`](/command-line-usage/global-flags). File dotenv menerima satu `KEY=VALUE` per baris, sehingga nilai yang terdiri dari beberapa baris, seperti kunci akun layanan Google, menghentikan mesin saat dimulai dengan `expected KEY=VALUE on line N`. Tulis nilai seperti itu dalam satu baris, atau gunakan file `.json`, `.yaml`, atau `.toml` yang berisi pemetaan datar dari nama ke nilai. Menyimpan pengaturan tersebut akan memulai ulang mesin.

## Pengaturan {#settings}

**Settings** (Ctrl+,) memiliki dua bagian. Setiap jalur dapat diketik atau dipilih dengan **Browse**.

- **Engine**: lokasi `stackql`, folder data mesin, dan file kredensial. Folder data adalah tempat mesin menyimpan provider yang telah diunduhnya. Secara default, folder ini adalah `.stackql` di folder home Anda, yang juga digunakan oleh perintah `stackql`, sehingga provider yang diunduh oleh salah satunya juga tersedia bagi yang lain. Menyimpan pengaturan mesin akan memulai ulang mesin.
- **Model backend**: lihat [Backend model](#model-backends).

Workbench tidak menulis apa pun ke folder tempat aplikasi ini diinstal. Workbench menyimpan statusnya per pengguna:

| Yang disimpan | Windows | macOS |
|---|---|---|
| Pengaturan, riwayat pernyataan, log audit agen, dan log aplikasi | `%APPDATA%\io.stackql.workbench` | `~/Library/Application Support/io.stackql.workbench` |
| Ikon provider dan Query Library dalam cache | `%LOCALAPPDATA%\io.stackql.workbench` | `~/Library/Caches/io.stackql.workbench` |
| Provider yang diunduh oleh mesin | `%USERPROFILE%\.stackql` | `~/.stackql` |

## Pintasan keyboard {#keyboard-shortcuts}

Di macOS, gunakan Cmd sebagai pengganti Ctrl.

| Pintasan | Tindakan |
|---|---|
| Ctrl+N | Obrolan baru |
| Ctrl+1, Ctrl+2, Ctrl+3, Ctrl+4 | Chat, Explorer, Activity, Library |
| Ctrl+P | Melompat ke sumber daya |
| Ctrl+B | Menampilkan atau menyembunyikan menu samping |
| Ctrl+T | Tab editor baru |
| Ctrl+Enter | Menjalankan |
| Ctrl+Shift+Enter | Menjalankan teks yang dipilih atau pernyataan saat ini |
| Ctrl+, | Settings |

Issue dan permintaan fitur dikirim ke [stackql/stackql-workbench](https://github.com/stackql/stackql-workbench/issues), yang juga dapat dijangkau dari **Help -> Report an Issue**.
