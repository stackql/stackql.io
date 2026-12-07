---
title: AUTH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - auth login
  - auth revoke
  - oauth
  - aws iam identity center
  - sso
description: "AUTH di StackQL: melakukan login ke provider untuk sesi saat ini dengan AUTH LOGIN ... INTERACTIVE, dan mengakhiri login dengan AUTH REVOKE."
image: "/img/stackql-featured-image.png"
---
import RailroadDiagram from '/js/RailroadDiagram/RailroadDiagram.js';

Melakukan login ke provider untuk sesi saat ini, atau mengakhiri login.  Login interaktif tersedia mulai StackQL `v1.2.1025`.

Lihat juga:  
[[ Login dan federasi ]](/getting-started/sign-in-and-federation) [[ Menggunakan provider ]](/getting-started/using-a-provider) [[` SET `]](/language-spec/set)

* * *

## Sintaksis {#syntax}

*authStatement::=*

<RailroadDiagram
type="auth"
/>

&nbsp;  
&nbsp;  

```sql
AUTH LOGIN <provider> [ INTERACTIVE ];
AUTH REVOKE <provider>;
```

__*provider*__  
Nama provider seperti yang digunakan dalam kueri, misalnya `aws`.  Wajib.

__*INTERACTIVE*__  
Memulai alur login yang dikonfigurasi oleh entri [`--auth`](/command-line-usage/global-flags) provider, mencetak alamat yang harus dibuka (dan, untuk alur perangkat, kode yang harus dimasukkan) ke aliran diagnostik, lalu menunggu login selesai:

| Entri `--auth` untuk provider | Alur |
|--|--|
| `"type": "interactive"` dengan URL otorisasi | Kode otorisasi OAuth 2.0 dengan PKCE, yang diselesaikan melalui callback ke alamat loopback di mesin lokal.  Lihat [Login OAuth](/getting-started/sign-in-and-federation#oauth-sign-in). |
| `"type": "aws_identity_center"` | Otorisasi perangkat AWS IAM Identity Center, yang diselesaikan di browser mana pun.  Lihat [AWS IAM Identity Center](/getting-started/sign-in-and-federation#aws-iam-identity-center). |

<br/>

`AUTH LOGIN <provider> INTERACTIVE` untuk provider tanpa entri seperti itu gagal dengan `auth: unknown type "interactive"`.  Tanpa `INTERACTIVE`, `AUTH LOGIN <provider>` tetap memulai login perangkat untuk entri `aws_identity_center`; untuk entri OAuth atau kredensial berbasis kunci, pernyataan ini tidak memulai login dan hanya memeriksa bahwa kredensial yang dikonfigurasi untuk provider dapat dimuat.

`AUTH REVOKE <provider>` mengakhiri login OAuth yang disimpan oleh sesi, dan untuk AWS IAM Identity Center menghapus login yang tersimpan, sehingga kueri berikutnya memerlukan `AUTH LOGIN` baru.  Kredensial dari variabel lingkungan atau file kunci tidak dicabut: untuk akun layanan, pernyataan ini gagal dengan `service account credentials cannot be revoked through AUTH REVOKE`.

Kedua pernyataan berjalan di shell interaktif dan di `stackql exec`.  Login dimiliki oleh sesi: login OAuth berlaku hingga proses berakhir, dan login AWS IAM Identity Center juga disimpan di bawah root aplikasi untuk proses berikutnya.  Dengan [manajemen akses](/command-line-usage/access-management) yang diaktifkan, `AUTH LOGIN` dan `AUTH REVOKE` ditolak; sediakan kredensial provider melalui konfigurasi host sebagai gantinya.

* * *

## Contoh {#examples}

### Melakukan login ke AWS IAM Identity Center {#sign-in-to-aws-iam-identity-center}

Shell dimulai dengan entri `aws_identity_center` yang menyebutkan profil AWS yang menggunakan `sso_session`.  `AUTH LOGIN` mencetak alamat dan kode verifikasi; setelah persetujuan di browser, kueri di shell yang sama ditandatangani dengan kredensial sementara dari peran tersebut:

```bash
env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
  stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
```

```sql
AUTH LOGIN aws INTERACTIVE;

SELECT vpc_id, cidr_block
FROM aws.ec2.vpcs
WHERE region = 'ap-southeast-2';
```

Kueri sebelum login gagal dengan `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`.

### Mengakhiri login {#end-a-sign-in}

Setelah `AUTH REVOKE`, login AWS yang tersimpan sudah tidak ada, sehingga kueri berikutnya gagal dengan error yang menyatakan bahwa login diperlukan hingga `AUTH LOGIN` dijalankan lagi:

```sql
AUTH REVOKE aws;
```
