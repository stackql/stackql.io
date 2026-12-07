---
title: Login dan federasi
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - autentikasi
  - oauth
  - aws iam identity center
  - sso
  - federasi identitas beban kerja
  - github actions oidc
description: "Login ke provider StackQL secara interaktif dengan AUTH LOGIN (kode otorisasi OAuth, AWS IAM Identity Center), atau tukar token identitas beban kerja CI dan Kubernetes dengan kredensial cloud melalui federasi beban kerja."
image: "/img/stackql-featured-image.png"
---

Lihat juga:  
[[` AUTH `]](/language-spec/auth) [[ Menggunakan provider ]](/getting-started/using-a-provider) [[ Sesi provider ]](/getting-started/provider-sessions)

Sebagian besar provider melakukan autentikasi dari variabel lingkungan atau file kunci, seperti yang dijelaskan di [Menggunakan provider](/getting-started/using-a-provider).  Mulai `v1.2.1028`, StackQL juga mendukung dua cara autentikasi yang tidak memerlukan rahasia berumur panjang di mesin yang menjalankannya:

- **Login interaktif**, untuk pengguna di terminal: [`AUTH LOGIN`](/language-spec/auth) menjalankan alur kode otorisasi OAuth 2.0 untuk API yang memberikan akses kepada pengguna yang sudah login, atau login perangkat AWS IAM Identity Center (SSO) tanpa AWS CLI.
- **Federasi beban kerja**, untuk job CI dan pod Kubernetes: token identitas yang diterbitkan platform untuk beban kerja ditukar dengan kredensial cloud berumur pendek saat permintaan memerlukannya.

Keduanya dikonfigurasi dalam entri provider pada objek JSON [`--auth`](/command-line-usage/global-flags).

## Login OAuth {#oauth-sign-in}

Gunakan alur ini jika API memberikan akses kepada pengguna yang sudah login.  Daftarkan klien OAuth publik di server otorisasi API, aktifkan pemberian kode otorisasi dengan PKCE S256, dan daftarkan alamat callback yang persis `http://127.0.0.1:8765/callback`.  Minta cakupan yang diperlukan API, termasuk cakupan apa pun yang diwajibkan server otorisasi sebelum menerbitkan token refresh.

1. Tetapkan endpoint dan ID klien di lingkungan:

   ```bash
   export STACKQL_OAUTH_AUTHORIZE_URL='https://issuer.example/authorize'
   export STACKQL_OAUTH_TOKEN_URL='https://issuer.example/token'
   export STACKQL_OAUTH_CLIENT_ID='your-client-id'
   ```

2. Mulai StackQL di terminal tempat Anda akan login, dengan mengganti `myprovider` dengan provider yang terinstal dan `read` dengan cakupan yang diperlukan API:

   ```bash
   stackql shell --auth='{
     "myprovider": {
       "type": "interactive",
       "authorization_url_env_var": "STACKQL_OAUTH_AUTHORIZE_URL",
       "token_url_env_var": "STACKQL_OAUTH_TOKEN_URL",
       "client_id_env_var": "STACKQL_OAUTH_CLIENT_ID",
       "redirect_uri": "http://127.0.0.1:8765/callback",
       "scopes": ["read"]
     }
   }'
   ```

3. Jalankan `AUTH LOGIN`.  StackQL mencetak alamat yang harus dibuka dan menunggu callback hingga tiga menit:

   ```sql
   AUTH LOGIN myprovider INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://issuer.example/authorize?client_id=your-client-id&code_challenge=...&code_challenge_method=S256&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcallback&response_type=code&scope=read&state=...
   ```

   Buka alamat tersebut di browser pada mesin yang sama, lalu login.  Browser menampilkan `Callback received. Return to StackQL for the sign-in result.` saat StackQL telah menerima kode otorisasi.

4. Jalankan kueri terhadap provider dalam sesi yang sama.  StackQL menyegarkan token akses sebelum kueri jika diperlukan.

Satu kueri menggunakan satu token akses dari awal hingga akhir.  Jika token kedaluwarsa selama kueri berjalan dan tidak dapat disegarkan, login lagi dan jalankan ulang kueri tersebut.  Tidak ada perintah untuk memaksa penyegaran selama token masih valid; untuk login lagi, jalankan `AUTH REVOKE myprovider;` lalu `AUTH LOGIN myprovider INTERACTIVE;` (server otorisasi dapat menggunakan kembali sesi browser).

| Field | Deskripsi |
|--|--|
| `type` | `interactive`. |
| `authorization_url`, `authorization_url_env_var` | Endpoint otorisasi, atau nama variabel lingkungan yang menyimpannya.  Salah satu dari keduanya wajib untuk alur ini. |
| `token_url`, `token_url_env_var` | Endpoint token, atau nama variabel lingkungan yang menyimpannya. |
| `client_id`, `client_id_env_var` | ID klien, atau nama variabel lingkungan yang menyimpannya. |
| `client_secret_env_var` | Untuk klien rahasia, nama variabel lingkungan yang menyimpan rahasia klien tersebut. |
| `redirect_uri`, `redirect_uri_env_var` | Alamat callback, default `http://127.0.0.1:8765/callback`.  Alamat ini harus menggunakan `http`, alamat IP loopback (`127.0.0.1` atau `::1`, bukan nama `localhost`), port eksplisit, dan jalur, serta harus sama dengan alamat yang didaftarkan di server otorisasi.  Alamat lain gagal dengan `OAuth redirect URI must be an HTTP loopback address with an explicit port and callback path`. |
| `scopes`, `scopes_env_var` | Cakupan yang diminta, atau nama variabel lingkungan yang menyimpannya. |

<br/>

Login disimpan di memori oleh sesi dan berakhir bersama proses.

## AWS IAM Identity Center {#aws-iam-identity-center}

StackQL menjalankan sendiri login perangkat IAM Identity Center dan menandatangani permintaan AWS dengan kredensial sementara dari peran set izin yang ditetapkan untuk pengguna yang login.  AWS CLI tidak diperlukan.  Anda memerlukan set izin yang mengizinkan kueri yang ingin Anda jalankan di akun target, misalnya `ec2:DescribeVpcs` untuk kueri di bawah ini.

1. Konfigurasikan profil bernama di `~/.aws/config`, atau di file yang disebutkan oleh `AWS_CONFIG_FILE`, dengan akun, peran set izin, URL portal, dan region Identity Center dari administrator AWS Anda:

   ```ini
   [profile engineering]
   sso_session = company
   sso_account_id = 123456789012
   sso_role_name = ReadOnlyAccess
   [sso-session company]
   sso_start_url = https://example.awsapps.com/start
   sso_region = us-east-1
   sso_registration_scopes = sso:account:access
   ```

   Profil harus merujuk ke bagian `[sso-session ...]`.  Profil yang memiliki `sso_start_url` di dalam profil itu sendiri (bentuk lama) gagal dengan `auth: AWS profile "engineering" uses legacy inline SSO; configure sso_session and a matching [sso-session ...] section`.

2. Mulai StackQL dengan profil yang disebutkan di `aws_profile` (tanpa field tersebut, `AWS_PROFILE` yang memilih profil).  Mengosongkan variabel kunci AWS untuk perintah ini memungkinkan profil menyediakan kredensial; gunakan profil tanpa kunci statis di file kredensial bersama dan tanpa `credential_process`:

   ```bash
   env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN \
     stackql shell --auth='{"aws":{"type":"aws_identity_center","aws_profile":"engineering"}}'
   ```

3. Login dari shell yang sama:

   ```sql
   AUTH LOGIN aws INTERACTIVE;
   ```

   ```
   Open this URL to sign in: https://device.sso.us-east-1.amazonaws.com/
   Enter code: ABCD-EFGH
   ```

   Buka alamat tersebut, masukkan kode, dan setujui permintaan.  Tambahkan `"open_browser": true` ke entri `aws` agar StackQL juga membuka browser default; StackQL tetap mencetak alamat dan kode, dan jika browser tidak dapat dijalankan, StackQL memberitahukannya dan membiarkan alamat tersebut untuk dibuka secara manual.

4. Jalankan kueri dengan kredensial peran tersebut.  Region kueri tidak bergantung pada `sso_region`:

   ```sql
   SELECT vpc_id, cidr_block
   FROM aws.ec2.vpcs
   WHERE region = 'ap-southeast-2';
   ```

Kueri sebelum login gagal dengan `AWS IAM Identity Center sign-in required; run AUTH LOGIN aws INTERACTIVE with the selected SSO profile`, tanpa memulai login.

StackQL menyimpan login di direktori `aws-sso` di bawah root aplikasi ([`--approot`](/command-line-usage/global-flags), default `.stackql` di direktori kerja).  Proses StackQL berikutnya dengan root aplikasi dan konfigurasi AWS yang sama menggunakan kembali login tersebut, dengan memperbarui kredensial peran dan menyegarkan token Identity Center sesuai kebutuhan, hingga token tidak dapat disegarkan lagi.  Simpan root aplikasi di sistem file lokal yang privat.

Profil lain yang merujuk ke `sso_session` yang sama dapat dipilih dalam sesi yang sama tanpa login lagi:

```sql
SET "$.auth.aws.aws_profile" = 'another-profile';
```

Profil yang merujuk ke `sso_session` yang berbeda memerlukan `AUTH LOGIN` tersendiri.  `AUTH REVOKE aws;` menghapus login yang tersimpan; kueri berikutnya kemudian mengembalikan error yang menyatakan bahwa login diperlukan, dan login berikutnya dapat menggunakan kembali sesi AWS di browser.

## Federasi beban kerja {#workload-federation}

Sistem CI atau kluster Kubernetes menerbitkan token identitas OpenID Connect untuk beban kerja.  Dengan objek `federation` di entri `--auth` provider, StackQL memperoleh token tersebut dan menukarnya dengan kredensial berumur pendek dari cloud target: peran AWS yang diambil, token akses Google Cloud, atau token akses Microsoft Entra.  Entri tidak memerlukan `type`.  Konfigurasikan cloud agar memercayai penerbit token, dengan pembatasan pada subjek dan audiens beban kerja.

| Field | Digunakan dengan | Deskripsi |
|--|--|--|
| `source` | setiap entri | Asal token identitas: `github`, `gitlab`, `bitbucket`, `kubernetes`, atau `keycloak`. |
| `target` | setiap entri | `aws`, `gcp`, atau `entra`.  `aws` hanya berfungsi untuk provider yang menandatangani permintaan dengan AWS SigV4, dan provider tersebut hanya menerima `aws`. |
| `audience` | `github` | Wajib.  Audiens yang diminta dari GitHub, misalnya `sts.amazonaws.com`. |
| `token_env_var` | `gitlab`, `bitbucket` | Variabel lingkungan yang menyimpan token.  Wajib untuk `gitlab`; untuk `bitbucket`, nilai default adalah `BITBUCKET_STEP_OIDC_TOKEN`. |
| `token_file`, `token_file_env_var` | `kubernetes` | File token terproyeksi, atau nama variabel lingkungan yang menyimpan jalurnya.  File dibaca setiap kali pertukaran baru diperlukan. |
| `issuer_token_url`, `issuer_client_id_env_var`, `issuer_client_secret_env_var`, `issuer_scope` | `keycloak` | Endpoint token dan kredensial klien (berdasarkan nama variabel lingkungan) untuk pemberian kredensial klien di penerbit. |
| `role_arn`, `role_arn_env_var`, `region`, `session_name` | `target` `aws` | Peran yang akan diambil (atau variabel yang menyimpan ARN peran tersebut), region AWS STS, dan nama sesi peran (default `omnisdk`). |
| `google_audience`, `google_service_account` | `target` `gcp` | Nama sumber daya lengkap dari penyedia workload identity pool (wajib), dan secara opsional akun layanan yang identitasnya akan ditiru. |
| `exchange_url` | `target` apa pun | Menggantikan endpoint pertukaran token default. |

<br/>

Untuk `target` `entra`, entri provider juga memerlukan `client_id` atau `client_id_env_var` dari pendaftaran aplikasi, serta `tenant` atau `tenant_env_var` kecuali `exchange_url` ditetapkan.  Cakupan yang diminta secara default adalah `https://www.googleapis.com/auth/cloud-platform` untuk `gcp` dan `https://management.azure.com/.default` untuk `entra`; `scopes` di entri provider menggantikannya.

### GitHub Actions {#github-actions}

Berikan `id-token: write` kepada job, dan konfigurasikan cloud agar memercayai `https://token.actions.githubusercontent.com` dengan subjek yang dibatasi pada repositori dan branch atau lingkungan deployment Anda.  StackQL meminta token dari runner.  Job ini mencantumkan bucket S3 dengan peran AWS yang diambil:

```yaml
jobs:
  inventory:
    runs-on: ubuntu-latest
    permissions:
      id-token: write
      contents: read
    env:
      STACKQL_AWS_ROLE_ARN: arn:aws:iam::123456789012:role/stackql-read-only
    steps:
      - uses: stackql/setup-stackql@v2
      - run: |
          stackql exec --output csv --auth='{"aws":{"federation":{
            "source": "github",
            "audience": "sts.amazonaws.com",
            "target": "aws",
            "role_arn_env_var": "STACKQL_AWS_ROLE_ARN",
            "region": "us-east-1"
          }}}' "SELECT name FROM aws.s3.buckets WHERE region = 'us-east-1'"
```

Di luar runner, atau tanpa `id-token: write`, kueri gagal sebelum permintaan apa pun dikirim ke cloud.

### GitLab CI {#gitlab-ci}

GitLab menulis token ke variabel yang disebutkan di bawah `id_tokens`, dengan audiens yang diharapkan cloud.  Untuk Microsoft Entra, audiens tersebut adalah `api://AzureADTokenExchange`, dan pendaftaran aplikasi memerlukan kredensial federasi untuk proyek tersebut:

```yaml
inventory:
  id_tokens:
    AZURE_FEDERATION_TOKEN:
      aud: api://AzureADTokenExchange
  script:
    - >
      stackql exec --output csv --auth='{"azure":{
        "client_id_env_var": "AZURE_CLIENT_ID",
        "tenant_env_var": "AZURE_TENANT_ID",
        "federation": {"source": "gitlab", "target": "entra", "token_env_var": "AZURE_FEDERATION_TOKEN"}
      }}' "SELECT name, location FROM azure.resource.resource_groups WHERE subscription_id = '00000000-0000-0000-0000-000000000000'"
```

### Bitbucket Pipelines {#bitbucket-pipelines}

Tetapkan `oidc: true` pada step, daftarkan penerbit dan audiens ruang kerja di AWS IAM, dan izinkan subjek step tersebut mengambil peran.  Bitbucket menyimpan token di `BITBUCKET_STEP_OIDC_TOKEN`, yang merupakan nilai default untuk sumber ini:

```json
{"aws": {"federation": {"source": "bitbucket", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Kubernetes {#kubernetes}

Jalankan StackQL di pod dengan akun layanan khusus, dan pasang token akun layanan terproyeksi.  Kebijakan kepercayaan peran AWS harus menerima penerbit kluster, audiens `sts.amazonaws.com`, dan subjek `system:serviceaccount:<namespace>:<service-account>`.  Token diproyeksikan dengan audiens tersebut:

```yaml
volumes:
  - name: federation
    projected:
      sources:
        - serviceAccountToken:
            audience: sts.amazonaws.com
            expirationSeconds: 3600
            path: token
```

Pasang volume di `/var/run/federation` dalam container StackQL dan arahkan sumber ke file tersebut:

```json
{"aws": {"federation": {"source": "kubernetes", "token_file": "/var/run/federation/token", "target": "aws", "role_arn_env_var": "STACKQL_AWS_ROLE_ARN", "region": "us-east-1"}}}
```

### Keycloak {#keycloak}

Penerbit seperti Keycloak dapat menyediakan token melalui pemberian kredensial klien.  Di realm, buat klien OpenID Connect dengan autentikasi klien dan peran akun layanan yang diaktifkan, lalu tambahkan mapper audiens agar token akses klien tersebut membawa audiens yang dipercayai cloud.  Untuk Google Cloud, buat penyedia workload identity pool OIDC untuk realm tersebut dan berikan prinsipal yang dipetakan akses ke sumber daya yang dibacanya.  Dengan ID klien dan rahasia di `KEYCLOAK_CLIENT_ID` dan `KEYCLOAK_CLIENT_SECRET`:

```json
{
  "google": {
    "federation": {
      "source": "keycloak",
      "target": "gcp",
      "issuer_token_url": "https://keycloak.example/realms/demo/protocol/openid-connect/token",
      "issuer_client_id_env_var": "KEYCLOAK_CLIENT_ID",
      "issuer_client_secret_env_var": "KEYCLOAK_CLIENT_SECRET",
      "google_audience": "//iam.googleapis.com/projects/123456789/locations/global/workloadIdentityPools/demo/providers/keycloak"
    }
  }
}
```

Kueri seperti `SELECT name FROM google.storage.buckets WHERE project = 'my-project';` kemudian berjalan dengan token hasil pertukaran.  Tambahkan `google_service_account` untuk meniru identitas akun layanan alih-alih menggunakan prinsipal federasi secara langsung.
