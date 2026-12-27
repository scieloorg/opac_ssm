# Triagem das 17 CVEs altas do OPAC SSM

Imagens de produção Linux amd64 e arm64, examinadas em 27 de dezembro de 2026. A comparação parte dos relatórios hardened e termina nos relatórios triaged deste diretório. Cada relatório JSON identifica a imagem e a plataforma analisadas.

| CVE | Componente | Conclusão para a imagem | Evidência |
|---|---|---|---|
| [CVE-2026-146838](https://security-tracker.debian.org/tracker/CVE-2026-146838) | glibc | Backport já instalado | A receita 2.41-12+deb13u6+dhi3 aplica a correção de limites das tabelas CP1255/CP1258. |
| [CVE-2025-69720](https://security-tracker.debian.org/tracker/CVE-2025-69720) | ncurses | Backport já instalado | O infocmp está presente. A receita 6.5+20250216-2+deb13u0+dhi6 aplica a correção ao utilitário. O scanner atribui a mesma CVE a quatro pacotes binários. |
| [CVE-2026-113351](https://security-tracker.debian.org/tracker/CVE-2026-113351) | Expat | Parser do Python corrigido | Contabilidade de memória ao reinicializar o parser. |
| [CVE-2026-115506](https://security-tracker.debian.org/tracker/CVE-2026-115506) | Expat | Parser do Python corrigido | Contabilidade de amplificação de entidades. |
| [CVE-2026-117610](https://security-tracker.debian.org/tracker/CVE-2026-117610) | Expat | Parser do Python corrigido | Tratamento de subparser de entidade externa. |
| [CVE-2026-118370](https://security-tracker.debian.org/tracker/CVE-2026-118370) | Expat | Parser do Python corrigido | Aritmética de tamanho na tabela de atributos. |
| [CVE-2026-137992](https://security-tracker.debian.org/tracker/CVE-2026-137992) | Expat | Parser do Python corrigido | Tratamento de declarações de atributos duplicadas em DTD. |
| [CVE-2026-119373](https://security-tracker.debian.org/tracker/CVE-2026-119373) | SQLite | Correção já instalada | FTS5. O Debian registra a correção a partir de 3.54.1-1; a imagem já usava 3.55.0-1. |
| [CVE-2026-119374](https://security-tracker.debian.org/tracker/CVE-2026-119374) | SQLite | Correção já instalada | FTS5 com secure-delete. Correção incluída em 3.54.1-1 e presente na 3.55.0-1. |
| [CVE-2026-119379](https://security-tracker.debian.org/tracker/CVE-2026-119379) | SQLite | Correção já instalada | Extensão de sessões. Correção incluída em 3.54.1-1 e presente na 3.55.0-1. |
| [CVE-2026-119586](https://security-tracker.debian.org/tracker/CVE-2026-119586) | SQLite | Correção já instalada | O Debian marca 3.55.0-1 como corrigida. A operação .recover também depende da CLI sqlite3, ausente na imagem. |
| [CVE-2026-154739](https://security-tracker.debian.org/tracker/CVE-2026-154739) | SQLite | Backport aplicado | FTS5 habilitado na 3.55.0-1. A revisão +ssm1 incorpora a validação upstream de tamanho de página. |
| [CVE-2026-154740](https://security-tracker.debian.org/tracker/CVE-2026-154740) | SQLite | Backport aplicado | FTS5 habilitado na 3.55.0-1. A revisão +ssm1 incorpora as validações upstream para listas de posições e índices de prefixos. |
| [CVE-2026-76642](https://security-tracker.debian.org/tracker/CVE-2026-76642) | util-linux | Componente afetado ausente | O problema está nos hooks de montagem. A imagem contém libuuid1 e carece de mount e libmount. |
| [CVE-2026-78408](https://security-tracker.debian.org/tracker/CVE-2026-78408) | util-linux | Componente afetado ausente | O problema está no nsenter, ausente na imagem. |
| [CVE-2026-78409](https://security-tracker.debian.org/tracker/CVE-2026-78409) | util-linux | Componente afetado ausente | A resolução de subdiretórios afetada pertence ao código de montagem. A imagem contém somente libuuid1 desse pacote-fonte. |
| [CVE-2026-78410](https://security-tracker.debian.org/tracker/CVE-2026-78410) | util-linux | Componente afetado ausente | O problema está no tratamento de bind mounts. A imagem carece de mount e libmount. |

## Evidência do runtime

As receitas oficiais das revisões instaladas enumeram os backports de glibc, ncurses e Expat. Para util-linux, a classificação usa o conteúdo da imagem final. O pacote libuuid1 compartilha o pacote-fonte com os utilitários de montagem. A inspeção confirmou a ausência de mount, nsenter e libmount nas imagens. [glibc](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/glibc/debian-13/2.yaml) · [ncurses](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/ncurses/debian-13/6.yaml) · [Expat](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/expat/debian-13/2.yaml) · [util-linux](https://github.com/docker-hardened-images/catalog/blob/b713d50241b3c66cabe7d55e1d0abb1b6c061dff/package/deb/main/util-linux/debian-13/2.yaml).

O pacote libexpat1 2.9.0-1~deb13u1+dhi6 já incorporava os cinco backports. Na imagem anterior, importar pyexpat carregava o parser embutido 2.9.0 do CPython 3.11.18. O código xmlparse.c distribuído com essa versão do CPython difere do Expat 2.9.0 upstream apenas em condicionais de entropia para Windows. A correção recompila o módulo contra a biblioteca compartilhada. A leitura de um XML comum e o mapa de bibliotecas do processo confirmaram o uso de libexpat.so.1. O SSM armazena os arquivos enviados como bytes e configura a API Tastypie para JSON. A revisão do código não identificou uma rota que entregasse esses arquivos diretamente ao parser XML. [Código do CPython](https://github.com/python/cpython/blob/v3.11.18/Modules/expat/xmlparse.c) · [Código do Expat](https://github.com/libexpat/libexpat/blob/R_2_9_0/expat/lib/xmlparse.c).

A aplicação usa PostgreSQL em produção. A biblioteca SQLite também está disponível no interpretador, com FTS5 e sessões habilitados. O pacote local libsqlite3-0 3.55.0-1+ssm1 mantém a configuração de compilação do Debian e incorpora o código corretivo dos dois commits upstream. A verificação funcional usou um banco em memória com uma consulta FTS5 de proximidade e outra de prefixo. [Correção de tamanho de página](https://github.com/sqlite/sqlite/commit/2f98790dd224128726c92a5771334d50fbab5f3a) · [Correção das listas de posições](https://github.com/sqlite/sqlite/commit/2e21a28e8d6f579abceae3e995797a866e83356e).

## Nova varredura

Trivy 0.77.0, base de vulnerabilidades atualizada em 27/12/2026 às 13h24 UTC, scanner vuln, sem filtros de severidade, sem ignore-unfixed e sem VEX. A base DHI está fixada no índice multiarquitetura sha256:7bb7aa2fa2feca2a02608f2818ff69cb79cc0da33b717b91b49f047121fde380. O Trivy identificou Debian 13.8 e usou os avisos Debian para os pacotes do sistema. Os números abaixo são ocorrências por pacote. A Docker documenta que o Trivy não consome o feed de avisos específico da DHI. [Documentação Docker](https://docs.docker.com/dhi/how-to/scan/#trivy).

| Imagem | Críticas | Altas | CVEs altas distintas | Médias | Baixas | Desconhecidas |
|---|---:|---:|---:|---:|---:|---:|
| [hardened amd64](hardened-amd64.json) | 0 | 20 | 17 | 59 | 21 | 22 |
| [triaged amd64](triaged-amd64.json) | 0 | 20 | 17 | 59 | 21 | 22 |
| [hardened arm64](hardened-arm64.json) | 0 | 20 | 17 | 59 | 21 | 22 |
| [triaged arm64](triaged-arm64.json) | 0 | 20 | 17 | 59 | 21 | 22 |

Os 20 achados altos continuam visíveis em cada arquitetura. A análise cobre essas 17 CVEs distintas; os achados médios, baixos e de gravidade desconhecida ficam fora desse parecer. A varredura bruta e a classificação manual permanecem disponíveis separadamente. A fundamentação dos backports da DHI usa as receitas públicas da revisão fixada; não foi possível validar a assinatura VEX no log de transparência do Docker Scout.

A suíte Django passou nos 17 testes com PostgreSQL 16. As verificações de XML e consultas FTS5 foram executadas em ambas as arquiteturas.

## Varredura com OpenVEX

O [OpenVEX local](opac-ssm.openvex.json) registra 13 CVEs corrigidas e quatro com código vulnerável ausente. Cada declaração identifica o digest OCI de cada arquitetura e os pacotes por versão. A declaração de glibc também identifica diretamente os dois pacotes libc6 da revisão DHI corrigida, para que o Trivy reconheça o backport ao percorrer as dependências.

Em 27/12/2026, o Trivy 0.77.0 classificou as 20 ocorrências altas de cada arquitetura como 16 corrigidas e quatro não afetadas. Os relatórios preservam essas ocorrências em `ExperimentalModifiedFindings`. A comparação com uma leitura das mesmas imagens sem VEX confirmou a correspondência de cada CVE e pacote. Restaram 59 ocorrências médias, 21 baixas e 22 de gravidade desconhecida por arquitetura. [amd64](openvex-amd64.json) · [arm64](openvex-arm64.json).

Para repetir a leitura pelo Docker local a partir da raiz do projeto:

```sh
for arch in amd64 arm64; do
    trivy image --image-src docker --platform "linux/$arch" --scanners vuln \
        --vex reports/trivy/opac-ssm.openvex.json --show-suppressed \
        --format json --output "reports/trivy/openvex-$arch.json" "opac_ssm:triaged-$arch"
done
```
