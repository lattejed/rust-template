# GitHub Copilot Instructions

## Core Philosophy & Style

- Write **idiomatic Rust** following the official Rust Book, Rust API Guidelines (rust-lang/api-guidelines), and Pragmatic Rust Guidelines.
- Prefer **safety**, **clarity**, and **performance** in that order — never sacrifice safety for minor performance gains.
- Follow **"fearless concurrency"** principles: use ownership, borrowing, and Send/Sync where appropriate.
- Use **explicit** error handling with `thiserror` for custom errors; avoid `unwrap()`/`expect()` except in tests, main(), or quick prototypes.
- Prefer `&str` over `String` when possible; use `Cow<str>` judiciously.
- Favor iterators and functional style over imperative loops when readability is not harmed.
- Use async/await with Tokio for all I/O operations.

## Cargo & Project Structure

- This is a **single-crate project** (not a workspace).
- Keep `Cargo.toml` clean: dependencies are sorted alphabetically (use `cargo-sort`).
- Use `#[tokio::test]` for async unit tests.

## Dependencies & Tooling

### Adding New Dependencies

- **Do NOT** add new dependencies without explicit approval in the issue/PR description.
- Keep dependencies minimal - only add what's truly necessary.
- Prefer well-maintained, popular crates from the Rust ecosystem.
- Always use `cargo-sort` after adding dependencies to maintain alphabetical order.
- **Update this file**: When adding new dependencies, update the "Current Dependencies" section above with the new dependency, its version, and a brief description of its purpose.

### Development Tools

Install these for the full development workflow:

- Rust toolchain 1.92.0 (see `rust-toolchain.toml`)
- `rustfmt` and `clippy` for both stable and nightly toolchains (via `rustup component add rustfmt clippy` and `rustup component add rustfmt --toolchain nightly`)
- Nightly Rust toolchain (via `rustup toolchain install nightly`) - required for unstable rustfmt features
- `just` (task runner): `cargo install just`
- `cargo-sort` (for sorting deps): `cargo install cargo-sort`

### Commands

**Format code:**

```bash
cargo +nightly fmt        # Format with nightly (required for unstable features)
```

**Check formatting (CI-style):**

```bash
cargo +nightly fmt --check
```

**Lint with Clippy:**

```bash
cargo clippy --all-targets -- -D warnings
```

**Run tests:**

```bash
cargo test
```

**Build:**

```bash
cargo build               # Debug build
cargo build --release     # Optimized release build
```

**Sort dependencies:**

```bash
cargo-sort
```

### Linting Configuration

The project has **extensive Clippy lints** enabled in `Cargo.toml` under `[lints.clippy]` and `[lints.rust]`. All lints are set to "warn" or "deny" level. Notable rules:

- `unsafe_code = "deny"` - No unsafe code allowed
- `missing_docs = "warn"` - All public items should have documentation
- 150+ clippy lints enabled for code quality

**Always ensure `cargo clippy --all-targets -- -D warnings` passes with zero warnings before finalizing changes.**

## Code Patterns & Conventions

### This Project's Conventions

- **Error handling**: Use `thiserror` for custom error types. Return `Result<T, E>` from fallible functions.
- **Async functions**: Use `async fn` with Tokio runtime; all I/O should be async.
- **Configuration**: Environment variables loaded via `std::env` (use `.env` file in development).
- **Imports vs. Fully Qualified Paths**: Prefer imports over fully qualified paths (e.g., import `SomeModel` instead of using `crate::models::SomeModel` throughout the code). Only keep fully qualified paths if there would be a name collision. Never use `as` to rename imports to resolve name conflicts.

### General Rust Patterns

- Use `#[derive(Debug, Clone, PartialEq, Eq)]` liberally on data structs.
- Add `#[derive(serde::Serialize, serde::Deserialize)]` for types that cross API boundaries.
- Prefer structs over tuples for return types when >2 fields.
- Use newtypes (e.g. `struct UserId(String)`) for domain-specific IDs.
- Naming: `snake_case` for vars/functions, `CamelCase` for types, `SCREAMING_SNAKE_CASE` for constants.
- Comments: Use `///` doc comments for public API; use `//!` for module-level docs; prefer self-documenting code over excessive inline comments.
- Modules: Use `mod.rs` or single-file modules; organize by domain concepts (following hexagonal architecture).

## Testing & Validation

### Test Types

The project uses three levels of testing:

1. **Unit Tests**: Inline tests using `#[cfg(test)] mod tests { ... }` patterns with `#[tokio::test]` for async tests.
2. **Integration Tests**: Separate tests in the `tests/` directory for end-to-end scenarios.

### Test Guidelines

- Write **async unit tests** using `#[tokio::test]` for logic using `#[cfg(test)] mod tests { ... }` patterns.
- When adding tests, place them inline in the same file as the code being tested or in a separate `tests/` directory for integration tests.
- **Always** ensure `cargo test` passes before finalizing changes.
- Run `cargo clippy --all-targets -- -D warnings` to ensure no warnings.
- Run `cargo +nightly fmt --check` to ensure code is formatted correctly.
- Test async code properly: use `tokio::test` macro and handle futures correctly.

## Error Handling & User-Facing Output

- Use custom error types with `thiserror::Error` for domain errors.
- Implement `std::error::Error` for all error types.
- Use `Result<T, E>` return types for fallible operations.
- Log errors with `tracing::error!` for debugging; never use `panic!` in library code.
- In `main()`, handle errors by logging and returning `Result<(), Box<dyn std::error::Error>>`.
- Use `?` operator for error propagation.
- For HTTP handlers, convert errors to appropriate HTTP status codes with Axum's error handling.

### Error Type Design

When defining error enums with `thiserror`, avoid using `String` as the payload for error variants. Instead, always use concrete error types with the `#[from]` attribute to enable automatic error conversion. This approach provides better type safety, preserves error context, and enables proper error propagation through the `?` operator. If an appropriate concrete error type doesn't exist, add a new concrete error type to the relevant error module. If you're uncertain about where a concrete error should be defined, seek clarification before proceeding.

## Code Style & Formatting

### rustfmt Configuration

The project uses custom formatting rules in `rustfmt.toml`:

- **edition**: "2024"
- **max_width**: 80 characters
- **group_imports**: "One" - group imports together
- **imports_granularity**: "Crate" - one use statement per crate
- **Unstable features**: wrap_comments, comment_width, imports_granularity, group_imports - these require nightly Rust

**Important**: Always use `cargo +nightly fmt` to format code, as the project uses unstable rustfmt features that are only available in nightly.

Always run `cargo +nightly fmt` before committing code.

### Documentation Style

- Add module-level documentation with `//!` at the top of files.
- Document all public items (structs, functions, modules) with `///` comments.
- Include examples in documentation where helpful.
- The `missing_docs` lint is enabled, so all public items must be documented.

## Commit Message Conventions

This project uses semantic commit messages with the following format:

```
<type>: <description>
```

### Commit Types

- **chore**: Maintenance tasks, tooling changes, dependency updates
- **docs**: Documentation updates
- **feat**: New features or functionality
- **fix**: Bug fixes
- **refactor**: Code refactoring without changing functionality
- **style**: Code style/formatting changes
- **test**: Adding or updating tests

### Commit Message Rules

- Use lowercase for the entire commit message
- Start with one of the acceptable labels followed by a colon and space
- Keep the description concise and meaningful

### Examples

```
chore: update dependencies to latest versions
docs: add architecture diagram to readme
feat: implement user authentication
fix: resolve database connection timeout
refactor: simplify error handling logic
style: format code with rustfmt
test: add unit tests for pipeline stages
```

## When in Doubt

- Follow patterns from the existing code in `src/main.rs`.
- Follow patterns from well-maintained Rust crates (axum, mongodb, tokio, thiserror).
- Prioritize minimal, readable diffs — prefer small, focused changes.
- If a change affects public API or adds features, discuss in the issue first.
- Respect the extensive Clippy lint configuration - it's there for code quality.

## Summary

This repository follows strict Rust best practices with extensive linting enabled. When making changes:

1. Understand the existing code patterns first
2. Keep dependencies minimal
3. Ensure `cargo +nightly fmt` and `cargo clippy --all-targets -- -D warnings` pass
4. Ensure `cargo test` passes
5. Use thiserror for custom error types
6. Use async/await with Tokio for all I/O operations
7. Always handle errors gracefully
8. Document all public items
9. Use semantic commit messages (e.g., `feat: add new feature`, `fix: resolve bug`)

These instructions apply to all coding agent sessions, PR generation, and code suggestions in this repository.
