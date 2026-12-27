# CVE-2026-121481 no wheel cryptography

Em 27/12/2026, o wheel de produção foi recompilado a partir da fonte oficial de cryptography 51.0.1, com SHA-256 verificado no Dockerfile. O backend agora usa o OpenSSL 3.5.10 compartilhado do runtime Debian. O fornecedor exclui a série 3.5 da faixa afetada por esta CVE. [Comunicado do OpenSSL](https://openssl-library.org/news/secadv/20261222.txt)

| Imagem local | Identificador OCI usado pelo Trivy | OpenSSL informado pelo backend |
|---|---|---|
| `opac_ssm:wheel-amd64` | `sha256:a8c540a2614d2059f8d5da520103f837d47aafca4ba47fbef9fbfa84097d7790` | OpenSSL 3.5.10 1 Dec 2026 |
| `opac_ssm:wheel-arm64` | `sha256:1015a90a5449b190eddc8794beb3dfddd92f1165d70c6d94a6b2969c403be0ff` | OpenSSL 3.5.10 1 Dec 2026 |

Nas duas imagens, as bibliotecas mapeadas pelo processo antes de importar o módulo Python ssl foram libcrypto.so.3 e libssl.so.3 do diretório multiarch do sistema. O backend também passou por verificações funcionais de SHA-256 e AES-GCM. Para consultar a versão diretamente:

```sh
for arch in amd64 arm64; do
  docker run --rm --platform "linux/$arch" --entrypoint python "opac_ssm:wheel-$arch" \
    -c 'from cryptography.hazmat.backends.openssl.backend import backend; print(backend.openssl_version_text())'
done
```

O [OpenVEX v4](opac-ssm.openvex.json) registra o wheel recompilado como corrigido apenas nos dois novos digests e preserva o estado afetado nos dois digests históricos que usavam OpenSSL 4.1.1. A correção refere-se ao backend do wheel identificado.

## Resultados do Trivy

Trivy 0.77.0, base de 27/12/2026 às 13:24 UTC. A ocorrência na cópia privada do wheel havia sido identificada por inspeção direta. O relatório bruto do scanner identifica esta CVE nos pacotes Debian de OpenSSL.

| Imagem | Relatório | Críticas | Altas | Médias | Baixas | Desconhecidas |
|---|---|---:|---:|---:|---:|---:|
| amd64 | [Bruto](wheel-amd64.json) | 0 | 20 | 59 | 21 | 22 |
| amd64 | [Com VEX](wheel-openvex-amd64.json) | 0 | 0 | 1 | 8 | 0 |
| arm64 | [Bruto](wheel-arm64.json) | 0 | 20 | 59 | 21 | 22 |
| arm64 | [Com VEX](wheel-openvex-arm64.json) | 0 | 0 | 1 | 8 | 0 |
