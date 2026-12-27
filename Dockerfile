FROM python:3.11-slim-trixie AS base
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

FROM base AS runtime-fix-tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential debhelper libexpat1-dev pkgconf tcl8.6-dev xz-utils quilt \
    && rm -rf /var/lib/apt/lists/*

FROM runtime-fix-tools AS cryptography-wheel
# Build against the shared OpenSSL 3.5 ABI used by the production runtime.
ADD --checksum=sha256:1f763c5bcb70bd3edcf94ba085ea576de3e1f8ca77703b7c06838a67762d7483 https://files.pythonhosted.org/packages/e5/a7/3c9b78fd33e9c264b88fb9233dba784eb3516c892386b404f93e4cb5c68b/cryptography-51.0.1.tar.gz /src/cryptography-51.0.1.tar.gz
RUN apt-get update && apt-get install -y --no-install-recommends cargo libssl-dev libffi-dev \
    && OPENSSL_NO_VENDOR=1 pip wheel --no-cache-dir --no-deps --wheel-dir=/wheels /src/cryptography-51.0.1.tar.gz \
    && rm -rf /var/lib/apt/lists/*

FROM base AS builder
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements /requirements
ARG REQUIREMENTS_FILE=production.txt
RUN --mount=type=bind,from=cryptography-wheel,source=/wheels,target=/wheels \
    pip install --no-cache-dir /wheels/cryptography-*.whl -r "/requirements/${REQUIREMENTS_FILE}" \
    && pip uninstall -y setuptools wheel && pip check && pip uninstall -y pip \
    && ln -sfn /usr/bin/python3.11 /opt/venv/bin/python \
    && sed -i 's|/usr/local/bin|/usr/bin|g' /opt/venv/pyvenv.cfg

FROM runtime-fix-tools AS runtime-fixes
COPY docker/sqlite/ /fixes/sqlite/
COPY docker/build-runtime-fixes.sh /fixes/build.sh
RUN sh /fixes/build.sh

FROM dhi.io/python:3.11-debian13@sha256:7bb7aa2fa2feca2a02608f2818ff69cb79cc0da33b717b91b49f047121fde380 AS runtime-base
FROM runtime-fix-tools AS openssl-fix
RUN apt-get update && apt-get install -y --no-install-recommends libzstd-dev zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*
COPY docker/openssl/ /fixes/openssl/
RUN --mount=type=bind,from=runtime-base,target=/dhi sh /fixes/openssl/build.sh

FROM base AS runtime-packages
COPY --from=runtime-base / /runtime/
COPY --from=runtime-fixes /out/ /fixes/
COPY --from=openssl-fix /out/ /fixes/
COPY docker/prepare-runtime.sh /tmp/prepare-runtime.sh
RUN sh /tmp/prepare-runtime.sh

# Apply the CPython runtime-only backports outside the final shell-less image.
FROM runtime-fix-tools AS python-fixes
COPY docker/python/*.patch /fixes/python/
RUN --mount=type=bind,from=runtime-packages,source=/runtime/usr/lib/python3.11,target=/stdlib \
    mkdir -p /out/http && cp /stdlib/http/client.py /stdlib/http/cookiejar.py /stdlib/http/cookies.py /out/http/ \
    && cp /stdlib/imaplib.py /stdlib/ssl.py /out/ \
    && for fix in /fixes/python/*.patch; do patch --batch --fuzz=0 -d /out -p2 < "$fix" || exit 1; done

# Patch the pinned dependency sources used by the production venv.
FROM runtime-fix-tools AS base64-fixes
COPY docker/python/dependencies/base64.patch /fixes/base64.patch
RUN --mount=type=bind,from=builder,source=/opt/venv/lib/python3.11/site-packages,target=/deps \
    mkdir /out && cd /deps && cp --parents django/core/signing.py django/utils/http.py \
        django/http/multipartparser.py jwt/utils.py kombu/utils/json.py kombu/transport/virtual/base.py /out/ \
    && patch --forward --batch --fuzz=0 -d /out -p1 < /fixes/base64.patch

FROM scratch
COPY --from=runtime-packages /runtime/ /
COPY --from=builder /opt/venv /opt/venv
COPY --from=base64-fixes /out/ /opt/venv/lib/python3.11/site-packages/
COPY docker/python/dependencies/opac_ssm_base64.py /opt/venv/lib/python3.11/site-packages/
COPY --from=python-fixes /out/ /usr/lib/python3.11/
COPY docker/python/opac-ssm.pth /opt/venv/lib/python3.11/site-packages/opac-ssm.pth
ENV PATH="/opt/venv/bin:/usr/bin:/bin" \
    HOME=/var/lib/opac-ssm \
    PYTHONUNBUFFERED=1 \
    PYTHONSAFEPATH=1 \
    TMPDIR=/var/tmp/opac-ssm \
    PYTHONDONTWRITEBYTECODE=1 \
    CELERY_BEAT_SCHEDULE_FILENAME=/var/lib/opac-ssm/celerybeat-schedule

# Build-time metadata as defined at http://label-schema.org
ARG OPACSSM_BUILD_DATE
ARG OPACSSM_VCS_REF
ARG OPACSSM_WEBAPP_VERSION

ENV OPACSSM_BUILD_DATE=${OPACSSM_BUILD_DATE}
ENV OPACSSM_VCS_REF=${OPACSSM_VCS_REF}
ENV OPACSSM_WEBAPP_VERSION=${OPACSSM_WEBAPP_VERSION}

LABEL org.label-schema.build-date=$OPACSSM_BUILD_DATE \
      org.label-schema.name="OPACSSM WebApp - production build" \
      org.label-schema.description="OPACSSM WebApp main app" \
      org.label-schema.url="https://github.com/scieloorg/opac_ssm/" \
      org.label-schema.vcs-ref=$OPACSSM_VCS_REF \
      org.label-schema.vcs-url="https://github.com/scieloorg/opac_ssm/" \
      org.label-schema.vendor="SciELO" \
      org.label-schema.version=$OPACSSM_WEBAPP_VERSION \
      org.label-schema.schema-version="1.0"

WORKDIR /app
COPY manage.py VERSION ./
COPY assets_manager/ assets_manager/
COPY config/*.py config/
COPY config/settings/ config/settings/
COPY grpc_ssm/ grpc_ssm/
COPY opac_ssm/ opac_ssm/
COPY --chmod=0555 docker/entrypoint.py /entrypoint.sh
COPY --chmod=0555 docker/entrypoint.py /gunicorn.sh
COPY --chmod=0555 docker/entrypoint.py /start-grpc.sh

USER 999:999
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/gunicorn.sh"]
