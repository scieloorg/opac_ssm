# Base64 no opac_ssm

As imagens locais de 27/12/2026 incluem validação nos decodificadores de tokens, uploads e mensagens. O [VEX v6](../opac-ssm.openvex.json) mantém as duas CVEs como `affected` para os digests abaixo. O pacote Python 3.11.18-11 ainda expõe as APIs permissivas a outros consumidores. O Debian documenta a restrição de compatibilidade para backports na série 3.11. [CVE-2025-12781](https://security-tracker.debian.org/tracker/CVE-2025-12781) · [CVE-2026-3446](https://security-tracker.debian.org/tracker/CVE-2026-3446)

| Entrada | Mudança e compatibilidade |
|---|---|
| Tokens e assinaturas | Django e PyJWT agora validam o alfabeto Base64url antes da decodificação estrita. O decodificador recompõe o padding omitido pelos emissores. A validação de assinatura continua a cargo das bibliotecas. |
| Formulários e uploads | Django remove o espaço em branco da codificação MIME antes da validação estrita. Na leitura de arquivos em blocos, o parser lembra se já encontrou padding terminal. Campos declarados como Base64 com codificação inválida geram erro de multipart. Uploads binários continuam seguindo seu caminho habitual. |
| Celery e Redis | O leitor de bytes do serializador JSON do Kombu e o leitor do corpo no transporte virtual usado pelo Redis validam o Base64 padrão. Ambos admitem quebras de linha. Os produtores mantêm o mesmo formato de mensagem. |

O conversor JSON do protobuf é um exemplo de consumidor que ainda chama o decodificador URL-safe geral. O gRPC do serviço usa protobuf binário. Para a CVE de padding, os caminhos residuais incluem decodificadores de allauth e a autenticação opcional do Tastypie. A disponibilidade desses módulos na imagem justifica manter as pendências no VEX; a exposição de cada caminho depende da configuração e da origem dos dados.

## Compatibilidade verificada

O [teste de interoperabilidade](check_compatibility.py) produziu dados com a imagem anterior e consumiu-os com a nova, e repetiu o teste no sentido inverso em cada arquitetura. Foram verificados JWT, objetos assinados e comprimidos do Django, identificadores de URL com e sem padding e um corpo de tarefa Celery com bytes binários no JSON do Kombu e no envelope do transporte virtual.

Os testes de multipart compararam o conteúdo recebido com os 262.145 bytes originais, em upload binário e Base64 MIME com quebras de linha, atravessando vários blocos de leitura. Em cada arquitetura, um worker Celery local consumiu uma tarefa JSON e devolveu o checksum esperado de 262.144 bytes. O worker usou broker em memória. O codec usado por Redis foi exercitado separadamente. O `manage.py check` com configurações de produção passou em ambas. Os dados dos testes são sintéticos.

## Imagens e varreduras

| Plataforma | Imagem local | Digest do índice |
|---|---|---|
| amd64 | `opac_ssm:b64-amd64` | `sha256:39cdb2cafaa7fdfee931795f685879b820336f19682b6ea36a8630423a55188e` |
| arm64 | `opac_ssm:b64-arm64` | `sha256:7bd127b7f834f08a3795bff4944edf66d66b1aae96370fa2e6bb66b8ab242239` |

| Scanner | amd64 | arm64 | Severidade por imagem |
|---|---:|---:|---|
| Scout 1.26.0 bruto | [27](scout-raw-amd64.sarif) | [27](scout-raw-arm64.sarif) | 1 alta, 23 médias, 2 baixas, 1 sem classificação |
| Scout com VEX | [6](scout-vex-amd64.sarif) | [6](scout-vex-arm64.sarif) | 5 médias, 1 baixa |
| Trivy 0.77.0 bruto | [122](trivy-raw-amd64.json) | [122](trivy-raw-arm64.json) | 20 altas, 59 médias, 21 baixas, 22 desconhecidas |
| Trivy com VEX | [9](trivy-vex-amd64.json) | [9](trivy-vex-arm64.json) | 1 média, 8 baixas |

As duas CVEs de Base64 aparecem nos relatórios do Scout com VEX. As nove ocorrências visíveis no Trivy pertencem a glibc, Expat e SQLite. Os relatórios JSON também conservam as 113 ocorrências suprimidas. As imagens foram construídas a partir da árvore local que já incluía a alteração de leitura de mídia no gRPC.
