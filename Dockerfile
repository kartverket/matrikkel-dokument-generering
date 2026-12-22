# Stage 1: Build
FROM dhi.io/bun:1.4.5-alpine-dev@sha256:4cc4739ae0a659f2500c611f7f2eccfbe9c2f0dc2e9ec8896fad9582c16a58eb AS builder

WORKDIR /srv

COPY . ./

RUN bun ci
RUN bun run build     # builds dist/
RUN bun build src/api/server.ts --outfile server.js --target bun --bundle

# Stage 2: Runtime
FROM dhi.io/bun:1.4.5-alpine@sha256:fc95e2aed2deaf79cf3071fca2f4d6fdfc58325eea77d62bc793d9db05b8728e AS runtime

ENV USER_ID=65532 \
    TZ=Europe/Oslo \
    PORT=8087

WORKDIR /srv

COPY --from=builder --chown=${USER_ID}:${USER_ID} /srv/server.js ./server.js
COPY --from=builder --chown=${USER_ID}:${USER_ID} /srv/dist ./dist

USER ${USER_ID}

EXPOSE 8087

CMD ["bun", "server.js"]
