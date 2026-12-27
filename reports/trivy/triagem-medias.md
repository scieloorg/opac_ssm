# Triagem das ocorrências médias do opac_ssm

Em 27/12/2026, o Trivy 0.77.0 registrou 59 ocorrências médias em cada arquitetura, correspondentes às mesmas 43 CVEs. Uma ocorrência é um par de CVE e pacote binário. A base de vulnerabilidades foi atualizada às 13:24 UTC.

Foram aplicados três backports, correspondentes a cinco ocorrências. Em outras 39 CVEs (53 ocorrências), a versão instalada ou o backport existente já continha a correção. Uma ocorrência segue aberta em cada imagem.

## Varreduras das imagens corrigidas

| Imagem | Relatório | Críticas | Altas | Médias | Baixas | Desconhecidas |
|---|---|---:|---:|---:|---:|---:|
| amd64 | [Bruto](medium-amd64.json) | 0 | 20 | 59 | 21 | 22 |
| amd64 | [Com VEX](medium-openvex-amd64.json) | 0 | 0 | 1 | 21 | 22 |
| arm64 | [Bruto](medium-arm64.json) | 0 | 20 | 59 | 21 | 22 |
| arm64 | [Com VEX](medium-openvex-arm64.json) | 0 | 0 | 1 | 21 | 22 |

Identificadores OCI usados pelo Trivy no [OpenVEX v2](opac-ssm.openvex.json).

- `opac_ssm:medium-amd64` — `sha256:ec08e7522b63c1bd0c86a59d15cb91426fb57a9dc487000447215fc2dc18e3e6`
- `opac_ssm:medium-arm64` — `sha256:622222825814f9bca044909bc4cfb4b74c35acf1eccf667ac63a519c56c7a7d3`

O relatório com VEX conserva os 78 achados classificados em `ExperimentalModifiedFindings` (20 altos e 58 médios). Os pares CVE/pacote desses achados mais os achados visíveis reproduzem integralmente o relatório bruto de cada arquitetura.

## Correções e pendência

O SQLite passou para `3.55.0-1+ssm2` com duas correções do FTS5. O OpenSSL do sistema recebeu a correção oficial em `libcrypto.so.3`, empacotada em `libssl3t64 3.5.10-1~deb13u1+dhi1+ssm1`. A CLI e o provedor do sistema usam essa biblioteca. A declaração cobre os pacotes Debian indicados pelo Trivy. As cópias privadas do OpenSSL nos wheels de `cryptography` e `psycopg2-binary` exigem avaliação própria.

A CVE-2025-66382 permanece como `affected`. O Python carrega a biblioteca compartilhada do Expat e o chamado continua aberto. A ação registrada no VEX é atualizar o pacote quando houver uma versão corrigida. [Debian](https://security-tracker.debian.org/tracker/CVE-2025-66382) · [Expat](https://github.com/libexpat/libexpat/issues/1076)

## Resultado por CVE

| CVE | Pacotes binários | Ocorrências por imagem | Decisão e evidência |
|---|---|---:|---|
| CVE-2026-42250 | `libbz2-1.0` | 1 | Backport DHI. A receita bzip2 da revisão instalada (1.0.8-6+deb13u0+dhi3) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/bzip2/debian-13/1.yaml) |
| CVE-2025-66382 | `libexpat1` | 1 | Aberta. O Debian ainda marca o Expat como vulnerável. O projeto mantém o chamado aberto. O módulo pyexpat carrega a biblioteca e não há evidência suficiente para dispensar o achado. [Fonte](https://github.com/libexpat/libexpat/issues/1076) |
| CVE-2026-124317 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-128241 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-134703 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-137951 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-139881 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-141595 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-141596 | `libexpat1` | 1 | Backport DHI. A receita expat da revisão instalada (2.9.0-1~deb13u1+dhi6) aplica um patch identificado por esta CVE. O módulo pyexpat usa a libexpat compartilhada da imagem. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) |
| CVE-2026-102010 | `gcc-14-base`, `libgcc-s1`, `libstdc++6` | 3 | Backport DHI. A receita gcc-14 da revisão instalada (14.2.0-19+deb13u0+dhi9) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-114690 | `gcc-14-base`, `libgcc-s1`, `libstdc++6` | 3 | Backport DHI. A receita gcc-14 da revisão instalada (14.2.0-19+deb13u0+dhi9) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-114691 | `gcc-14-base`, `libgcc-s1`, `libstdc++6` | 3 | Backport DHI. A receita gcc-14 da revisão instalada (14.2.0-19+deb13u0+dhi9) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-115455 | `gcc-14-base`, `libgcc-s1`, `libstdc++6` | 3 | Backport DHI. A receita gcc-14 da revisão instalada (14.2.0-19+deb13u0+dhi9) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-125709 | `gcc-14-base`, `libgcc-s1`, `libstdc++6` | 3 | Backport DHI. A receita gcc-14 da revisão instalada (14.2.0-19+deb13u0+dhi9) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-95619 | `gcc-14-base`, `libgcc-s1`, `libstdc++6` | 3 | Backport DHI. A receita gcc-14 da revisão instalada (14.2.0-19+deb13u0+dhi9) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-145112 | `libc6` | 1 | Backport DHI. A receita glibc da revisão instalada (2.41-12+deb13u6+dhi3) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/glibc/debian-13/2.yaml) |
| CVE-2026-146837 | `libc6` | 1 | Backport DHI. A receita glibc da revisão instalada (2.41-12+deb13u6+dhi3) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/glibc/debian-13/2.yaml) |
| CVE-2026-148716 | `libc6` | 1 | Backport DHI. A receita glibc da revisão instalada (2.41-12+deb13u6+dhi3) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/glibc/debian-13/2.yaml) |
| CVE-2026-120664 | `libssl3t64`, `openssl`, `openssl-provider-legacy` | 3 | Backport novo. O pacote libssl3t64 3.5.10-1~deb13u1+dhi1+ssm1 incorpora a correção oficial da série 3.5 em libcrypto.so.3, usada pela CLI e pelo provedor do sistema. [Fonte](https://github.com/openssl/openssl/commit/7b8b76968ed09e0d9b9e4a920f269c4b639953f9) |
| CVE-2026-95690 | `libssl3t64`, `openssl`, `openssl-provider-legacy` | 3 | Backport DHI. A receita openssl da revisão instalada (3.5.10-1~deb13u1+dhi1) aplica um patch identificado por esta CVE. A biblioteca libssl.so.3 com esse backport foi preservada na revisão local. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/openssl/debian-13/3.yaml) |
| CVE-2026-119371 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119371) |
| CVE-2026-119372 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119372) |
| CVE-2026-119375 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119375) |
| CVE-2026-119376 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119376) |
| CVE-2026-119378 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119378) |
| CVE-2026-119591 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119591) |
| CVE-2026-145576 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.53.2-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-145576) |
| CVE-2026-145577 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.54.1-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-145577) |
| CVE-2026-152923 | `libsqlite3-0` | 1 | Backport novo. A revisão +ssm2 corrige o estado de cursores FTS5 esgotados. [Fonte](https://github.com/sqlite/sqlite/commit/3504ed01978e059f6cdc1610d91e6ce77b59cd2b) |
| CVE-2026-154741 | `libsqlite3-0` | 1 | Backport novo. A revisão +ssm2 corrige a identificação do cursor nas funções auxiliares FTS5. [Fonte](https://github.com/sqlite/sqlite/commit/028c36f0c9d947aae67fe00aa37b7464c6596d7a) |
| CVE-2026-154742 | `libsqlite3-0` | 1 | Backport anterior. O backport anterior de CVE-2026-154740 também corrige a flag de exclusão da CVE-2026-154742. Foi mantido em +ssm2. [Fonte](https://github.com/sqlite/sqlite/commit/2e21a28e8d6f579abceae3e995797a866e83356e) |
| CVE-2026-156327 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156327) |
| CVE-2026-156328 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156328) |
| CVE-2026-156329 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156329) |
| CVE-2026-156330 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156330) |
| CVE-2026-156331 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156331) |
| CVE-2026-156332 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156332) |
| CVE-2026-156333 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156333) |
| CVE-2026-156334 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156334) |
| CVE-2026-156335 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.55.0-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-156335) |
| CVE-2026-50812 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.53.2-1 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-50812) |
| CVE-2026-50813 | `libsqlite3-0` | 1 | Versão já corrigida. O Debian registra a correção em 3.53.4-2 e classifica a fonte 3.55.0-1, utilizada pelo SSM, como corrigida. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-50813) |
| CVE-2026-3184 | `libuuid1` | 1 | Backport DHI. A receita util-linux da revisão instalada (2.41.5-0+deb13u1+dhi5) aplica um patch identificado por esta CVE. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/util-linux/debian-13/2.yaml) |

## Verificação funcional

Em amd64 e arm64 foram verificados consulta FTS5 com destaque e ordenação, leitura XML pelo Expat compartilhado, validação de certificado e carregamento dos provedores OpenSSL default e legacy. Os 17 testes Django passaram em arm64. Na pilha amd64, o cliente do opac_proc enviou um arquivo via gRPC, a tarefa Celery chegou a SUCCESS e a consulta retornou o caminho do arquivo.

Para repetir a varredura com o VEX e conservar as ocorrências classificadas no JSON:

```sh
for arch in amd64 arm64; do
  trivy image --image-src docker --platform "linux/$arch" --scanners vuln \
    --vex reports/trivy/opac-ssm.openvex.json --show-suppressed \
    --format json --output "medium-openvex-$arch.json" "opac_ssm:medium-$arch"
done
```
