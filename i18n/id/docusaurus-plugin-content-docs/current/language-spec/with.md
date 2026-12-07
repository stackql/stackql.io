---
title: WITH (CTE)
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaris cloud
description: "WITH di StackQL: mendefinisikan ekspresi tabel umum (CTE), kumpulan hasil sementara bernama yang cakupannya terbatas pada pernyataan SELECT yang mengikutinya."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Mendefinisikan ekspresi tabel umum (CTE) untuk digunakan dalam pernyataan `SELECT` yang mengikutinya. CTE berfungsi sebagai kumpulan hasil sementara bernama yang hanya ada selama kueri berlangsung.

Lihat juga:
[[` SELECT `]](/language-spec/select)

* * *

## Sintaksis {#syntax}

*withClause::=*

<RailroadDiagram
type="withClause"
/>

*cteDefinition::=*

<RailroadDiagram
type="cteDefinition"
/>

&nbsp;
&nbsp;

```sql
WITH [RECURSIVE] cte_name [(column_name, ...)] AS (
    select_statement
)
[, cte_name [(column_name, ...)] AS (
    select_statement
)]
SELECT ... FROM cte_name ...;
```

## Argumen {#arguments}

__*RECURSIVE*__  
Kata kunci opsional yang memungkinkan CTE mereferensikan dirinya sendiri, untuk kueri yang menelusuri data hierarkis seperti pohon folder atau unit organisasi.  Tersedia mulai StackQL `v1.2.1028`; lihat [CTE rekursif](#recursive-ctes).

__*cte_name*__  
Nama yang diberikan untuk CTE. Nama ini dapat direferensikan dalam kueri utama seolah-olah merupakan tabel.

__*column_name*__  
Opsional. Nama kolom untuk kumpulan hasil CTE. Jika tidak ditentukan, nama kolom diturunkan dari pernyataan SELECT.

__*select_statement*__  
Kueri yang mendefinisikan kumpulan hasil CTE.

## Nilai yang dikembalikan {#return-values}

CTE tidak mengembalikan nilai secara langsung. CTE mendefinisikan kumpulan hasil sementara yang dapat direferensikan dalam kueri utama.

* * *

## Contoh {#examples}

### CTE dasar untuk mengorganisasi kueri yang kompleks {#basic-cte-for-organizing-complex-queries}

CTE dapat menyederhanakan kueri yang kompleks dengan memecahnya menjadi komponen logis yang bernama.

```sql
-- Calculate moving average of commit activity
WITH weekly_totals AS (
    SELECT
        week,
        SUM(json_each.value) as commits_this_week
    FROM github.repos.stats_commit_activity, JSON_EACH(days)
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    GROUP BY week
)
SELECT
    week,
    commits_this_week,
    ROUND(AVG(commits_this_week) OVER (ORDER BY week ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 1) as four_week_moving_avg,
    SUM(commits_this_week) OVER (ORDER BY week) as cumulative_commits
FROM weekly_totals
ORDER BY week;
```

### Menggabungkan data dari beberapa sumber dengan `UNION ALL` {#combining-data-from-multiple-sources-with-union-all}

CTE berguna untuk menggabungkan data dari beberapa sumber sebelum melakukan analisis.

```sql
-- Rank total contributions across multiple repos
WITH all_contributors AS (
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-deploy'
    UNION ALL
    SELECT login, contributions, html_url
    FROM github.repos.contributors
    WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
)
SELECT
    DENSE_RANK() OVER (ORDER BY SUM(contributions) DESC) as rank,
    login,
    SUM(contributions) as total_contributions,
    MAX(html_url) as html_url
FROM all_contributors
GROUP BY login
ORDER BY total_contributions DESC;
```

### Menggunakan CTE dengan fungsi jendela untuk pemeringkatan {#using-ctes-with-window-functions-for-ranking}

```sql
-- Rank contributors within each repo using CTE and window functions
WITH repo_contributors AS (
    SELECT
        repo,
        login,
        contributions,
        RANK() OVER (PARTITION BY repo ORDER BY contributions DESC) as rank_in_repo,
        SUM(contributions) OVER (PARTITION BY repo) as repo_total_contributions
    FROM (
        SELECT 'stackql' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql'
        UNION ALL
        SELECT 'stackql-provider-registry' as repo, login, contributions
        FROM github.repos.contributors
        WHERE owner = 'stackql' AND repo = 'stackql-provider-registry'
    ) t
)
SELECT
    repo,
    login,
    contributions,
    rank_in_repo
FROM repo_contributors
ORDER BY repo, rank_in_repo;
```

### Beberapa CTE dalam satu kueri {#multiple-ctes-in-a-single-query}

Anda dapat mendefinisikan beberapa CTE yang dipisahkan dengan koma.

```sql
-- Analyze issues and releases together
WITH open_issues AS (
    SELECT number, title, created_at
    FROM github.issues.issues
    WHERE owner = 'stackql'
      AND repo = 'stackql'
      AND state = 'open'
),
recent_releases AS (
    SELECT tag_name, published_at
    FROM github.repos.releases
    WHERE owner = 'stackql'
      AND repo = 'stackql'
    ORDER BY published_at DESC
    LIMIT 5
)
SELECT
    'Open Issues' as category,
    COUNT(*) as count
FROM open_issues
UNION ALL
SELECT
    'Recent Releases' as category,
    COUNT(*) as count
FROM recent_releases;
```

## CTE rekursif {#recursive-ctes}

CTE rekursif mereferensikan dirinya sendiri, sehingga satu pernyataan dapat menelusuri hierarki yang kedalamannya tidak diketahui sebelumnya.  Bagian rekursif dapat melakukan join dengan sumber daya provider pada kolom dari baris yang ditemukan sejauh ini: setiap iterasi mengirim permintaan untuk baris yang dihasilkan iterasi sebelumnya, hingga suatu iterasi tidak menghasilkan baris baru.  CTE rekursif tersedia mulai StackQL `v1.2.1028`; rilis sebelumnya menolak `WITH RECURSIVE`.

```sql
WITH RECURSIVE cte_name (columns) AS (
    -- anchor: the starting rows, must not reference cte_name
    SELECT ...
    UNION [ALL]
    -- recursive term: references cte_name exactly once
    SELECT ... FROM cte_name JOIN ... WHERE ...
)
SELECT ... FROM cte_name;
```

### Aturan {#recursive-cte-rules}

- CTE rekursif terdiri dari satu `SELECT` jangkar, lalu `UNION` atau `UNION ALL`, lalu satu `SELECT` rekursif.  `ORDER BY` dan `LIMIT` ditempatkan di kueri utama, bukan di definisi CTE.
- Bagian jangkar tidak dapat mereferensikan CTE, dan bagian rekursif harus mereferensikannya tepat satu kali.
- `UNION` menghapus baris duplikat di seluruh iterasi, sehingga penelusuran atas data yang mengandung siklus berhenti setelah tidak ada lagi baris baru yang muncul.  `UNION ALL` mempertahankan setiap baris, termasuk duplikat.
- Daftar kolom setelah nama CTE bersifat opsional.  Jika ada, jumlah kolomnya harus sama dengan jumlah kolom bagian jangkar.
- `RECURSIVE` berlaku untuk seluruh daftar `WITH`.  Beberapa CTE rekursif dan CTE biasa dapat didefinisikan bersama, dan suatu definisi dapat membaca CTE yang didefinisikan sebelumnya.  Dua CTE yang saling mereferensikan (rekursi timbal balik) tidak didukung, dan bagian rekursif tidak dapat memiliki `WITH` sendiri.

### Menghasilkan deret {#generating-a-series}

Bagian jangkar menghasilkan `1`, dan bagian rekursif menambahkan satu ke baris sebelumnya hingga kondisi `WHERE` menghentikannya.  Kueri ini tidak memerlukan provider dan merupakan cara cepat untuk memeriksa sintaksis:

```sql
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;
```

Hasilnya adalah empat baris `1`, `2`, `3`, dan `4`.

### Menelusuri hierarki sumber daya Google Cloud {#walking-a-google-cloud-resource-hierarchy}

Folder Google Cloud dapat bersarang hingga sepuluh tingkat di bawah organisasi.  Bagian jangkar mengawali penelusuran dengan organisasi, dan bagian rekursif mencantumkan folder dengan nilai `parent` berupa container yang ditemukan pada iterasi sebelumnya.  `depth` menghitung jumlah tingkat:

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name, depth) AS (
  SELECT 'organizations/' || $org_id AS parent_name, 0 AS depth
  UNION ALL
  SELECT f.name, c.depth + 1
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
)
SELECT parent_name, depth FROM containers;
```

Setiap baris adalah container yang dapat menampung proyek:

```
|----------------------------|-------|
|        parent_name         | depth |
|----------------------------|-------|
| organizations/123456789012 |     0 |
|----------------------------|-------|
| folders/111111111111       |     1 |
|----------------------------|-------|
| folders/222222222222       |     1 |
|----------------------------|-------|
| folders/333333333333       |     2 |
|----------------------------|-------|
```

CTE berikutnya dan kueri utama dapat melakukan join sumber daya lain dengan container tersebut.  Kueri ini mencantumkan setiap bucket Cloud Storage di setiap proyek di bawah organisasi, pada kedalaman folder berapa pun.  Permintaan bucket untuk suatu proyek dimulai segera setelah proyek tersebut ditemukan, sementara penelusuran folder terus berlanjut (lihat [Streaming dan perwujudan](#streaming-and-materialization)):

```sql
SET org_id = '123456789012';

WITH RECURSIVE containers(parent_name) AS (
  SELECT 'organizations/' || $org_id AS parent_name
  UNION
  SELECT f.name
  FROM containers AS c
  JOIN google.cloudresourcemanager.folders AS f ON f.parent = c.parent_name
), project_inventory AS (
  SELECT c.parent_name, p.projectId
  FROM containers AS c
  JOIN google.cloudresourcemanager.projects AS p ON p.parent = c.parent_name
)
SELECT p.parent_name, p.projectId, b.name AS bucket_name, b.location AS bucket_location
FROM project_inventory AS p
JOIN google.storage.buckets AS b ON b.project = p.projectId;
```

Ganti ID organisasi dengan ID Anda sendiri, atau isi bagian jangkar dengan `'folders/<folder id>'` untuk menginventarisasi satu subpohon folder.  Kredensial memerlukan izin untuk mencantumkan folder, proyek, dan bucket dalam cakupan tersebut.

Untuk container tanpa subfolder, atau proyek tanpa bucket, API mengembalikan respons tanpa daftar yang diharapkan, dan StackQL menulis pesan seperti `error processing response: unknown key folders` ke aliran diagnostik.  Barisnya tetap lengkap dan status keluarnya `0`.  Agar pesan ini tidak masuk ke pipeline, kirim diagnostik ke tempat lain dengan [`--errfile`](/command-line-usage/global-flags), misalnya:

```bash
stackql exec --output jsonl --errfile=/dev/null -i bucket-inventory.iql | jq .
```

### Menelusuri AWS Organizations {#walking-aws-organizations}

API AWS Organizations mencantumkan unit organisasi (OU) dan akun yang berada langsung di bawah satu induk dalam setiap panggilan.  Di sini bagian jangkar membaca root organisasi, sehingga tidak ada ID yang ditulis secara tetap, dan bagian rekursif mencantumkan OU di bawah setiap OU yang ditemukan sejauh ini.  Kueri utama kemudian mencantumkan akun di root dan di setiap OU:

```sql
WITH RECURSIVE org_units(ou_id, ou_name, depth) AS (
  SELECT id AS ou_id, name AS ou_name, 0 AS depth
  FROM aws.organizations.roots
  WHERE region = 'us-east-1'
  UNION ALL
  SELECT u.id, u.name, o.depth + 1
  FROM org_units AS o
  JOIN aws.organizations.organizational_units_for_parents AS u
    ON u.parent_id = o.ou_id
  WHERE u.region = 'us-east-1'
)
SELECT o.depth, o.ou_name, a.id AS account_id, a.name AS account_name, a.state
FROM org_units AS o
JOIN aws.organizations.accounts_for_parents AS a ON a.parent_id = o.ou_id
WHERE a.region = 'us-east-1'
ORDER BY o.depth, o.ou_name, a.name;
```

Jalankan dengan kredensial untuk akun manajemen organisasi atau administrator yang didelegasikan.  Kredensial dipilih berdasarkan nama provider relasi, bukan berdasarkan baris: ID akun yang ditemukan selama penelusuran tidak mengganti kredensial.  Untuk menelusuri dua organisasi dalam satu pernyataan, ikat masing-masing ke [alias provider](/getting-started/provider-sessions#provider-aliases) dengan kredensialnya sendiri dan berikan setiap alias CTE rekursifnya sendiri dalam daftar `WITH` yang sama.

### Batas {#recursive-cte-limits}

CTE rekursif dapat menjalankan bagian rekursifnya paling banyak 1.024 kali dan dapat menghasilkan paling banyak 100.000 baris, termasuk duplikat yang kemudian dihapus oleh `UNION`.  Kueri yang memerlukan lebih dari itu gagal dengan `omnisdk: recursive iteration limit 1024 exceeded` atau `omnisdk: recursive row limit 100000 exceeded`.

`LIMIT` di kueri utama tidak menghentikan rekursi.  Tanpa kondisi yang mengakhiri bagian rekursif, kueri yang dijadikan komentar di bawah ini mengembalikan lima barisnya lalu gagal saat rekursi mencapai batas iterasi:

```sql
/*
WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums
)
SELECT n FROM nums LIMIT 5;
-- FAILS with omnisdk: recursive iteration limit 1024 exceeded
*/
```

Berikan setiap bagian rekursif kondisi yang mengakhirinya: `WHERE` pada penghitung, atau join yang tidak lagi menemukan turunan, seperti pada penelusuran hierarki di atas.

### Streaming dan perwujudan {#streaming-and-materialization}

Secara default, kueri utama membaca baris CTE rekursif saat rekursi masih berjalan, dengan pembacaan di muka sebanyak satu baris di setiap tahap.  Permintaan yang bergantung pada baris tersebut, seperti daftar bucket di atas, dimulai sebelum penelusuran selesai, dan `--output jsonl` menulis baris hasil pertama lebih awal.  Kunci `recursiveRowsAhead` dari [`--preview`](/command-line-usage/global-flags) mengubah jumlah pembacaan di muka, misalnya `--preview '{"recursiveRowsAhead": 4}'`.

CTE rekursif yang dibaca lebih dari sekali, misalnya di-join dengan dirinya sendiri di kueri utama atau dibaca oleh dua CTE berikutnya, diwujudkan secara otomatis: rekursi selesai sebelum pembacaan tersebut dimulai.

[Variabel sesi](/getting-started/session-variables) `recursive_materialize` membuat setiap kueri rekursif menunggu rekursinya selesai dengan sukses sebelum kueri utama dimulai.  Dengan streaming, rekursi yang gagal di tengah jalan sudah meneruskan baris ke output; jika `recursive_materialize` ditetapkan, rekursi yang gagal tidak mengembalikan baris, hanya error:

```sql
SET recursive_materialize = true;

WITH RECURSIVE nums(n) AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 AS n FROM nums WHERE n < 4
)
SELECT n FROM nums;

SELECT $recursive_materialize AS enabled;
UNSET recursive_materialize;
```

Variabel ini hanya menerima `true` atau `false`, bernilai `false` jika belum ditetapkan, dan kembali ke `false` dengan `UNSET`.

### Melalui server MCP {#recursive-ctes-through-the-mcp-server}

[Server MCP](/command-line-usage/mcp) mengklasifikasikan pernyataan `WITH RECURSIVE` sebagai `unknown`, karena efek setiap iterasi tidak dapat dipastikan sebelum iterasi tersebut berjalan.  `read_only` menolaknya, `safe` dan `delete_safe` meminta persetujuan, dan `full_access` menjalankannya.

## Praktik terbaik {#best-practices}

1. **Gunakan CTE untuk keterbacaan**: pecah kueri yang kompleks menjadi komponen logis yang bernama.
2. **Gabungkan dengan fungsi jendela**: CTE bekerja dengan baik bersama fungsi jendela untuk analitik tingkat lanjut.
3. **Rangkaikan beberapa CTE**: referensikan CTE sebelumnya di CTE berikutnya untuk membangun logika yang kompleks langkah demi langkah.
4. **Pertimbangkan performa**: meskipun CTE meningkatkan keterbacaan, CTE yang sangat besar dapat memengaruhi performa. Uji dengan volume data Anda yang sebenarnya.
5. **Akhiri setiap rekursi**: berikan setiap bagian rekursif kondisi atau join yang pada akhirnya tidak mengembalikan baris, dan utamakan `UNION` jika data dapat mengandung siklus.

Untuk informasi selengkapnya tentang CTE nonrekursif, lihat [https://sqlite.org/lang_with.html](https://sqlite.org/lang_with.html).
