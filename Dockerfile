# Rust-TGBot-API 发布镜像（多阶段构建）
#
# 仓库本身是 Rust 库（teloxide / teloxide-core / teloxide-macros）。GitHub Packages
# 不支持 Rust crate 仓库，所以对外发布渠道用容器镜像承载：镜像构建阶段直接在
# GitHub Actions 的构建器里从源码编译，产物（rlib / 文档 / 依赖清单）随镜像一起发布。

# ---------- 构建阶段：在 GitHub Actions 上编译 ----------
# 用最新稳定版工具链：合并后依赖（如 reqwest 0.13）已高于 MSRV 1.85，
# MSRV 是靠 CI 里降级依赖来保证的，发布构建用稳定版最稳。
# rustls 0.23 默认走 aws-lc-rs，aws-lc-sys 需要 cmake / perl / C 编译器，
# 精简镜像里没有，先装上；teloxide 默认特性 native-tls 编译 openssl-sys
# 还需要 OpenSSL 开发头（libssl-dev）。
FROM rust:slim-bookworm AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake clang perl pkg-config libssl-dev ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY crates/ ./crates/

# 编译整个 workspace 的 release 产物 + 文档
RUN cargo build --release --workspace && \
    cargo doc --release --no-deps --workspace

# ---------- 发布阶段：只保留产物 ----------
FROM debian:trixie-slim

LABEL org.opencontainers.image.title="Rust-TGBot-API" \
      org.opencontainers.image.description="Rust framework for the Telegram Bot API (teloxide / teloxide-core / teloxide-macros), built on GitHub Actions" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.source="https://github.com/78725449/Rust-TGBot-API"

# 编译产物：release 构建输出（rlib / 文档）
COPY --from=builder /src/target/release/ /usr/local/lib/rust-tgbot-api/

# 源码快照，便于在容器内复现 / 调试
COPY crates/ /usr/local/src/crates/
COPY Cargo.toml Cargo.lock /usr/local/src/
COPY README.md LICENSE CHANGELOG.md /usr/local/src/

WORKDIR /usr/local/src
