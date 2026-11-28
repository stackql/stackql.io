---
title: Transaksi
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - transaksi
  - begin
  - commit
  - rollback
  - kompensasi
description: "BEGIN, COMMIT, dan ROLLBACK di StackQL: mengelompokkan INSERT provider sehingga rollback membuang atau menghapus sumber daya yang akan dibuat, dengan jurnal persisten, pemulihan, dan konfigurasi per sesi."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Mengelompokkan pernyataan provider sehingga commit dilakukan untuk semuanya sekaligus, atau rollback dilakukan dengan menghapus sumber daya yang dibuatnya.  Tersedia mulai StackQL `v1.1.959`.

Lihat juga:  
[[` INSERT `]](/language-spec/insert) [[` SET `]](/language-spec/set) [[ IaC native (pratinjau) ]](/getting-started/native-iac) [[ Flag global ]](/command-line-usage/global-flags)

* * *

## Sintaksis {#syntax}

*beginStatement::=*

<RailroadDiagram
type="begin"
/>

*commitStatement::=*

<RailroadDiagram
type="commit"
/>

*rollbackStatement::=*

<RailroadDiagram
type="rollback"
/>

&nbsp;  
&nbsp;  

```sql
{ BEGIN | START TRANSACTION };
COMMIT;
ROLLBACK;
```

API cloud tidak memiliki transaksi sendiri, sehingga StackQL mengimplementasikan transaksi sebagai kompensasi: setiap mutasi provider dalam transaksi dicatat dalam jurnal persisten, dan `ROLLBACK` membatalkan mutasi yang sudah dijalankan dengan memanggil operasi invers yang dideklarasikan provider (untuk pembuatan, operasi penghapusan).  Ini bukan isolasi database: klien lain melihat setiap perubahan segera setelah provider menerapkannya, dan tidak ada isolasi yang diemulasikan untuk backend SQL.

Mulai `v1.1.959`, setiap transaksi dijalankan oleh dukungan transaksi `omnisdk` di mesin tanpa memerlukan konfigurasi.  Koordinator transaksi sebelumnya dan flag `--acid` dihapus dalam rilis tersebut.

## Perilaku {#behaviour}

Dalam mode tunda default (`lazy`), mutasi di dalam transaksi diantrekan alih-alih dikirim, dan `ROLLBACK` membuang antrean, sehingga pernyataan berikut tidak mengirim apa pun ke provider:

```sql
BEGIN;
INSERT INTO google.compute.networks (project, data__name, data__autoCreateSubnetworks)
SELECT 'my-project', 'txn-network-01', false;
ROLLBACK;
```

```
transaction begun: Y2JI4I55B3LQLDIFFS2VUCYNT5
mutating statement queued
Rollback OK
```

- `BEGIN` mencetak `transaction begun: <id>`, mutasi yang diantrekan mencetak `mutating statement queued`, `COMMIT` mencetak `transaction committed`, dan `ROLLBACK` mencetak `Rollback OK`.
- Commit hanya dapat dilakukan untuk pembuatan: `INSERT` melalui metode provider dengan deklarasi `inverse` yang menyebutkan metode penghapusan dan field respons yang mengidentifikasi sumber daya yang dibuat.  `UPDATE`, `DELETE`, `REPLACE`, dan mutasi lainnya, serta `INSERT` melalui metode tanpa operasi invers yang dideklarasikan, gagal sebelum apa pun dikirim ke provider, yaitu saat `COMMIT` dalam mode `lazy` atau saat dijalankan dalam mode `eager`.  Deklarasi invers adalah hal baru, dan sebagian besar metode provider yang dipublikasikan belum memilikinya, jadi periksa provider sebelum mengandalkan transaksi untuk provider tersebut.  Penulis provider mendeklarasikannya seperti yang dijelaskan di [Mengembangkan provider StackQL](/developers/developing-stackql-providers#transaction-inverses).
- Dalam mode `lazy`, mutasi yang diantrekan dikirim saat `COMMIT`.  Operasi baca, atau pernyataan dengan `RETURNING`, terlebih dahulu mengirim mutasi yang diantrekan agar dapat melihat efeknya.  Dalam mode langsung (`eager`), setiap mutasi dikirim saat dijalankan, dan `ROLLBACK` menghapus sumber daya yang sudah dibuat.  Mode ditetapkan oleh [`$.transaction`](#transaction-configuration), atau oleh `rollback_type` di flag [`--session`](/command-line-usage/global-flags) (`nop`, default, memilih `lazy`; `eager` memilih `eager`).
- Di dalam transaksi, pernyataan pertama yang gagal mengakhiri batch.  Error sintaksis atau pernyataan DDL lokal (`CREATE TABLE`, `CREATE VIEW`, `CREATE MATERIALIZED VIEW`) ditolak dan membatalkan transaksi; `COMMIT` kemudian ditolak hingga `ROLLBACK` dijalankan.  Di luar transaksi, DDL lokal berperilaku seperti sebelumnya.
- `SET`, `UNSET`, dan pernyataan lain yang bukan operasi baca atau pembuatan provider ditolak di dalam transaksi dengan `statement cannot execute inside a provider transaction`.  Konfigurasikan sesi sebelum `BEGIN`.
- Transaksi bersarang ditolak, dan `COMMIT` atau `ROLLBACK` tanpa transaksi yang terbuka gagal dengan `no active provider transaction`.
- `stackql exec` keluar dengan status `1` jika pernyataan dalam transaksi gagal.
- Kursor baca harus dikonsumsi sebelum `COMMIT` atau `ROLLBACK`.  Klien PostgreSQL yang membuka transaksi secara implisit (SQLAlchemy, psycopg) memerlukan koneksi `AUTOCOMMIT` untuk menjalankan DDL lokal.

Jurnal dan catatan transaksi disimpan bersama status [IaC native](/getting-started/native-iac#ledger-and-state-location) di bawah `<approot>/iac`: catatan transaksi di `ledger/<collection>/.transactions/` dan jurnal di `journal/txn-<id>.jsonl`.

## Status transaksi {#transaction-status}

`stackql_preview.txn.status` mengembalikan `id`, `status`, `version`, dan mutasi `pending` (array JSON) dari transaksi yang terbuka, dan tidak menerima predikat:

```sql
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

```
transaction begun: SHFQN2KCDNFPWNN6XXWPC22KX4
|----------------------------|--------|---------|---------|
|             id             | status | version | pending |
|----------------------------|--------|---------|---------|
| SHFQN2KCDNFPWNN6XXWPC22KX4 | active |       4 | null    |
|----------------------------|--------|---------|---------|
Rollback OK
```

## Konfigurasi transaksi {#transaction-configuration}

Secara default, transaksi menggunakan koleksi `sql` di root status IaC.  `SET "$.transaction"` menggantikan konfigurasi untuk transaksi berikutnya dalam sesi; nilainya harus berupa objek JSON lengkap, memerlukan `collection`, dan tidak dapat diubah selama transaksi terbuka:

```sql
SET "$.transaction" = '{"collection": "demo", "mode": "lazy"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
COMMIT;
```

| Kunci | Deskripsi |
|--|--|
| `collection` | Wajib.  Koleksi buku besar tempat transaksi mencatat sumber dayanya. |
| `state` | Direktori opsional di bawah root status IaC, seperti pada IaC native. |
| `mode` | `lazy` atau `eager`, mengganti `rollback_type`. |
| `keys`, `targets` | Pengalamatan sumber daya eksplisit.  `targets` memetakan relasi ke kunci sumber daya, field identitas, dan parameter pengalamatannya, misalnya `{"aws.ec2.vpcs": {"key": "vpc", "identity": "VpcId", "addressed_by": "VpcId"}}`.  Hanya diperlukan jika identitas suatu pembuatan tidak dapat diturunkan dari operasi invers yang dideklarasikan provider. |
| `lease_seconds` | Sewa yang dipegang atas koleksi.  Nilai default: `300`. |
| `timeout_seconds` | Masa eksekusi maksimum.  Nilai default: `900`. |
| `resume_id` | ID transaksi sebelumnya yang akan dilanjutkan; lihat [Pemulihan](#recovery). |

<br/>

`UNSET "$.transaction"` mengembalikan konfigurasi ke nilai default.  Alias provider (`$.providers`) tidak dapat digunakan di dalam transaksi.

## Pemulihan {#recovery}

Proses yang keluar dengan transaksi yang masih terbuka meninggalkan transaksi tersebut di jurnal, dan masa sewanya berakhir setelah `lease_seconds`.  Untuk menyelesaikannya, sambungkan kembali, tetapkan koleksi dan status yang sama dengan `resume_id`, lalu jalankan `BEGIN`; baca status transaksi sebelum melakukan hal lain, lalu jalankan `COMMIT` atau `ROLLBACK`:

```sql
SET "$.transaction" = '{"collection": "demo", "resume_id": "SHFQN2KCDNFPWNN6XXWPC22KX4"}';
BEGIN;
SELECT * FROM stackql_preview.txn.status;
ROLLBACK;
```

Hentikan atau isolasi proses sebelumnya terlebih dahulu: sewa tidak dapat menghalangi permintaan provider yang sudah berlangsung.  ID transaksi yang sudah ditutup tidak dapat dilanjutkan.

Jika hasil suatu mutasi tidak pasti, verifikasi status provider, lalu catat hasilnya dengan `stackql_preview.txn.recover`, dengan meneruskan `version` transaksi dari status, array JSON `resources` berisi `key`, `outcome` (`applied` atau `absent`), `version` sumber daya yang diamati, dan, untuk pembuatan yang diterapkan, `identity` yang telah diverifikasi, serta `continue`: `'true'` menegaskan bahwa pernyataan telah selesai, `'false'` membatalkannya untuk rollback berikutnya.  Pemulihan tidak mengirim permintaan ke provider:

```sql
SELECT * FROM stackql_preview.txn.recover
WHERE version = '7'
  AND resources = '[{"key": "item", "outcome": "applied", "version": "2", "identity": "id-0123"}]'
  AND continue = 'false';
ROLLBACK;
```

## Izin {#permissions}

Dengan [manajemen akses](/command-line-usage/access-management) yang diaktifkan, `BEGIN`, `COMMIT`, dan `ROLLBACK` memerlukan `execute` pada `host/sql/begin`, `host/sql/commit`, dan `host/sql/rollback`, dan pemeriksaan kepemilikan dan izin berlaku untuk setiap operasi dalam transaksi.  Tanpa manajemen akses, transaksi yang terbuka terikat pada sesinya, tetapi ID transaksi yang persisten tidak menetapkan kepemilikan oleh pengguna.
