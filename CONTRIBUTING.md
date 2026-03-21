# Contributing

## Commit Messages

This repository uses the [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) format for all git commits.

Use the following structure:

```text
<type>(<scope>)!: <subject>

<body>

<footer>
```

Rules:

- `type` is required.
- `scope` is optional, but recommended when the change is limited to a package or module.
- `!` is optional and indicates a breaking change.
- `subject` must be short, imperative, and must not end with a period.
- `body` is optional and should explain why the change was made and how it was implemented.
- `footer` is optional and should be used for breaking-change details or issue references.

Supported `type` values:

- `feat`: a new feature
- `fix`: a bug fix
- `refactor`: a code change that neither fixes a bug nor adds a feature
- `perf`: a performance improvement
- `docs`: documentation-only changes
- `test`: tests only
- `build`: build system or dependency changes
- `ci`: CI configuration or scripts
- `chore`: maintenance work that does not fit the categories above

Scope guidance:

- Prefer the package name when the change is isolated to one package.
- Use a short top-level scope such as `workspace` for repository-wide changes.

Examples:

```text
feat(appletheia_monad): add Result ok/err conversion helpers
fix(appletheia_monad): align unwrap behavior with Rust-style semantics
docs(workspace): add conventional commit guidelines
refactor(appletheia_monad)!: redesign Result and Option APIs
```
