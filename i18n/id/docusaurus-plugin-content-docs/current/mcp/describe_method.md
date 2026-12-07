---
title: describe_method
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - mcp
  - describe_method
  - model context protocol
description: Alat MCP yang mengembalikan kontrak I/O bertipe untuk satu metode akses StackQL, dengan skema bersarang yang diperluas berdasarkan kedalaman atau jalur
image: "/img/stackql-featured-image.png"
---

Mengembalikan kontrak I/O bertipe untuk satu metode akses: input metode tersebut, termasuk field isi permintaan, dan field respons setiap baris.  Dari sinilah agen mendapatkan nama kolom: setiap baris membawa `param_type` bernilai `input_required` (predikat `WHERE` wajib dengan pencocokan persis), `input_optional`, atau `output` (field yang dapat direferensikan oleh `SELECT` atau `RETURNING`).  Sumber daya tidak memiliki satu daftar field tunggal, karena setiap metode mengembalikan bentuknya sendiri, jadi panggil alat ini untuk metode yang dipilih dari [`list_methods`](/mcp/list_methods) sebelum kueri pertama terhadap metode tersebut.

Mulai `v1.1.959`, hasilnya dangkal secara default: objek dan array bersarang diperluas satu tingkat, dengan jumlah anak dan penanda pemotongan di tempat skema berlanjut, dan deskripsi tidak disertakan.  Gunakan `depth` dan `path` untuk menelusuri field bersarang, dan `descriptions` untuk menyertakan deskripsi field.  Penemuan membaca dokumen provider yang telah diverifikasi dan tidak melakukan panggilan API provider.  Di rilis sebelumnya, alat ini selalu mengembalikan kontrak lengkap yang diperluas.

Lihat juga:
[[ Ringkasan MCP ]](/command-line-usage/mcp) [[ `list_methods` ]](/mcp/list_methods) [[ `run_select_query` ]](/mcp/run_select_query)

* * *

## Input {#inputs}

| Argumen | Wajib | Deskripsi |
|--|--|--|
|`provider`|Ya|Nama provider.|
|`service`|Ya|Layanan di bawah provider tersebut.|
|`resource`|Ya|Sumber daya di bawah `provider.service`.|
|`method`|Ya|Nama metode sebagaimana dikembalikan oleh [`list_methods`](/mcp/list_methods).|
|`depth`|Tidak|Jumlah tingkat skema bersarang yang diperluas.  Nilai default: `1`, maksimum `32`.|
|`path`|Tidak|Jalur bertitik ke field bersarang yang diperluas sebagai pengganti seluruh kontrak, misalnya `data__networkInterfaces.accessConfigs`.  Item array ditelusuri secara implisit.|
|`descriptions`|Tidak|`true` menyertakan deskripsi field.  Nilai default: `false`.|
|`param_type`|Tidak|Hanya mengembalikan field `input`, `output`, `input_required`, atau `input_optional`.|
|`include_global`|Tidak|`true` menyertakan kontrol kueri opsional yang dideklarasikan dokumen provider secara global, bukan per metode.  Nilai default: `false`.|
|`format`|Tidak|Rendering teks: `markdown` atau `json`.  Jika dihilangkan, menggunakan pengaturan render server.|

<br/>

Satu tampilan dibatasi hingga 4096 node skema; tampilan yang lebih besar gagal dengan error yang meminta `path` atau `depth` yang lebih sempit.  Tampilan yang sama tersedia di SQL melalui [`DESCRIBE METHOD`](/language-spec/describe) dan relasi `stackql_preview.metadata.method_fields`.

<br/>

:::info

Pengidentifikasi tidak boleh berisi spasi kosong, titik koma, atau garis miring terbalik; input seperti itu ditolak sebelum pernyataan apa pun disusun.  Mulai `v1.2.1025`, nama provider juga tidak boleh berisi tanda kutip, backtick, garis miring, atau `..`, dan nama seperti itu ditolak dengan `forbidden characters in provider`.

:::

* * *

## Output {#output}

| Perender | Bentuk |
|--|--|
| KV | Satu baris per field input dan output: nama, tipe, `param_type` (`input_required`, `input_optional`, atau `output`), `shape` (subset JSON Schema dengan properti atau item, enum, format, nama wire, jumlah anak, dan penanda pemotongan), dan, dengan `descriptions`, deskripsi |

* * *

## Pengendalian {#gating}

Diizinkan di semua mode server.  Hanya baca.

* * *

## Contoh {#example}

Coba prompt ini di klien MCP mana pun yang telah mendaftarkan server MCP StackQL:

```
Show me everything I need to know to call the insert method  
on Google Compute networks -- required parameters,  
optional parameters, and the request body shape.
```

Berikut contohnya di Claude Desktop:

<video autoPlay loop muted playsInline style={{maxWidth: '600px', width: '100%', display: 'block', margin: '0 auto', border: 'none', outline: 'none'}}>
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.webm" type="video/webm" />
  <source src="/img/videos/claude_desktop_mcp_describe_method_web.mp4" type="video/mp4" />
</video>
