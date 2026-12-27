OPAC SSM
========

Static Storage Management for OPAC website

.. image:: https://travis-ci.org/scieloorg/opac_ssm.svg?branch=master
    :target: https://travis-ci.org/scieloorg/opac_ssm

.. image:: https://img.shields.io/badge/built%20with-Cookiecutter%20Django-ff69b4.svg
     :target: https://github.com/pydanny/cookiecutter-django/
     :alt: Built with Cookiecutter Django

.. image:: https://landscape.io/github/scieloorg/opac_ssm/master/landscape.svg?style=flat
   :target: https://landscape.io/github/scieloorg/opac_ssm/master
   :alt: Code Health

.. image:: https://pyup.io/repos/github/scieloorg/opac_ssm/shield.svg
     :target: https://pyup.io/repos/github/scieloorg/opac_ssm/
     :alt: Updates

.. image:: https://pyup.io/repos/github/scieloorg/opac_ssm/python-3-shield.svg
     :target: https://pyup.io/repos/github/scieloorg/opac_ssm/
     :alt: Python 3
     
.. image:: https://images.microbadger.com/badges/image/scieloorg/opac_ssm.svg
     :target: https://microbadger.com/images/scieloorg/opac_ssm
     :alt: Get your own image badge on microbadger.com

.. image:: https://images.microbadger.com/badges/version/scieloorg/opac_ssm.svg
     :target: https://microbadger.com/images/scieloorg/opac_ssm
     :alt: Get your own version badge on microbadger.com

.. image:: https://images.microbadger.com/badges/commit/scieloorg/opac_ssm.svg
     :target: https://microbadger.com/images/scieloorg/opac_ssm
     :alt: Get your own commit badge on microbadger.com

:License: BSD


Ambiente e atualização
======================

O SSM usa Python 3.11, Django 5.2, Celery 5, PostgreSQL 16,
Redis 7 e Elasticsearch 7.17. O contrato gRPC está em
``grpc_ssm/opac.proto``. O cliente do OPAC Proc usa esse contrato.

Para iniciar um ambiente de desenvolvimento vazio, execute
``make dev_compose_build`` e ``make dev_compose_up``. O serviço Django aplica
as migrações ao iniciar. Execute a suíte com ``make dev_compose_django_test``.
Para preparar a imagem usada pelo Compose de produção, execute
``docker build -t opac_ssm:local .`` ou configure ``OPAC_SSM_IMAGE`` com
a referência da imagem publicada.

A imagem de produção usa Docker Hardened Images com Python 3.11 e Debian
13. O processo usa o UID/GID 999. Os diretórios de mídia, arquivos
estáticos e estado do Celery Beat precisam permitir escrita para esse
usuário. A agenda fica em ``/var/lib/opac-ssm/celerybeat-schedule``.
Se a instalação mantém a agenda em volume, monte-o em
``/var/lib/opac-ssm`` ou configure ``CELERY_BEAT_SCHEDULE_FILENAME`` com o
caminho já utilizado. Para gerar os módulos gRPC, use a imagem de
desenvolvimento com ``python manage.py gen_pb_files`` no diretório do projeto.

Os relatórios da varredura de vulnerabilidades com Trivy estão em
``reports/trivy/``, com os resultados antes e depois para amd64 e arm64.
A análise das 17 CVEs altas, as fontes dos backports e a nova varredura
estão em ``reports/trivy/triagem-altas.md``. A triagem das 59 ocorrências
médias, o VEX atualizado e os resultados por arquitetura estão em
``reports/trivy/triagem-medias.md``. A revisão das ocorrências baixas e de
severidade desconhecida está em ``reports/trivy/triagem-baixas-desconhecidas.md``.
A correção do wheel de produção do cryptography e a versão do OpenSSL
carregada em cada arquitetura estão em ``reports/trivy/cryptography-openssl.md``.

Para atualizar uma instalação existente:

#. Pause os produtores e aguarde a conclusão das tarefas Celery. Suspenda
   as escritas e faça backup do banco com ``pg_dump -Fc`` e da mídia
   indicada por ``DJANGO_MEDIA_ROOT``. Guarde também a configuração e as
   imagens da versão anterior.
#. Restaure o dump com ``pg_restore --exit-on-error --no-owner`` em um banco
   PostgreSQL 16 vazio. Os arquivos Compose usam novos diretórios para o
   PostgreSQL e o índice. Configure todos os serviços para acessar a mesma
   cópia da mídia e preserve os caminhos relativos dos arquivos.
#. Com os serviços auxiliares disponíveis, execute
   ``docker compose run --rm django python manage.py migrate`` e
   ``docker compose run --rm django python manage.py rebuild_index --noinput``.
#. Confira as contagens de ativos e buckets, leia uma amostra de arquivos
   pelo UUID original e compare os checksums. Faça um envio pelo OPAC Proc
   e confira o estado da tarefa e a consulta por metadados antes de reabrir
   as escritas.
#. Para reverter antes da reabertura, volte às imagens, banco, índice e
   mídia anteriores. Se já houver novas escritas, reconcilie esses dados
   antes da troca.

Configuração: Variáveis de ambiente:
====================================

Docker:
-------

* ``USE_DOCKER`` - se o ambiente é feito com docker, definir como: 'yes'

Database:
---------

* ``DATABASE_URL`` - URL completa da conexão, com precedência sobre as variáveis abaixo.
* ``POSTGRES_USER`` - usuário postgres (requerido)
* ``POSTGRES_PASSWORD`` - senha do usuário postgres (requerido)


Django:
-------

* ``DJANGO_SETTINGS_MODULE``- caminho do modulo de settings. (default: 'config.settings.production')
* ``DJANGO_DEBUG`` - habilita/deshabilita modo debug da webapp (default: False)
* ``DJANGO_ACCOUNT_ALLOW_REGISTRATION`` - habilita/deshabilita cadastro de usuários (default: True)
* ``DJANGO_ADMIN_URL`` - URL do admin (default: quando acessar /admin gera erro)
* ``DJANGO_SECRET_KEY`` - segredo para segurança (default: gera erro)
* ``DJANGO_ALLOWED_HOSTS`` - host permitidos (default: '*' (aceita tudo, deveria ser somente o host do ssm somente))
* ``FILE_UPLOAD_MAX_MEMORY_SIZE`` - espaço em memoria máximo (em bytes) utilizada n upload de arquivos (default: 2621440 equivale a: 2.5MB)
* ``DJANGO_SECURE_SSL_REDIRECT`` -

Django (email):
---------------

* ``DJANGO_DEFAULT_FROM_EMAIL`` - email padrão no from (default: 'OPAC SSM <noreply@example.com>')
* ``DJANGO_EMAIL_SUBJECT_PREFIX`` - email padrão no from (default: '[OPAC SSM] ')
* ``DJANGO_EMAIL_HOST`` - host do servidor de envio de emails (default: 'mailhog')
* ``DJANGO_EMAIL_PORT`` - porta do servidor de envio de emails (default: 1025)
* ``DJANGO_EMAIL_HOST_USER`` - usuário do servidor de envio de email (default: '')
* ``DJANGO_EMAIL_HOST_PASSWORD`` - senha do usuário do servidor de envio de email (default: '')
* ``DJANGO_EMAIL_USE_TLS`` - True/False dependendo se o servidor de envio de email usa TLS na autenticação (default: False)
* ``DJANGO_EMAIL_USE_SSL`` - True/False dependendo se o servidor de envio de email usa SSL na autenticação (default: False)


Sentry:
-------

* ``DJANGO_SENTRY_DSN`` - DSN do Sentry (default: não reporta nada, obter o DSN de: https://homolog.sentry.scielo.org/sentry/homologopacssmscieloorg/settings/keys/)
* ``DJANGO_SENTRY_LOG_LEVEL`` - (integer) nivel de log do Sentry (default: logging.INFO)  - Mais info: https://docs.python.org/2/library/logging.html#logging-levels


Redis:
------

* ``REDIS_URL`` - URL de conexão para o servidor Redis (default: "redis://127.0.0.1:6379", no entrypoint.sh definido como: "redis://redis:6379")


Haystack:
---------

* ``HAYSTACK_CONNECTIONS_HOST`` - host do servidor de indice (ElasticSearch) (default: '127.0.0.1')
* ``HAYSTACK_CONNECTIONS_PORT`` - porta do servidor de indice (ElasticSearch) (default: '9200')
* ``HAYSTACK_CONNECTIONS_INDEX`` - nome do indice no servidor de indice (ElasticSearch) (default: 'opac_ssm_idx')


Servidor GRPC:
--------------

* ``GRCP_HOST`` - host do servidor gRPC (default: '[::]')
* ``GRCP_PORT`` - porta do servidor gRPC (default: 5000)
* ``GRCP_MAX_WORKERS`` - porta do servidor de indice (ElasticSearch) (default: 4)


GRPC Server
===========

Command to generate GRPC class:

.. code-block:: python

    python manage.py gen_pb_files


