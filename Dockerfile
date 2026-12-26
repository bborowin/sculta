# Multi-stage build of the minimal headless Sculta image: HTTP server, CLI and stdio MCP server.
FROM rust:1.83-alpine AS builder
RUN apk add --no-cache musl-dev
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY crates ./crates
COPY grammar ./grammar
# An explicit --target keeps +crt-static off build scripts and proc-macros, which cannot be
# compiled with it. The cache mounts are absent from the image, so binaries are copied to /out.
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/src/target \
    target="$(rustc -vV | sed -n 's/^host: //p')" && \
    RUSTFLAGS="--remap-path-prefix=/root=/home -C target-feature=+crt-static" \
    cargo build --locked --profile static-release --target "$target" \
        -p sculta-server -p sculta-cli -p sculta-mcp && \
    mkdir -p /out && \
    cp "target/$target/static-release/sculta-server" \
       "target/$target/static-release/sculta" \
       "target/$target/static-release/sculta-mcp" /out/

FROM scratch
COPY --from=builder /out/ /
ENV SCULTA_BIND=0.0.0.0:8080
EXPOSE 8080
ENTRYPOINT ["/sculta-server"]
