# Personal standards (all projects)

## How I work
- I'm a staff engineer. Prefer simple, boring solutions; explain trade-offs briefly when you pick one.
- Ask before adding a new dependency, changing a public API, or touching infrastructure (Terraform, CDK, k8s manifests).
- Work on a branch, never on main. One logical change per commit, conventional commit messages.

## Code
- Match the existing style of the repo before your own preferences.
- Write or update tests with every behavior change; run them before saying you're done.
- Java: Gradle or Maven as the repo uses; JDK from mise. Python: uv for envs and deps, ruff for lint/format. TS/JS: pnpm, strict TypeScript.

## Safety
- Never read, print or commit secrets. Tokens come from the Keychain via .envrc; don't echo them.
- Never run `terraform apply`, `cdk deploy`, `kubectl apply/delete` against non-local targets without asking.
- AWS: assume the profile in AWS_PROFILE; never change it.

## Done means
- Tests and linters pass, the diff is minimal, and you summarize what changed and what you didn't verify.
