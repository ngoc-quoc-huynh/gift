# Contributing

Thank you for your interest in contributing to this project! We welcome community contributions to help improve the
apps.

## General Guidelines

1. **Read the [code of conduct](CODE_OF_CONDUCT.md).**
2. **Search existing discussions** before creating a new one.
3. **Be respectful and constructive** in all communications.

## Creating a Pull Request

Before creating a pull request, please follow these steps:

1. **Fork the repository**: Create your own fork and clone it to your local machine.
2. **Create your branch**: Start your new branch from `main` (e.g., `git checkout -b feature/your-feature`).
3. **Install the tools**: Install Flutter and JDK 21 (see `mise.toml`), then run `flutter pub get` in each app you
   change.
4. **Add tests**: If you’ve fixed a bug or added new functionality, please include tests.
5. **Format, analyze, and test**: In each app you change, run `make style` and `make test`. For NFC or HCE changes,
   check both `gift_box` and `gift_keys`.
6. **Create the pull request**: Submit your PR and include a detailed description of the changes made. State whether you
   tested NFC or HCE on a physical device, because unit tests do not cover hardware behavior.
7. **Verify status checks**: Ensure all status checks are passing before finalizing your PR.

## Commit messages

Write one short line in [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) form,
for commits and pull request titles: `type: summary` or `type(scope): summary`, with an imperative summary.
Scope by app (`gift_box`, `gift_keys`) or concern when useful; use `chore(deps)` for routine upgrades.

Allowed types: `feat`, `fix`, `docs`, `chore`, `ci`, `test`, `refactor`, `perf`, `build`, `style`, and `revert`.

Usually that line is all. Add a body only when the why is not obvious, in 1–2 sentences; never list the changes,
since the diff shows them. Mark breaking changes with `!` and a `BREAKING CHANGE:` footer explaining the migration.

## Discussions

Include `[gift_box]` or `[gift_keys]` in the title to indicate which app is affected.

- **Report a bug** with the [bug template](.github/DISCUSSION_TEMPLATE/report-a-bug.yml).
- **Request help** with the [help template](.github/DISCUSSION_TEMPLATE/request-help.yml).
- **Suggest an idea** with the [idea template](.github/DISCUSSION_TEMPLATE/suggest-an-idea.yml).

## License

By contributing to this project, you agree that your contributions will be licensed under
the [BSD-3-Clause License](LICENSE).
