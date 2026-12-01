ARG REPOSITORY="ghcr.io"
FROM ${REPOSITORY}/opentofu/opentofu:1.13.11-minimal@sha256:e7cb7de7e0da44750e7023987ce7a9792c32965a538d21427dce33015fdb607e AS tofu
FROM docker.io/library/alpine:3.20@sha256:d9e853e87e55526f6b2917df91a2115c36dd7c696a35be12163d44e6e2a4b6bc
COPY --from=tofu /usr/local/bin/tofu /usr/local/bin/tofu
RUN apk add --no-cache git curl
# user configuration
RUN addgroup -g 1001 worker \
    && adduser -D -u 1001 -G worker -s /sbin/nologin worker
RUN mkdir -p /home/worker \
    /workspace \
    && chown -R worker:worker /home/worker \
    /workspace
# configure runtime
WORKDIR /workspace
USER worker
