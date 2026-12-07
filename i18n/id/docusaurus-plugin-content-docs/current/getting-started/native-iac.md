---
title: IaC native (pratinjau)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastruktur sebagai kode
  - iac
  - status yang diinginkan
  - penyelarasan
  - pratinjau
description: "Menyelaraskan, mempratinjau, menerapkan, membongkar, dan memulihkan deployment cloud dari spesifikasi status yang diinginkan dengan SQL pada relasi stackql_preview.iac, fitur pratinjau StackQL."
image: "/img/stackql-featured-image.png"
---

Lihat juga:  
[[ Transaksi ]](/language-spec/transactions) [[ Sesi provider dan rahasia ]](/getting-started/provider-sessions) [[` mcp `]](/command-line-usage/mcp) [[ Flag global ]](/command-line-usage/global-flags)

StackQL menyediakan mesin status yang diinginkan sebagai relasi SQL di bawah `stackql_preview.iac`.  Koleksi sumber daya bernama, yang dideklarasikan dalam spesifikasi sumber daya JSON atau dirender dari blueprint bawaan, diselaraskan dengan `INSERT`, dipratinjau dengan `SELECT`, dibongkar dengan `DELETE`, dan dipulihkan dengan `UPDATE`.  StackQL mencatat sumber daya yang dikelolanya, beserta identitas dan dependensinya, dalam buku besar lokal, dan eksekusi berikutnya terhadap koleksi yang sama menggunakan buku besar tersebut untuk memperbarui atau menghapus sumber daya yang sama.  Buku besar menyimpan kepemilikan dan progres, bukan salinan atribut sumber daya: status yang diinginkan dibandingkan dengan status aktual di provider pada setiap eksekusi.

:::caution[Pratinjau]

IaC native adalah fitur pratinjau: perilaku, sintaksis, dan output dapat berubah antarrilis tanpa pemberitahuan, jadi jangan mengandalkannya di produksi.  Verba SQL yang dijelaskan di sini tersedia mulai StackQL `v1.1.975`.  Rilis dari `v1.0` hingga `v1.1.959` menggunakan `SELECT` pada `stackql_preview.iac.run` dan `stackql_preview.iac.destroy` sebagai gantinya; kedua bentuk tersebut tidak lagi diterima.

:::

IaC native terpisah dari [stackql-deploy](https://stackql-deploy.io/), framework deployment StackQL, yang menjalankan kueri StackQL biasa dari manifes dan tidak menyimpan status sendiri.

## Mengaktifkan IaC native {#enabling-native-iac}

Relasi ini hanya ada jika StackQL dimulai dengan aktivasi eksplisit fitur pratinjau.  Tanpa aktivasi tersebut, pernyataan gagal dengan `could not locate table`:

```bash
stackql shell --preview '{"unstable":true}'
```

Flag yang sama berfungsi dengan `exec`, `srv`, dan `mcp`.  Kunci `iacStateRoot` pada `--preview` memindahkan buku besar dari lokasi default di bawah root aplikasi (lihat [Buku besar dan lokasi status](#ledger-and-state-location)):

```bash
stackql shell --preview '{"unstable":true,"iacStateRoot":"/srv/stackql/iac"}'
```

Penyelarasan, pratinjau, dan pembongkaran juga memerlukan kredensial untuk provider dalam spesifikasi, yang di-resolve seperti untuk kueri lainnya.

## Relasi dan verba {#relations-and-verbs}

<div className="table-stack-mobile">

| Pernyataan | Efek |
|--|--|
| `INSERT INTO stackql_preview.iac.run` | Menyelaraskan koleksi ke status yang diinginkan: membuat, memperbarui, atau membiarkan setiap sumber daya tidak berubah. |
| `DELETE FROM stackql_preview.iac.run` | Membongkar sumber daya koleksi, menggunakan identitas dan dependensi di buku besar.  Sumber daya dependen dihapus terlebih dahulu. |
| `SELECT ... FROM stackql_preview.iac.plan` | Mempratinjau penyelarasan: satu baris per sumber daya dengan tindakan yang direncanakan dan set perubahan.  Membaca buku besar dan status provider; tidak mengirim mutasi dan tidak menulis apa pun. |
| `INSERT INTO stackql_preview.iac.plan` | Menerapkan set perubahan yang dikembalikan oleh pratinjau. |
| `UPDATE stackql_preview.iac.recover` | Mencatat hasil yang diverifikasi operator untuk entri buku besar yang tertunda.  Hanya buku besar lokal; tanpa panggilan ke provider. |
| `SELECT ... FROM stackql_preview.iac.ledger` | Membaca identitas dan fase sumber daya.  Tanpa penguncian, jurnal, atau panggilan ke provider. |
| `INSERT INTO stackql_preview.iac.run (blueprint, ...)` | Menyelaraskan blueprint bawaan seperti `aws_vpc_subnet`. |

</div>

<br/>

Verba lain ditolak dengan pesan yang menyebutkan pernyataan yang harus digunakan, misalnya `SELECT` dari `run`:

```sql
/*
SELECT * FROM stackql_preview.iac.run WHERE collection = 'demo';
-- FAILS with use INSERT INTO stackql_preview.iac.run to converge or DELETE FROM stackql_preview.iac.run to destroy
*/
```

### Penemuan {#discovery}

`SHOW` dan `DESCRIBE` mencantumkan relasi dan apa yang diterima relasi tersebut, tidak memerlukan koleksi, dan tidak melakukan panggilan ke provider:

```sql
SHOW RESOURCES IN stackql_preview.iac;
```

```
|----------------|------------------------------------|
|      name      |                 id                 |
|----------------|------------------------------------|
| run            | stackql_preview.iac.run            |
|----------------|------------------------------------|
| recover        | stackql_preview.iac.recover        |
|----------------|------------------------------------|
| ledger         | stackql_preview.iac.ledger         |
|----------------|------------------------------------|
| plan           | stackql_preview.iac.plan           |
|----------------|------------------------------------|
| aws_vpc_subnet | stackql_preview.iac.aws_vpc_subnet |
|----------------|------------------------------------|
```

`SHOW METHODS` menampilkan verba dan input wajib suatu relasi:

```sql
SHOW METHODS IN stackql_preview.iac.run;
```

```
|------------|------------------------------------|---------|
| MethodName |           RequiredParams           | SQLVerb |
|------------|------------------------------------|---------|
| run        | collection, one of                 | INSERT  |
|            | blueprint/resources/resources_file |         |
|------------|------------------------------------|---------|
| destroy    | collection                         | DELETE  |
|------------|------------------------------------|---------|
```

`SHOW METHODS IN stackql_preview.iac.plan` mencantumkan `preview` (`SELECT`, memerlukan `collection` dan `resources`) dan `apply` (`INSERT`, memerlukan `collection` dan `change_set`).  `DESCRIBE stackql_preview.iac.plan` mencantumkan lima kolom pratinjau, dan `DESCRIBE EXTENDED stackql_preview.iac.aws_vpc_subnet` mencantumkan input suatu blueprint.  `DESCRIBE` pada `run`, `ledger`, atau `recover` menjawab bahwa relasi tersebut menerima spesifikasi, bukan kolom.

## Aturan pernyataan {#statement-rules}

- Selalu gunakan nama yang sepenuhnya memenuhi syarat `stackql_preview.iac.<relation>`.
- `INSERT` memerlukan daftar kolom dan tepat satu baris `VALUES`.
- Setiap nilai adalah literal string atau numerik; ekspresi seperti `concat(...)` ditolak.  JSON ditulis dalam literal string SQL.  [Variabel sesi](/getting-started/session-variables) (`$name`) di-resolve menjadi literal terlebih dahulu dan diterima.
- `WHERE` hanya menerima predikat `column = literal` yang dihubungkan dengan `AND`; `LIKE`, `>`, `OR`, dan `ORDER BY` ditolak.
- Dengan `RETURNING *`, pernyataan mengembalikan baris hasilnya.  Tanpa klausa tersebut, penyelarasan atau pembongkaran tetap berjalan hingga selesai, tidak mengembalikan baris, dan gagal jika ada sumber daya yang gagal atau belum tuntas.
- Sumber daya yang gagal, mengalami error, atau belum tuntas membuat pernyataan gagal, dan `stackql exec` keluar dengan status `1`; baris diagnostik tetap dikembalikan dengan `RETURNING *`.

## Parameter {#parameters}

| Parameter | Digunakan oleh | Aturan |
|--|--|--|
| `collection` | setiap pernyataan | Wajib.  Prefiks kunci buku besar, cakupan sewa, dan cara eksekusi berikutnya merujuk ke sumber daya yang sama. |
| `resources` | `run` `INSERT`, `plan` `SELECT` | [Spesifikasi sumber daya](#resource-specification) JSON inline.  Satu-satunya sumber yang diterima pratinjau. |
| `resources_file` | `run` `INSERT` | Jalur ke file spesifikasi JSON, dibaca oleh proses StackQL. |
| `blueprint` | `run` `INSERT` | Pengidentifikasi [blueprint](#blueprints), misalnya `aws_vpc_subnet`; input blueprint tersebut menjadi kolom tambahan. |
| `inputs` | `run` `INSERT`, `plan` | Satu objek JSON berisi input pengikatan.  Angka JSON mempertahankan presisinya; string adalah nilai literal, bukan SQL atau template. |
| `inputs_file` | `run` `INSERT`, `plan` | Jalur ke file yang berisi objek yang sama.  Berikan `inputs` atau `inputs_file`, bukan keduanya. |
| `state` | setiap pernyataan | Nama direktori opsional, relatif terhadap dan berada di dalam root status IaC.  Nilai default: root itu sendiri. |
| `region` dan kolom lainnya | `run`, `plan` | Tidak digunakan oleh StackQL: diteruskan sebagai cakupan eksekusi (parameter provider).  Ditolak oleh `ledger` dan `recover`. |
| `run_id` | `run` | Opsional.  Jika dihilangkan, StackQL memberi setiap eksekusi ID unik `<UTC timestamp>-<random>`; ID eksplisit harus unik dalam direktori status. |
| `prune` | `run` `INSERT`, `plan` `SELECT` | Opsional, `0` (default) atau `1`.  Dengan `1`, sumber daya yang tercatat di buku besar koleksi tetapi tidak ada dalam spesifikasi akan dihapus.  Lihat [Memangkas sumber daya yang dihilangkan](#pruning-omitted-resources).  Mulai `v1.2.1025`. |
| `change_set` | `plan` `INSERT` | Wajib.  String `change_set` dari baris pratinjau. |
| `keys` | `run` `DELETE` | Opsional.  Array JSON yang tidak kosong berisi kunci sumber daya untuk pembongkaran parsial, misalnya `'["aws/ec2/subnet"]'`. |
| `resource_key` | `ledger`, `recover` | Filter opsional pada `ledger`; wajib pada `recover`. |
| `version`, `outcome`, `identity` | `recover` | Lihat [Pemulihan](#recovery). |

<br/>

`INSERT INTO stackql_preview.iac.run` memerlukan tepat satu dari `blueprint`, `resources`, atau `resources_file`.  `SELECT FROM stackql_preview.iac.plan` memerlukan `collection` dan `resources`.  `ledger` hanya menerima `collection`, `state`, dan `resource_key`.  `recover` menerima `collection`, `state`, `resource_key`, dan `version` di `WHERE`, serta hanya `outcome` dan `identity` di `SET`.

## Spesifikasi sumber daya {#resource-specification}

Spesifikasi adalah daftar sumber daya dalam JSON, atau objek dengan anggota `resources` yang berisi daftar tersebut.  Kunci sumber daya harus unik.  Setiap sumber daya menyebutkan provider, alamat `service.resource` yang digunakan untuk membuatnya, field respons yang menyimpan identitasnya, dan parameter permintaan yang merujuknya berdasarkan identitas tersebut, beserta properti yang diinginkan dan dependensinya pada sumber daya lain.  Spesifikasi berikut, dari [contoh omnisdk](https://github.com/stackql-labs/omnisdk/tree/main/cicd/examples/aws-vpc-subnet), mendeklarasikan VPC AWS dan subnet yang bergantung padanya:

```json
{
  "resources": [
    {
      "key": "aws/ec2/vpc",
      "provider": "aws",
      "address": "ec2.vpcs",
      "identity": "line_items.VpcId",
      "addressed_by": "VpcId",
      "write_once": {
        "TagSpecification.1.ResourceType": "vpc",
        "TagSpecification.1.Tag.1.Key": "resource-key"
      },
      "desired": {
        "CidrBlock": "10.42.0.0/16",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      }
    },
    {
      "key": "aws/ec2/subnet",
      "provider": "aws",
      "address": "ec2.subnets",
      "identity": "line_items.SubnetId",
      "addressed_by": "SubnetId",
      "write_once": {
        "TagSpecification.1.ResourceType": "subnet",
        "TagSpecification.1.Tag.1.Key": "resource-key",
        "TagSpecification.1.Tag.1.Value": {"from": "self", "attribute": "key"}
      },
      "desired": {"CidrBlock": "10.42.1.0/24"},
      "inbound": [{"from": "aws/ec2/vpc", "as": "VpcId"}]
    }
  ]
}
```

| Field | Arti |
|--|--|
| `key` | Kunci sumber daya yang unik dalam koleksi. |
| `provider`, `address` | Provider dan `service.resource` yang digunakan untuk membuat sumber daya. |
| `identity` | Field respons yang menyimpan ID sumber daya. |
| `addressed_by` | Parameter permintaan yang menerima ID tersebut untuk operasi baca, pembaruan, dan penghapusan. |
| `write_once` | Input permintaan yang hanya dikirim saat sumber daya dibuat. |
| `desired` | Properti yang dipertahankan pada setiap penyelarasan.  Nilainya dapat berupa pengikatan bertipe seperti `{"from": "self", "attribute": "key"}`, input, nilai lingkungan, atau atribut sumber daya lain. |
| `inbound` | Dependensi: `[{"from": "<key>", "as": "<parameter>"}]` meneruskan identitas sumber daya `<key>` sebagai `<parameter>`, dan mengurutkan sumber daya untuk pembuatan dan pembongkaran. |

<br/>

Field `params` dan `correlationParam` yang sudah dihentikan ditolak.  Format lengkapnya didefinisikan oleh [omnisdk](https://github.com/stackql-labs/omnisdk).

## Penyelarasan {#converge}

`INSERT` ke `stackql_preview.iac.run` dengan file spesifikasi, nama koleksi, dan cakupan eksekusi akan menyelaraskan koleksi:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region)
VALUES ('/path/to/resources.json', 'my-collection', 'demo', 'ap-southeast-2')
RETURNING *;
```

Baris hasil berisi `key` (`<collection>/<resource_key>`), `status`, dan `identity`.  Menjalankan pernyataan yang sama sekali lagi memeriksa idempotensi: identitas tidak boleh berubah dan tidak ada yang terduplikasi.  `status = 'applied'` juga dilaporkan untuk sumber daya yang tidak memerlukan perubahan.  Selalu selaraskan dengan versi terbaru dokumen status yang diinginkan: menerapkan ulang dokumen yang lebih lama merupakan perubahan, dan dapat meminta penghapusan field yang tidak dideklarasikan oleh dokumen yang lebih lama.

### Blueprint {#blueprints}

Blueprint merender spesifikasi dari beberapa input.  `aws_vpc_subnet` adalah VPC dan subnet di dalamnya; `region`, `vpc_cidr`, dan `subnet_cidr` wajib diisi, dan `vpc_tags` serta `subnet_tags` adalah objek JSON.  Blok CIDR blueprint ini tidak dapat diubah, sehingga perubahan pada blok tersebut ditolak alih-alih mengganti sumber daya, dan tag diterapkan saat pembuatan dan tidak diselaraskan:

```sql
INSERT INTO stackql_preview.iac.run (blueprint, collection, region, vpc_cidr, subnet_cidr)
VALUES ('aws_vpc_subnet', 'my-vpc', 'ap-southeast-2', '10.42.0.0/16', '10.42.1.0/24')
RETURNING *;
```

Jika ada input yang tidak diberikan, pernyataan gagal sebelum apa pun dikirim, misalnya `omnisdk: vpc_cidr is required`.

## Pratinjau dan penerapan {#preview-and-apply}

`SELECT` pada `stackql_preview.iac.plan` dengan spesifikasi inline mempratinjau penyelarasan tanpa mengubah apa pun:

```sql
SELECT resource_key, action, reason, depends_on, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>';
```

`action` bernilai `create`, `update`, `replace`, `no-op`, atau `unknown` (dilaporkan, misalnya, untuk sumber daya yang bergantung pada sumber daya yang belum dibuat).  `depends_on` adalah array JSON.  Setiap baris membawa `change_set` yang sama, yang diterapkan oleh `INSERT` ke relasi yang sama:

```sql
INSERT INTO stackql_preview.iac.plan (collection, change_set)
VALUES ('my-collection', '<change_set>')
RETURNING status;
```

- Gunakan `collection`, `state`, kolom cakupan, dan input yang sama seperti pada pratinjau.
- Penerapan memeriksa ulang rencana di bawah sewa koleksi dan ditolak sebagai usang jika status berubah sejak pratinjau; jalankan pratinjau lagi.
- Set perubahan adalah JSON di dalam literal string SQL, sehingga setiap `'` dan setiap `\` di dalamnya harus ditulis ganda.

## Pembongkaran {#destroy}

`DELETE` dari `stackql_preview.iac.run` dengan koleksi, status, dan cakupan yang sama seperti pada penyelarasan akan membongkar koleksi, dimulai dari sumber daya dependen:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
RETURNING *;
```

Baris hasil berisi `key`, `status`, dan, jika sumber daya tidak dibongkar, `reason`.  Baris dengan `status = 'outstanding'` berarti sumber daya masih ada, dan pernyataan gagal dengan `IaC operation did not complete successfully for key <key> (status outstanding); inspect the journal`.

Menambahkan `keys` hanya membongkar sumber daya yang disebutkan.  Pilihan yang kosong adalah error, dan sumber daya yang masih menjadi dependensi bagi sumber daya yang dipertahankan tidak dihapus:

```sql
DELETE FROM stackql_preview.iac.run
WHERE collection = 'my-collection' AND state = 'demo' AND region = 'ap-southeast-2'
  AND keys = '["aws/ec2/subnet"]'
RETURNING *;
```

Setelah pembongkaran parsial, hapus deklarasi sumber daya yang sudah dibongkar dari spesifikasi sebelum menyelaraskan lagi: tanpa [pemangkasan](#pruning-omitted-resources), menghilangkan sumber daya dari spesifikasi tidak menghapusnya, dan menerapkan ulang deklarasinya akan membuatnya kembali.

## Memangkas sumber daya yang dihilangkan {#pruning-omitted-resources}

Mulai `v1.2.1025`, penyelarasan juga dapat menghapus apa yang tidak lagi dideklarasikan oleh spesifikasi.  Berikan status yang diinginkan secara lengkap dengan `prune = 1`.  Buku besar menyediakan identitas setiap sumber daya yang dihilangkan; StackQL menyelaraskan sumber daya yang dipertahankan terlebih dahulu, lalu menghapus sumber daya yang dihilangkan, dimulai dari sumber daya dependen:

```sql
INSERT INTO stackql_preview.iac.run (resources_file, collection, state, region, prune)
VALUES ('/path/to/smaller-collection.json', 'my-collection', 'demo', 'ap-southeast-2', 1)
RETURNING *;
```

Untuk meninjau penghapusan terlebih dahulu, tambahkan `prune = 1` ke pratinjau.  Setiap sumber daya yang dihilangkan dikembalikan dengan `action = 'delete'` dan `reason = 'Omitted from desired state'`, dan set perubahan yang dikembalikan membawa pemangkasan tersebut, sehingga menerapkannya dengan `INSERT INTO stackql_preview.iac.plan` menghapus persis apa yang telah dipratinjau:

```sql
SELECT resource_key, action, reason, change_set
FROM stackql_preview.iac.plan
WHERE collection = 'my-collection' AND resources = '<inline JSON specification>' AND prune = 1;
```

Pemangkasan ditolak, sebelum apa pun diubah, dalam kasus berikut:

- Spesifikasi kosong: `omnisdk: pruning requires a nonempty desired state; use Destroy to remove the whole collection`.  Gunakan [`DELETE FROM stackql_preview.iac.run`](#destroy) untuk menghapus seluruh koleksi.
- Sumber daya yang dihilangkan tidak memiliki identitas yang terkonfirmasi di buku besar, misalnya setelah eksekusi yang terputus: `omnisdk: cannot prune <key> without a confirmed identity`.  Selesaikan terlebih dahulu dengan [pemulihan](#recovery).
- Sumber daya yang dipertahankan bergantung pada sumber daya yang dihilangkan: `omnisdk: cannot prune <key>: retained resource <key> depends on it`.

`prune` hanya menerima `0` atau `1`; nilai lain gagal dengan `IaC prune must be 0 or 1`.  Jangan sertakan `prune` untuk mempertahankan sumber daya yang tidak ada dalam spesifikasi.

## Buku besar dan lokasi status {#ledger-and-state-location}

Root status adalah `<approot>/iac`, dengan root aplikasi secara default berupa `.stackql` di bawah direktori kerja proses StackQL (atau nilai [`--approot`](/command-line-usage/global-flags)); `iacStateRoot` di `--preview` menggantinya.  Buku besar disimpan di `<root>/ledger/<collection>/` dan jurnal eksekusi di `<root>/journal/`; dengan `state = 'demo'`, keduanya pindah ke `<root>/demo/ledger/<collection>/` dan `<root>/demo/journal/`.  Nilai `state` harus berupa nama relatif di dalam root.  Dengan [manajemen akses](/command-line-usage/access-management) yang diaktifkan, root dipartisi lebih lanjut berdasarkan atribut `tenant` atau ID prinsipal pemanggil.  Jalur file (`resources_file`, `inputs_file`, overlay `@file`) merujuk ke sistem file proses StackQL, yang untuk server MCP atau server protokol komunikasi PostgreSQL adalah host server.

Kueri berikut membaca identitas dan fase setiap sumber daya dalam koleksi:

```sql
SELECT resource_key, identity, phase, version
FROM stackql_preview.iac.ledger
WHERE collection = 'my-collection' AND state = 'demo';
```

Kolom buku besar adalah `address`, `addressed_by`, `collection`, `depends_on`, `identity`, `key`, `phase` (`live` atau `pending`), `provider`, `resource_key`, dan `version`.  `identity` pada baris `pending` adalah identitas sebelumnya yang telah di-commit, bukan bukti bahwa operasi yang tertunda telah terjadi.

Gunakan `collection`, `state`, kolom cakupan, root status, dan [overlay dokumen](#provider-overlays) yang sama untuk setiap eksekusi suatu deployment: lokasi buku besar yang berbeda dapat membuat sumber daya duplikat.  Jangan pernah menghapus, memindahkan, atau mengedit buku besar atau jurnal untuk melewati error, dan jangan pernah beralih ke nama koleksi baru untuk menghindarinya; periksa terlebih dahulu baris yang dikembalikan dan jurnalnya.

## Pemulihan {#recovery}

Operasi yang terputus atau gagal dapat meninggalkan entri buku besar dalam keadaan `pending`, misalnya pembuatan yang hasilnya tidak diketahui atau penghapusan yang tidak diselesaikan oleh provider.  Selama entri tertunda, pembongkaran gagal dengan `<key> has unresolved intent; recover its outcome before destroying this collection`, dan pratinjau yang menyertakan kunci tersebut gagal dengan `<key> has unresolved intent; recover it before planning`.  Tidak ada yang dijalankan ulang secara otomatis.

1. Baca entri tersebut dan catat nilai `version`:

   ```sql
   SELECT resource_key, identity, phase, version
   FROM stackql_preview.iac.ledger
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet';
   ```

2. Pastikan hasil sebenarnya di provider dan konfirmasikan bahwa operasi tidak lagi berlangsung.  Verifikasi penyelesaian dan kesiapan, bukan hanya keberadaan; tag bukan bukti.

3. Catat hasilnya dengan versi dari langkah 1 (dan `state` jika deployment menggunakannya).  `absent` membersihkan pembuatan pertama yang belum terselesaikan:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'absent'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '1'
   RETURNING *;
   ```

   `applied` mencatat operasi yang telah selesai beserta identitasnya yang telah diverifikasi:

   ```sql
   UPDATE stackql_preview.iac.recover SET outcome = 'applied', identity = 'subnet-0123456789abcdef0'
   WHERE collection = 'my-collection' AND resource_key = 'aws/ec2/subnet' AND version = '3'
   RETURNING *;
   ```

4. Jalankan lagi penyelarasan awal dengan koleksi, status, input, dan spesifikasi yang sama.

`absent` ditolak kecuali entri tersebut adalah pembuatan pertama tanpa identitas sebelumnya dan tanpa sumber daya dependen.  `applied` memerlukan `identity` dan tidak dapat menggantikan identitas sebelumnya.  Baris hasil berisi `key`, `identity`, dan `status` (`recovered_absent` atau `recovered_applied`).  Versi yang usang ditolak (`ledger: version conflict: recovery observed 2, current 1`), begitu pula entri yang tidak tertunda (`<collection>/<key> is not pending`).  Setiap pemulihan menulis asersi persisten ke jurnal.

## Overlay provider {#provider-overlays}

Deployment yang memerlukan perubahan dokumen provider, seperti rute pembaruan yang tidak dimiliki provider yang dipublikasikan, dapat menerapkan overlay pada dokumen provider sebagaimana dilihat oleh sesi dengan [`SET "$.document_merge"`](/getting-started/provider-sessions#document-merge) sebelum menyelaraskan:

```sql
SET "$.document_merge" = '@/absolute/path/merge.json';

INSERT INTO stackql_preview.iac.run (collection, region, resources_file, inputs_file)
VALUES ('my-collection', 'ap-southeast-2', '/path/to/resources.json', '/path/to/inputs.json')
RETURNING *;

UNSET "$.document_merge";
```

Overlay berlaku dalam cakupan sesi, sehingga shell yang dibuka ulang memerlukan `SET` lagi sebelum melanjutkan deployment.

## Melalui server MCP {#through-the-mcp-server}

Mulai [server MCP](/command-line-usage/mcp) dengan aktivasi eksplisit fitur pratinjau, misalnya `stackql mcp --mcp.server.type=stdio --preview '{"unstable":true}'`.  [`run_select_query`](/mcp/run_select_query) menjalankan `SELECT` pada `plan` dan `ledger`, `SHOW`, dan `DESCRIBE`; [`run_mutation_query`](/mcp/run_mutation_query) menjalankan pernyataan `INSERT`, `DELETE`, dan `UPDATE`.  Setiap panggilan alat adalah sesi baru, jadi letakkan `SET "$.document_merge" = ...;` dan pernyataan yang memerlukannya dalam batch `sql` yang sama.  Mode server menentukan setiap panggilan:

| Pernyataan | Kelas | `read_only` | `safe` (default) | `delete_safe` | `full_access` |
|--|--|--|--|--|--|
| `SELECT` pada `plan` atau `ledger`, `SHOW`, `DESCRIBE` | `select` | izinkan | izinkan | izinkan | izinkan |
| `INSERT INTO` `run` atau `plan`, `UPDATE` `recover` | `mutation_create` | tolak | perlu persetujuan | izinkan | izinkan |
| `DELETE FROM` `run`; `INSERT INTO` `run` dengan kolom `prune` (mulai `v1.2.1025`) | `mutation_delete` | tolak | perlu persetujuan | perlu persetujuan | izinkan |
| Batch yang berisi `SET` atau `UNSET` | `unknown` | tolak | perlu persetujuan | perlu persetujuan | izinkan |

<br/>

Penyelarasan dan pembongkaran dapat berlangsung lebih lama daripada `request_timeout` server.  Dengan [ekstensi tugas](/command-line-usage/mcp#tasks) yang diaktifkan di server dan dinyatakan oleh klien, satu `INSERT` atau `DELETE` pada `stackql_preview.iac.run` atau `INSERT` pada `stackql_preview.iac.plan` berjalan sebagai tugas dengan batas waktunya sendiri (default 30 menit); batch yang juga membawa `SET` berjalan secara sinkron.  Penyelarasan atau pembongkaran yang melewati batas waktu mungkin sudah mengubah sumber daya, jadi baca buku besar sebelum mencoba lagi.  Dengan [ekstensi skill](/command-line-usage/mcp#skills) yang diaktifkan, server juga menyajikan skill `stackql-iac` yang menjelaskan pernyataan ini kepada agen.

## Izin {#permissions}

Dengan [manajemen akses](/command-line-usage/access-management) yang diaktifkan, penyelarasan memerlukan `execute` pada `host/sql/insert` dan `host/iac/run`, pembongkaran memerlukan `host/sql/delete` dan `host/iac/destroy`, dan pemulihan memerlukan `host/sql/update` dan `host/iac/recover`, selain izin operasi provider dan izin kredensial yang diperlukan oleh sumber daya.  Penyelarasan dengan `prune = 1`, dan `INSERT` ke `plan` yang menerapkan set perubahan pemangkasan, juga memerlukan `execute` pada `host/iac/destroy`.

## Pemecahan masalah {#troubleshooting}

- `'state' must name a directory inside the iac state root`: gunakan nama relatif tanpa `..`.
- `ledger accepts collection, state and optional resource_key predicates`: hapus `region` dan kolom cakupan lainnya dari pembacaan buku besar.
- Error kredensial saat pembongkaran: konfigurasi `--auth` hanya diteruskan untuk provider dari sumber daya pertama dalam penyelarasan atau pratinjau.  Pembongkaran, dan provider setelah yang pertama, me-resolve kredensial dari pengaturan dokumen provider itu sendiri dan dari variabel lingkungan.
- Eksekusi gagal yang melaporkan sumber dayanya telah dikompensasi dan tidak ada yang belum tuntas meninggalkan tombstone untuk kunci tersebut di buku besar.  Verifikasi bahwa sumber daya lama sudah tidak ada di provider sebelum menyelaraskan lagi.
