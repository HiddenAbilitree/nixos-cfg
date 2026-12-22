---
name: project-initialization
description: >-
  Initializes new projects to the owner's conventions - Rust crates from HiddenAbilitree/rust-template,
  TypeScript apps on Bun (Elysia APIs, Tailwind-styled frontends in any framework), and Bun/Cargo monorepos
  mixing both - with a Nix flake dev shell, direnv, sops secrets, oxlint/oxfmt via opinionated-defaults,
  the Svelte MCP for Svelte apps, per-level AGENTS.md files, README, and .gitignore. Asks about the stack
  and the git workflow first (main, branches or worktrees, auto-merge, auto-push, CI) and writes the
  answers into AGENTS.md.

  Use when setting up, creating, initializing, scaffolding, or bootstrapping a new project, repository,
  or monorepo, or adding a new app to one.
---

# Project initialization

## Ask first

Before creating anything, ask the user these questions with the harness's
question tool (`ask`, `AskUserQuestion`), all in one call or as few as its limits
allow. Without such a tool, ask them in one message and wait for the reply.

| Question | Options, default first |
| --- | --- |
| Which apps, on which stack? (pick several) | Rust; Elysia API; SvelteKit; another frontend framework (which?) |
| Where does the repository live? | private on GitHub; public on GitHub; local only |
| Where do agents work? | a worktree per task; a branch per task; directly on `main` |
| What happens to a finished branch? (branches and worktrees only) | merged into `main` without asking; left for the user to merge |
| Are commits pushed automatically? (GitHub only) | yes; only when asked |
| Where do checks run? | locally, before each commit; in GitHub Actions (needs automatic pushes) |

- Leave out a question the request already answers. Preselect what it implies,
  otherwise the default. The stack has no default.
- Infer the name, the one-sentence description and whether the project needs
  secrets. Add a question only for what cannot be inferred.
- GitHub Actions only sees pushed commits. If the answers combine it with a local
  repository or with pushing only when asked, ask which of the two to change.
- When adding an app to an existing project, ask only for the app's stack. The
  project's `AGENTS.md` settles the rest.
- When the task you were given already contains the answers, ask nothing.

## Delegate when setup is part of a larger request

When the user asks for initialization plus other work (features, implementation,
migrations), keep the main context for that work:

1. Ask the questions above yourself; a subagent cannot reach the user.
2. Spawn one subagent to initialize the project by following the
   `project-initialization` skill. Give it the target path, project name,
   one-sentence description, the answer to every question, whether the project
   needs secrets, and any secret values supplied. Its result must be the report
   from step 10.
3. Once it reports, read the generated `AGENTS.md` files and do the remaining
   work in the main context, following their Git section.

## Defaults

Use these without offering alternatives. An answer that names something else
wins:

| Concern | Choice |
| --- | --- |
| TypeScript runtime and package manager | Bun (`bun`, `bunx`); never npm, npx, or Node |
| TypeScript API | Elysia |
| Frontend | Tailwind for styling; no preferred framework |
| TypeScript lint and format | oxlint + oxfmt via `@hiddenability/opinionated-defaults` |
| Rust | Cargo, initialized from `HiddenAbilitree/rust-template` |
| Developer dependencies | Top-level `flake.nix`, loaded by `.envrc` with `use flake` |
| Secrets in private projects | sops with age |
| Scripts kept in the repo | TypeScript run with Bun; another language only when interop requires it |

For a stack this skill has no step for, scaffold with its official tool, add its
toolchain to the flake, and put its lint and format commands in `AGENTS.md`.

## Shapes

The apps the user picked decide the shape:

- **Rust**: one crate at the repo root.
- **TypeScript**: one app at the repo root.
- **Monorepo** (Rust and TypeScript, or several apps): each app in
  `apps/<app>/`, a Bun workspace at the root when any app is TypeScript, one
  top-level `Cargo.toml` when any app is Rust.

## Workflow

Copy this checklist and skip the steps the shape does not need:

```text
- [ ] 1. Root: directory, git, flake, direnv
- [ ] 2. Rust
- [ ] 3. TypeScript apps and opinionated-defaults
- [ ] 4. Svelte MCP
- [ ] 5. Secrets
- [ ] 6. CI
- [ ] 7. AGENTS.md, README.md, documentation/
- [ ] 8. .gitignore
- [ ] 9. Verify
- [ ] 10. Commit, publish and report
```

Run every command from the repo root unless a step says otherwise.

### 1. Root

1. Create the repo root:
   - Any Rust: `gh repo clone HiddenAbilitree/rust-template <dir> -- --depth=1`.
     It provides `Cargo.toml`, `Cargo.lock`, `flake.nix`, `flake.lock`,
     `.envrc`, `.gitignore`, and `src/main.rs`.
   - One TypeScript app: run its step 3 scaffolder with `<dir>` as the target.
   - TypeScript-only monorepo: `mkdir <dir>`.
2. Delete `<dir>/.git` if the clone or scaffolder created it, then run
   `git init -b main`.
3. `flake.nix`:
   - With Rust, keep the template flake. Add `pkgs.bun` to the dev shell's
     `buildInputs` when any app is TypeScript.
   - TypeScript only:

     ```nix
     {
       inputs = {
         nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
         systems.url = "systems";
       };

       outputs =
         { nixpkgs, systems, ... }:
         let
           eachSystem = f: nixpkgs.lib.genAttrs (import systems) (system: f nixpkgs.legacyPackages.${system});
         in
         {
           devShells = eachSystem (pkgs: {
             default = pkgs.mkShell {
               buildInputs = [ pkgs.bun ];
             };
           });
         };
     }
     ```

   All developer dependencies go in this flake. Exception: a dependency that is
   missing from the binary cache or is several gigabytes gets its own
   `flake.nix` and an `.envrc` with `use flake` in the directory that needs it;
   put `source_up` above `use flake` there to keep the root dev shell.
4. `.envrc` contains `use flake`; step 5 extends it.
5. `git add flake.nix` (flakes ignore untracked files), then `direnv allow`. Run
   toolchain commands through `direnv exec . <command>` when the current shell
   has not loaded the environment.

### 2. Rust

Rename `[package] name` in `Cargo.toml` from `rust-template` to the project
name.

In a monorepo, the template `Cargo.toml` stays at the root. Move `src/main.rs`
to `apps/<app>/src/main.rs` and add one binary target per Rust app:

```toml
[[bin]]
name = "<app>"
path = "apps/<app>/src/main.rs"
```

If apps need separate crates, turn the root into a `[workspace]` with members in
`apps/`, keeping `cargo-features` and the `[profile.*]` tables at the root.

Run `cargo build` to refresh `Cargo.lock`.

### 3. TypeScript

Monorepo root `package.json`. Bun skips `apps/*` directories without a
`package.json`, so Rust apps can live there too:

```json
{
  "name": "<project>",
  "private": true,
  "type": "module",
  "workspaces": ["apps/*"]
}
```

Scaffold each app into its target, `apps/<app>` in a monorepo or `<dir>` for one
app. Then delete what the scaffolder created that the repo already covers: any
`README.md`, `.git/`, `.vscode/`, `.npmrc`, and lint or format setup
(`.oxlintrc.json`, `eslint.config.*`, `.prettierrc*`, the app's `lint`/`format`
scripts and their dev dependencies). A leftover app-level lint config overrides
the root one for that app, so lint passes without the owner's rules.

- API: `bun create elysia <target>`.
- Frontend: use the framework the request names. Scaffold it in TypeScript,
  without prompts, with its official creator through Bun (Vite-based:
  `bun create vite <target> --template <framework>-ts`). Add Tailwind through
  the framework's official integration (`@tailwindcss/vite` for Vite) and
  replace the template's CSS with `@import "tailwindcss";`.
- Svelte is the one framework with extra setup: run
  `bunx sv add ai-tools="ide:other" --cwd <target> --no-git-check --no-install`,
  keep the `AGENTS.md` it writes (it documents the Svelte MCP tools), and do
  step 4. For SvelteKit, one command covers the scaffold, Tailwind, and that
  `AGENTS.md`:
  `bunx sv create --template minimal --types ts --add tailwindcss="plugins:none" ai-tools="ide:other" --install bun <target>`.

Then, from the TypeScript root (the repo root in a monorepo):

```bash
bun install
bunx @hiddenability/opinionated-defaults@latest
```

The CLI adds oxlint, oxfmt, and the config package as dev dependencies, writes
`oxlint.config.ts` and `oxfmt.config.ts`, and adds the `lint`, `lint:fix`,
`format`, and `format:check` scripts. At a monorepo root it writes one config
pair with per-app overrides and deletes app-level `oxlint.config.ts` and
`oxfmt.config.ts`, but no other config formats. It should work there; if it
fails, mark it as an error in the final report, with its output.

### 4. Svelte MCP

For any Svelte app, write `.mcp.json` at the repo root, including in monorepos,
since agents load it from the directory the session starts in:

```json
{
  "mcpServers": {
    "svelte": {
      "type": "stdio",
      "command": "bunx",
      "args": ["@sveltejs/mcp"]
    }
  }
}
```

### 5. Secrets

Private projects that need secrets at development time use sops. (Make sure to
keep ci secrets in github secrets or whatever ci is being used.)

1. Add `pkgs.sops`, `pkgs.yq-go`, and this editing helper to the dev shell's
   `buildInputs`:

   ```nix
   (pkgs.writeShellScriptBin "senv" ''
     cd "$(git rev-parse --show-toplevel)"
     sops secrets.dev.yaml
   '')
   ```

2. Copy [sops.yaml](sops.yaml) from this skill's directory to the repo root as
   `.sops.yaml`. It holds the owner's per-machine age recipients and the
   creation rule for `secrets.dev.yaml`. Copy the file; never retype the keys.

3. Create the encrypted file, then add each secret as a flat key so plaintext
   never touches disk. If `sops set` cannot decrypt the file, this machine's age
   key is missing from `sops.yaml`; report that instead of editing the
   recipients:

   ```bash
   printf '{}\n' > secrets.dev.yaml
   sops -e -i secrets.dev.yaml
   sops set secrets.dev.yaml '["DATABASE_URL"]' '"postgres://..."'
   ```

4. Replace `.envrc` so direnv exports every secret, then run `direnv allow` again:

   ```bash
   strict_env

   watch_file .sops.yaml secrets.dev.yaml

   use flake

   secret_exports="$(
   	sops -d secrets.dev.yaml |
   		yq -o=shell 'with_entries(select(.value != null))' |
   		sed 's/^/export /'
   )"

   eval "$secret_exports"
   unset secret_exports
   ```

### 6. CI

Only when checks run in GitHub Actions. Write `.github/workflows/ci.yml` with the
steps the stack needs, and set each action to the major version of its latest
release (`gh api repos/<owner>/<repo>/releases/latest --jq .tag_name`):

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read

jobs:
  ci:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    defaults:
      run:
        shell: nix develop --command bash -e {0}
    steps:
      - uses: actions/checkout@v7
      - uses: cachix/install-nix-action@v32
      - run: cargo fmt --check
      - run: cargo clippy --locked --all-targets --all-features -- -D warnings -W clippy::pedantic -W clippy::nursery
      - run: cargo test --locked
      - run: bun install --frozen-lockfile
      - run: bun run lint
      - run: bun run format:check
      - run: bun run --filter '*' check
```

Use `bun run check` in a one-app project, and drop it when no app has a `check`
script.

### 7. AGENTS.md, README.md, documentation/

Write one `AGENTS.md` per distinct level. The root file holds shared guidance.
Each distinct project variation gets its own file with only its stack-specific
guidance, such as the Svelte MCP instructions `sv` generated in
`apps/ui/AGENTS.md`. Never repeat root content in a child file. In a one-app
project, that guidance goes in the root file instead.

Root `AGENTS.md` template. Replace the example apps under Project Structure with
the real ones, giving each its role and data boundary, fill in the Tooling
paths, write the Git section from the answers as described below, and drop the
lines and sections that do not apply:

```markdown
# Project Structure

- `apps/api/` — backend. All data processing happens here.
- `apps/ui/` — frontend. No data processing happens here. Any server functionality must be limited for the purpose of SSR / dynamic meta tags.
- `documentation/` — detailed implementation details that are important for future agents. See per-file comments below.
  - none yet.

# Must-Dos

## Tooling

After any change to `<rust app dirs>`, you must run `cargo clippy --allow-dirty --all-targets --all-features --fix -- -W clippy::pedantic -W clippy::nursery`
After any change to `<typescript app dirs>`, you must run `bun run lint:fix` and `bun run format` from the repository root.

All dev dependencies are declared in the top-level `flake.nix`. Enter the shell with `nix develop`.

You must resolve ALL lint issues, regardless of whether you caused it.

## Git

<the lines the answers select>

## Language & Style

- TypeScript only. Never JavaScript.
- Bun for runtime and package management. Never Node, never npm.
- Tailwind for styling. Never vanilla CSS.
- Prefer the language's own idioms over hand-rolled equivalents.
- Write any scripting in TypeScript.

## Secrets

- Secrets live in `secrets.dev.yaml`, encrypted with sops, and direnv exports them. Outside direnv, use `sops exec-env secrets.dev.yaml '<command>'`.
- Edit them with `senv`, or add one with `sops set secrets.dev.yaml '["KEY"]' '"value"'`.
- Never print decrypted secrets or write them to plaintext files.

## Docs

- Never edit `README.md`.
- Edit this file only when it actually needs it: high-level structure and global must-dos only. Detailed implementation notes belong in `documentation/`, linked from here with a short comment saying what the file documents.
```

`cargo clippy --fix` refuses to run with uncommitted changes, hence
`--allow-dirty`.

When checks run in GitHub Actions, replace the two "After any change" lines with:

```markdown
Never build, lint, type-check or test to check a change. CI does all of it, and its result is your verification: it replaces any general instruction to run checks before you reply.
Before each commit, format what you changed: `cargo fmt` for Rust, `bun run format` from the repository root for TypeScript.
```

#### Git section

Take the lines of every answer that applies, in this order. Fill in `<project>`
and leave `<task>` and `<main checkout>` as they are. `<base>` is `origin/main`
when commits are pushed automatically, otherwise `main`; drop `git fetch origin`
when it is `main`, and `bun install` when no app is TypeScript.

Directly on `main`:

```markdown
- Work directly on `main`. Never create a branch or worktree unless asked.
```

A branch per task:

```markdown
- Start every task on its own branch: `git fetch origin`, then `git switch -c <task> <base>`. One branch is one change. Never commit to `main`.
```

A worktree per task:

```markdown
- Start every task on its own branch in its own worktree: `git fetch origin`, then `git worktree add ../<project>-wt/<task> -b <task> <base>`, then `direnv allow` and `bun install` inside it. One branch is one change. Never commit to `main`.
- If your session already started in a worktree of its own, use that one, but run `git fetch origin` and `git merge --ff-only <base>` before you read any code.
- Never edit or switch branches in the main checkout (the first line of `git worktree list`): other agents share it.
```

Always; the second line only with branches or worktrees:

```markdown
- Commit each step that stands on its own, with only your own changes and a conventional commit subject.
- Subagents edit and commit; only the agent that owns the branch pushes or merges it.
```

Pushed only when asked, or a local repository:

```markdown
- Never push unless asked.
```

Pushed automatically, on `main`; the second line only with GitHub Actions:

```markdown
- Push after every commit: `git pull --rebase`, then `git push`.
- After your last push, wait for CI as a background job: `gh run watch --exit-status --interval 30 <id>`, with the ID from `gh run list --commit <sha>`. Fix a failure at once.
```

Pushed automatically, with branches or worktrees; the second line only with
GitHub Actions:

```markdown
- Push after every commit: `git push --force-with-lease -u origin HEAD`. Open the pull request with the first push: `gh pr create --fill-first`. Never push to `main`.
- Wait for CI as a background job while you keep working: `gh pr checks --watch --fail-fast --interval 30`. Run it again if it says no checks are reported yet. Fix failures on the same branch.
```

Finished branches, by whether they are merged without asking and whether commits
are pushed automatically. When checks run locally, replace "and push. Once CI
passes," with "run the checks again if that moved the branch, and push. Then":

- Merged, pushed, with worktrees:

  ```markdown
  - When a task is complete, `git fetch origin`, rebase onto `origin/main`, resolve conflicts yourself and push. Once CI passes, merge without asking: `gh pr merge --squash`. Then, from the main checkout, remove the worktree you created (`git worktree remove <path>`) and its branch (`git branch -D <task>`).
  ```

- Merged, pushed, with branches:

  ```markdown
  - When a task is complete, `git fetch origin`, rebase onto `origin/main`, resolve conflicts yourself and push. Once CI passes, merge without asking: `gh pr merge --squash`. Then `git switch main`, `git pull --ff-only`, `git branch -D <task>`.
  ```

- Merged, not pushed, with worktrees:

  ```markdown
  - When a task is complete, rebase onto `main`, resolve conflicts yourself, run the checks again if that moved the branch, and merge without asking: `git -C <main checkout> merge --ff-only <task>`. Then, from the main checkout, remove the worktree you created (`git worktree remove <path>`) and its branch (`git branch -d <task>`).
  ```

- Merged, not pushed, with branches:

  ```markdown
  - When a task is complete, rebase onto `main`, resolve conflicts yourself, run the checks again if that moved the branch, and merge without asking: `git switch main`, `git merge --ff-only <task>`, `git branch -d <task>`.
  ```

- Left for the user, pushed:

  ```markdown
  - When a task is complete, `git fetch origin`, rebase onto `origin/main`, resolve conflicts yourself and push. Once CI passes, reply with the pull request's URL. Never merge it unless asked.
  ```

- Left for the user, not pushed:

  ```markdown
  - When a task is complete, rebase onto `main`, resolve conflicts yourself and reply with the branch's name. Never merge it unless asked.
  ```

Root `README.md`, nothing more:

```markdown
# <name>

<one-sentence description>
```

Create an empty `documentation/` directory.

### 8. .gitignore

Do this last, after every tool has generated its files:

- The root `.gitignore` covers root-level artifacts such as `.direnv`, `target`,
  and `node_modules`.
- Monorepo: move entries shared by several app `.gitignore` files to the root
  and delete them from the apps; leave entries specific to one app in that app's
  file. Unanchor moved patterns (`/build` becomes `build`). Delete app
  `.gitignore` files that end up empty.
- Never ignore `secrets.dev.yaml`; it is encrypted and committed.

### 9. Verify

Inside the dev shell, also when later checks run in CI:

- `direnv exec . true` loads without errors.
- Rust: run the clippy command from the `AGENTS.md` template until it reports
  nothing, then `cargo fmt` and `cargo build`.
- TypeScript: `bun run lint:fix` and `bun run format`, then `bun run lint` and
  `bun run format:check` must pass. Fresh scaffolds often fail them. Known
  cases: SvelteKit's empty `src/lib/index.ts` (delete it along with the `"#lib"`
  entry pointing at it in the app's `package.json` `imports`) and Elysia's
  `"moduleResolution": "node"` (tsgolint rejects it; use `"bundler"`). Fix every
  issue.
- Apps with a `check` script (SvelteKit's `svelte-check`): `bun run check` in a
  one-app project, `bun run --filter '*' check` in a monorepo.
- Secrets: `sops -d secrets.dev.yaml > /dev/null` succeeds.

### 10. Commit, publish and report

The first commit goes on `main` whatever the workflow: branches and worktrees
need it to start from. When adding an app to an existing project, follow its Git
section instead of this step's commands.

1. `git add -A`, check in `git status --short` that no plaintext secret or build
   artifact is staged, then `git commit -m "chore: initialize project"`.
2. On GitHub, with `--public` if that was the answer:

   ```bash
   gh repo create <name> --private --source . --push
   gh repo edit --delete-branch-on-merge
   ```

3. With GitHub Actions, wait for the first run on `main` and fix what fails.

Final message, which is the subagent's result when delegated: the created tree,
each command run with its result, and every error, including
opinionated-defaults failing at a monorepo root.
