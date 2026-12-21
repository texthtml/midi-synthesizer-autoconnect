FROM alpine:3.25 AS builder

RUN apk add cargo --repository=http://dl-cdn.alpinelinux.org/alpine/edge/testing/

RUN apk add alsa-lib-dev

WORKDIR /app

# Vendored-sources config lives outside .cargo/ so Renovate can still resolve crates.io deps
COPY docker/cargo-config.toml /app/.cargo/config.toml
ADD Cargo.toml Cargo.lock /app/
ADD vendor /app/vendor/

RUN mkdir src && echo 'fn main() {}' > src/main.rs && \
    cargo build --release --offline

ADD src /app/src/

RUN touch src/main.rs && \
    cargo build --release --offline

FROM alpine:3.25

RUN apk add --no-cache libgcc alsa-lib

COPY --from=builder /app/target/release/midi-synthesizer-autoconnect /usr/bin/

CMD ["/usr/bin/midi-synthesizer-autoconnect"]
