default:
    just --list

cargo-all:
    cargo +nightly fmt
    cargo clippy --all-targets -- -D warnings
    cargo test --all-features
