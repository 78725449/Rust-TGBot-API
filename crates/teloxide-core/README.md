<div align="center">

  <h1>teloxide-core</h1>

  The core part of the **Rust-TGBot-API** framework, providing tools for making requests to the
  [Telegram Bot API](https://core.telegram.org/bots/api) with ease. This library is fully
  asynchronous and built using [`tokio`].

</div>

```toml
teloxide-core = { git = "https://github.com/78725449/Rust-TGBot-API.git", rev = "0bacfcaa" }
```

_Compiler support: requires rustc 1.85+_.

This crate is the request-and-type layer for the Telegram Bot API: it ships every request method,
payload, and API type, and is what the high-level `teloxide` framework builds on.

[`tokio`]: https://tokio.rs
