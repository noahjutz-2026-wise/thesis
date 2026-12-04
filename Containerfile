FROM ghcr.io/jdx/mise:2026.12.3-debian

ARG GIT_HASH
ARG GIT_TAG
ENV GIT_HASH=${GIT_HASH}
ENV GIT_TAG=${GIT_TAG}
ENV TPIX_API_KEY=${TPIX_API_KEY}

WORKDIR /app

COPY mise.toml mise.lock ./

COPY src src
COPY vendor vendor

CMD mise x -- tpix login -k ${TPIX_API_KEY} && \
    mise x -- tpix pull && \
    mise x -- typst compile src/main.typ /output/main.pdf \
    --ignore-system-fonts \
    --font-path src/assets \
    --pdf-standard a-3b \
    --input "GIT_HASH=${GIT_HASH}" \
    --input "GIT_TAG=${GIT_TAG}" \
    --root .
