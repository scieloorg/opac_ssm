# Triagem das ocorrências baixas e desconhecidas do opac_ssm

Em 27/12/2026 foram avaliados 36 identificadores distintos, correspondentes às mesmas 21 ocorrências baixas e 22 desconhecidas em cada arquitetura. A unidade de contagem é o par identificador/pacote. O Trivy 0.77.0 usou a base de 27/12/2026 às 13:24 UTC.

| Arquitetura | Relatório | Críticas | Altas | Médias | Baixas | Desconhecidas |
|---|---|---:|---:|---:|---:|---:|
| amd64 | [Bruto](low-amd64.json) | 0 | 20 | 59 | 21 | 22 |
| amd64 | [Com VEX](low-openvex-amd64.json) | 0 | 0 | 1 | 8 | 0 |
| arm64 | [Bruto](low-arm64.json) | 0 | 20 | 59 | 21 | 22 |
| arm64 | [Com VEX](low-openvex-arm64.json) | 0 | 0 | 1 | 8 | 0 |

## Correção e exposição residual

O pacote liblzma5 passou de 5.8.1-1+deb13u2+dhi0 para o pacote oficial Debian 5.8.5-2, com SHA-256 por arquitetura conferido no build. Foram validadas compressão e descompressão com LZMA2 e com o filtro x86 nas duas imagens. O scanner ainda associa os três identificadores temporários à série Debian 13 no relatório bruto. Os três apontam para correções presentes no pacote instalado.

Das 43 ocorrências, 3 foram corrigidas nesta revisão, 27 já estavam corrigidas, 5 correspondem a componentes ausentes ou versões fora da faixa afetada e 8 permanecem em investigação. A ocorrência média remanescente é a CVE-2025-66382 do Expat, registrada na [triagem anterior](triagem-medias.md).

A CVE-2026-121481 tem duas declarações no [OpenVEX v3](opac-ssm.openvex.json). As três ocorrências do scanner recaem sobre o OpenSSL 3.5 do sistema, série excluída pelo fornecedor. Uma verificação do backend de cryptography 51.0.1 identificou OpenSSL 4.1.1 nas duas imagens. Essa cópia está marcada como afetada no VEX e não entra nos totais do Trivy. Acompanhar a atualização do wheel e verificar que a biblioteca carregada contém a correção de 4.1.2. [Comunicado do OpenSSL](https://openssl-library.org/news/secadv/20261222.txt)

## Decisão por identificador

| Identificador | Severidade | Pacotes | Estado VEX | Evidência |
|---|---|---|---|---|
| CVE-2010-4756 | LOW | libc6 | under_investigation | glob() está na glibc. Falta estabelecer se a aplicação fornece padrões não confiáveis. [Fonte](https://security-tracker.debian.org/tracker/CVE-2010-4756) |
| CVE-2018-20796 | LOW | libc6 | under_investigation | O mecanismo de expressões regulares está presente. A exposição por entradas externas segue em análise. [Fonte](https://security-tracker.debian.org/tracker/CVE-2018-20796) |
| CVE-2019-1010022 | LOW | libc6 | under_investigation | O fornecedor contesta o impacto sobre a proteção da pilha. A glibc está presente e o Debian não registra correção. [Fonte](https://security-tracker.debian.org/tracker/CVE-2019-1010022) |
| CVE-2019-1010023 | LOW | libc6 | under_investigation | ldd está ausente, mas o carregador dinâmico citado está presente. A ausência do utilitário é evidência insuficiente para descartar o achado. [Fonte](https://security-tracker.debian.org/tracker/CVE-2019-1010023) |
| CVE-2019-1010024 | LOW | libc6 | under_investigation | O comportamento de reutilização de memória permanece em discussão. O Debian não registra correção. [Fonte](https://security-tracker.debian.org/tracker/CVE-2019-1010024) |
| CVE-2019-1010025 | LOW | libc6 | under_investigation | O comportamento de threads citado continua sem correção registrada no Debian. A exposição na aplicação está em análise. [Fonte](https://security-tracker.debian.org/tracker/CVE-2019-1010025) |
| CVE-2019-9192 | LOW | libc6 | under_investigation | O rastreador mantém aberta a ocorrência de recursão no mecanismo de expressões regulares. [Fonte](https://security-tracker.debian.org/tracker/CVE-2019-9192) |
| CVE-2021-45346 | LOW | libsqlite3-0 | under_investigation | O fornecedor contesta o impacto da leitura de banco corrompido. A biblioteca está presente e o Debian mantém o registro aberto. [Fonte](https://security-tracker.debian.org/tracker/CVE-2021-45346) |
| CVE-2022-0563 | LOW | libuuid1 | not_affected | O pacote instalado é libuuid1. Os programas chfn e chsh estão ausentes nas duas imagens. [Fonte](https://security-tracker.debian.org/tracker/CVE-2022-0563) |
| CVE-2025-6141 | LOW | libncursesw6, libtinfo6, ncurses-base, ncurses-bin | fixed | A revisão DHI de ncurses instalada aplica o backport do analisador termcap. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/ncurses/debian-13/6.yaml) |
| CVE-2025-70873 | LOW | libsqlite3-0 | not_affected | A biblioteca instalada não inclui o módulo zipfile. A CLI SQLite e a extensão carregável zipfile.so também estão ausentes. [Fonte](https://security-tracker.debian.org/tracker/CVE-2025-70873) |
| CVE-2026-115456 | LOW | gcc-14-base, libgcc-s1, libstdc++6 | fixed | A receita DHI de GCC 14 instalada aplica o backport de std::from_chars. [Fonte](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/gcc-14/debian-13/14.yaml) |
| CVE-2026-119377 | LOW | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-119377) |
| CVE-2026-121481 | LOW | libssl3t64, openssl, openssl-provider-legacy | not_affected | O comunicado do OpenSSL exclui expressamente a série 3.5. Os três pacotes Debian usam OpenSSL 3.5.10. [Fonte](https://openssl-library.org/news/secadv/20261222.txt) |
| CVE-2026-159445 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159445) |
| CVE-2026-159446 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159446) |
| CVE-2026-159447 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159447) |
| CVE-2026-159448 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159448) |
| CVE-2026-159449 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159449) |
| CVE-2026-159450 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159450) |
| CVE-2026-159451 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159451) |
| CVE-2026-159452 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159452) |
| CVE-2026-159453 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159453) |
| CVE-2026-159454 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159454) |
| CVE-2026-159455 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159455) |
| CVE-2026-159456 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159456) |
| CVE-2026-159457 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159457) |
| CVE-2026-159458 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159458) |
| CVE-2026-159459 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159459) |
| CVE-2026-159460 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159460) |
| CVE-2026-159502 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159502) |
| CVE-2026-159503 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159503) |
| CVE-2026-159504 | UNKNOWN | libsqlite3-0 | fixed | A imagem usa a fonte Debian 3.55.0-1, registrada como corrigida, com os backports locais de +ssm2. [Fonte](https://security-tracker.debian.org/tracker/CVE-2026-159504) |
| TEMP-0000000-071C74 (GHSA-vhhh-g38j-pr8q) | UNKNOWN | liblzma5 | fixed | Atualizado de 5.8.1 para o pacote Debian 5.8.5-2. O Debian registra correção a partir de 5.8.5-1. [Fonte](https://security-tracker.debian.org/tracker/TEMP-0000000-071C74) |
| TEMP-0000000-6EAC3E (GHSA-6237-3fq8-r2hg) | UNKNOWN | liblzma5 | fixed | Atualizado de 5.8.1 para o pacote Debian 5.8.5-2. O Debian registra correção a partir de 5.8.5-1. [Fonte](https://security-tracker.debian.org/tracker/TEMP-0000000-6EAC3E) |
| TEMP-0000000-BA0480 (GHSA-jvh7-x64f-69mg) | UNKNOWN | liblzma5 | fixed | Atualizado de 5.8.1 para o pacote Debian 5.8.5-2. O Debian registra correção a partir de 5.8.5-1. [Fonte](https://security-tracker.debian.org/tracker/TEMP-0000000-BA0480) |

## Imagens verificadas

- `opac_ssm:low-amd64` — `sha256:412413d44a19f4fbd80cb86f6fbbbee27aba66f4f7fd8db3b084b7456e7732a8`
- `opac_ssm:low-arm64` — `sha256:efb94884255fdf629d5baccf60b8a7b7f1fbc8678abb788488534324604796fc`

Os relatórios com VEX incluem os achados classificados em `ExperimentalModifiedFindings`. A soma desses registros com os achados visíveis foi comparada ao relatório bruto pelo identificador e pelo PURL do pacote.

```sh
for arch in amd64 arm64; do
  trivy image --image-src docker --platform "linux/$arch" --scanners vuln \
    --vex reports/trivy/opac-ssm.openvex.json --show-suppressed \
    --format json --output "low-openvex-$arch.json" "opac_ssm:low-$arch"
done
```
