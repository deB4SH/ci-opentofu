ARG REPOSITORY="ghcr.io"
FROM ${REPOSITORY}/opentofu/opentofu:1.13.11-minimal AS tofu
FROM docker.io/library/alpine:3.20
COPY --from=tofu /usr/local/bin/tofu /usr/local/bin/tofu
RUN apk add --no-cache git curl
# user configuration
RUN groupadd -g 1001 worker && \
    useradd --no-log-init -u 1001 -g worker -m -s /usr/sbin/nologin worker
RUN mkdir -p /home/worker \
    /workspace \
    && chown -R worker:worker /home/worker \
    /workspace
# configure runtime
WORKDIR /workspace
USER worker
