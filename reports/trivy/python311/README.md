# Python 3.11.18 no opac_ssm

Em 27/12/2026, as imagens locais `opac_ssm:py9-amd64` e `opac_ssm:py9-arm64` receberam cinco backports de segurança e duas mitigações. O pacote DHI continua identificado como `python-3.11 3.11.18-11`. As nove declarações do [OpenVEX v5](../opac-ssm.openvex.json) identificam as imagens por digest. A triagem cobre o código da aplicação, os pacotes instalados e as configurações conhecidas. A presença de um chamador em uma dependência indica onde a função pode ser usada; a exploração depende também das entradas e da configuração do serviço.

| CVE | Uso no opac_ssm e nas dependências | Decisão para as duas imagens |
|---|---|---|
| CVE-2026-147483 | Clientes HTTP de saída, incluindo requests/urllib3, usam o parser de respostas de `http.client`. A ambiguidade depende da resposta do servidor ou de um intermediário. | **Corrigida**. O parser compara todos os comprimentos declarados e preserva as verificações de sintaxe da DHI. [CPython #163473](https://github.com/python/cpython/pull/163473) |
| CVE-2026-124249 | `requests.Session` cria um `RequestsCookieJar`. Uma sessão que retenha cookies entre requisições pode processar uma exclusão enviada por outro domínio. | **Corrigida**. A exclusão de cookies expirados passa pela política do jar. [CPython #161583](https://github.com/python/cpython/pull/161583) |
| CVE-2026-16052 | Django usa `SimpleCookie/Morsel` nas respostas e no armazenamento de mensagens. O risco exige controle sobre um atributo do cookie, como Path ou Domain. Esse controle externo não foi demonstrado. | **Corrigida**. A validação dos atributos se aplica à atribuição direta, a `setdefault` e a `update`. [CPython #161903](https://github.com/python/cpython/pull/161903) |
| CVE-2026-19552 | `redis/ocsp.py` chama `ssl.get_server_certificate`. O caminho depende da configuração de TLS e OCSP. A configuração conhecida de HML usa `redis://`. | **Corrigida**. A função ativa a verificação do nome quando recebe uma CA. [CPython #161671](https://github.com/python/cpython/pull/161671) |
| CVE-2026-115559 | A busca no serviço e nas dependências não identificou cliente IMAP ativo. O backend de e-mail do Django usa SMTP. | **Corrigida preventivamente**. O backport da série 3.11 descarta as respostas IMAP acumuladas antes de STARTTLS. [CPython #161757](https://github.com/python/cpython/pull/161757) |
| CVE-2026-12345 | O uso direto de `TemporaryDirectory` no projeto está nos testes. O Django também usa a API para verificar suporte a links simbólicos. A exposição requer alteração concorrente na árvore durante a limpeza. | **Mitigada, VEX affected**. O runtime usa `/var/tmp/opac-ssm`, modo 0700, UID 999. Outro processo com o mesmo UID ainda pode acessar a árvore. [CPython #161944](https://github.com/python/cpython/pull/161944) |
| CVE-2026-115791 | Afeta a extração pelas CLIs de tarfile/zipfile. Não foi encontrada invocação dessas CLIs no fluxo de mídia do serviço. | **Mitigada, VEX affected**. `PYTHONSAFEPATH=1` retira o diretório corrente do caminho inicial de importação; um arquivo .pth registra /app para os serviços. A configuração pode ser desativada pelo operador. O backport completo envolve o interpretador. [CPython #161728](https://github.com/python/cpython/pull/161728) |
| CVE-2025-12781 | Assinaturas e tokens de URL do Django e a biblioteca PyJWT chamam o decodificador Base64 URL-safe que também aceita caracteres do alfabeto padrão. O conversor JSON do protobuf também o usa; o serviço gRPC usa protobuf binário. | **Aberta, VEX affected**. A aceitação de representações alternativas requer revisão do contrato de cada protocolo. O Debian registra a restrição de compatibilidade do backport. [Debian](https://security-tracker.debian.org/tracker/CVE-2025-12781) |
| CVE-2026-3446 | O parser multipart do Django e os desserializadores do Kombu, incluindo o transporte virtual usado pelo Redis, chamam decodificadores permissivos. A diferença de interpretação depende de quem processa a entrada depois do padding. | **Aberta, VEX affected**. Aplicar validação estrita requer testes com as mensagens e uploads aceitos por cada protocolo. [Debian](https://security-tracker.debian.org/tracker/CVE-2026-3446) |

Os cinco arquivos em [docker/python](../../../docker/python/) contêm os backports locais. Os PRs da série 3.11 ainda estavam abertos na consulta. As revisões consultadas foram `d32fe73bd161` (#163473), `9af3566b2b2e` (#161583), `e84bb3c643f0` (#161903), `46876c7d945f` (#161671) e `eb4919ca7f7e` (#161757).

## Resultados por arquitetura

Cada célula informa o número de ocorrências e leva ao relatório correspondente. O Scout 1.26.0 indexou 103 pacotes em amd64 e 105 em arm64. Os identificadores de CVE coincidiram nas duas plataformas.

| Varredura | amd64 | arm64 | Severidades em cada plataforma |
|---|---:|---:|---|
| Scout bruto | [27](scout-raw-amd64.sarif) | [27](scout-raw-arm64.sarif) | 1 alta, 23 médias, 2 baixas, 1 sem classificação |
| Scout com VEX | [6](scout-vex-amd64.sarif) | [6](scout-vex-arm64.sarif) | 5 médias, 1 baixa |
| Trivy 0.77.0 bruto | [122](trivy-raw-amd64.json) | [122](trivy-raw-arm64.json) | 20 altas, 59 médias, 21 baixas, 22 desconhecidas |
| Trivy com VEX | [9](trivy-vex-amd64.json) | [9](trivy-vex-arm64.json) | 1 média, 8 baixas |

O Scout com VEX manteve as quatro CVEs de Python classificadas como afetadas, a CVE-2010-4756 da glibc e a CVE-2025-66382 do Expat. O Trivy identificou sete ocorrências na glibc, uma no Expat e uma no SQLite depois do VEX. Os relatórios JSON com VEX preservam as 113 ocorrências suprimidas em `ExperimentalModifiedFindings`. A conferência por CVE, pacote e versão recompôs as 122 ocorrências brutas nas duas arquiteturas.

## Imagens e verificações

| Plataforma | Digest do índice local |
|---|---|
| linux/amd64 | `sha256:e586a2d8a06c46b41b0691aa66673b11c30e625f731b31d260f4be5e1edeb1d9` |
| linux/arm64 | `sha256:df890623b77bc31d1f9c3c4375ab9eb8f95674cb415d1acfc06d8b4cd0a7b5a7` |

As duas imagens passaram em `manage.py check` com as configurações de produção e serviços externos desconectados. Os testes locais cobriram cookies de resposta do Django, preparação de requisição pelo requests, leitura HTTP com comprimentos idênticos, transição IMAP STARTTLS simulada, configuração de hostname com CA, ciclo válido de JWT, permissões do diretório temporário e execução de zipfile fora de /app. Ambas reportaram Python 3.11.18 e OpenSSL 3.5.10. São imagens locais construídas a partir da árvore de trabalho, incluindo a alteração preexistente de leitura de mídia no gRPC.

Para repetir a comparação, na raiz do projeto e com as tags locais disponíveis, substitua ARCH por amd64 ou arm64.

```sh
arch=amd64
docker scout cves --platform "linux/$arch" "local://opac_ssm:py9-$arch"
docker scout cves --platform "linux/$arch" --vex-author Codex --vex-location reports/trivy/opac-ssm.openvex.json --only-vex-affected "local://opac_ssm:py9-$arch"
trivy image --image-src docker --platform "linux/$arch" --scanners vuln "opac_ssm:py9-$arch"
trivy image --image-src docker --platform "linux/$arch" --scanners vuln --vex reports/trivy/opac-ssm.openvex.json --show-suppressed "opac_ssm:py9-$arch"
```
