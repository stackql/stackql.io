---
title: attach_policy_document
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - attach_policy_document
  - unggahan file
  - model context protocol
description: Alat MCP yang menerima satu dokumen kebijakan atau kepatuhan secara inline dan menyediakannya sebagai sumber daya MCP hanya baca, dipublikasikan saat ekstensi file diaktifkan
image: "/img/stackql-featured-image.png"
---

Menerima satu dokumen kebijakan atau kepatuhan sebagai teks, seperti kebijakan OPA/Rego, kumpulan kontrol kepatuhan, atau dokumen GRC lain, dan menyediakannya dalam mode hanya baca sebagai sumber daya MCP `stackql://policies/<id>`, sehingga agen dapat membacanya kembali saat memeriksa infrastruktur aktif terhadap dokumen tersebut.  Dokumen hanya disimpan di memori server.  Tersedia mulai StackQL `v1.1.975`.

Alat ini hanya dipublikasikan jika server berjalan dengan [ekstensi file](/command-line-usage/mcp#file-uploads) yang diaktifkan (`server.extensions.files.enabled: true`).

Lihat juga:
[[ Ringkasan MCP ]](/command-line-usage/mcp) [[ Ekstensi MCP ]](/command-line-usage/mcp#mcp-extensions) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Input {#inputs}

| Argumen | Wajib | Deskripsi |
|--|--|--|
|`document`|Ya|File sebagai `FileInput` MCP dengan isi byte secara inline: `id`, `mimeType`, dan `size` wajib, `data` membawa konten yang dikodekan base64 (RFC 4648, alfabet standar, dengan padding), dan `name` serta `digest` (`{"algorithm": "sha-256", "value": "<base64url, unpadded>"}`) bersifat opsional.|
|`label`|Tidak|Nama untuk dokumen.|

<br/>

File yang diterima adalah `.rego`, `.yaml`, `.yml`, `.json`, `.md`, `.txt`, dan `.csv`, dengan tipe media teks (`text/*`, `application/json`, `application/yaml`, atau `application/octet-stream` yang dinilai berdasarkan konten).  Dokumen harus berupa teks UTF-8 yang tidak kosong dan tidak lebih besar dari `server.extensions.files.max_inline_bytes` (1 MiB secara default, maksimal 2 MiB).  `data` yang tidak ada, base64 yang tidak valid, `size` yang tidak cocok dengan byte hasil dekode, file yang melebihi batas, hash yang salah, konten biner, atau file kosong mengembalikan error alat dan tidak menyimpan apa pun.

* * *

## Output {#output}

| Perender | Bentuk |
|--|--|
| Teks + tautan sumber daya | Ringkasan satu baris dan `resource_link` ke `stackql://policies/<id>`, dengan `<id>` dibuat oleh server |

<br/>

Baca kembali dokumen dengan `resources/read` pada URI yang dikembalikan.  Dokumen yang disimpan tidak bertahan setelah server dimulai ulang, dan setelah melewati 100 dokumen, dokumen terlama dihapus.

* * *

## Pengendalian {#gating}

Diizinkan di semua mode server.  Alat ini tidak menyentuh sumber daya cloud apa pun dan hanya menulis ke memori server, sehingga diklasifikasikan seperti operasi baca.  Catatan audit menyimpan nama, tipe media, ukuran, dan hash dokumen, tidak pernah kontennya.
