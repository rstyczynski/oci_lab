# RUP Strikes Back Bootstrap Prompt

Use this prompt to set up RUP Strikes Back for a new or existing project. It creates a generic process portfolio only; it does not infer, plan, or build a product.

```text
Work on this directory as the project’s main goal. Establish RUP Strikes Back as a controlled local development method.

First, confirm that the project directory is a Git repository; if it is not, initialize it and use `main` as the default branch. If a local wrapper already exists at `RUPStrikesBack.patch/`, inspect it, including this operator prompt and its `bootstrap/` package, before adding or inspecting the submodule. Do not obtain the wrapper or method from another project's checkout.

If RUPStrikesBack is not already present, add https://github.com/rstyczynski/RUPStrikesBack.git as the RUPStrikesBack Git submodule, tracking branch feature/version-2.1-patch-bootstrap. If it is already present, inspect its configured tracking branch and pinned revision. If it does not track feature/version-2.1-patch-bootstrap or its pinned revision lacks the required bootstrap package, stop and report the mismatch; do not switch branches, update the submodule remotely, or change its revision unless the Product Owner explicitly requests a method update. Register the submodule and branch in `.gitmodules`.

If the project-local `RUPStrikesBack.patch/` is absent, copy the complete `RUPStrikesBack/RUPStrikesBack.patch/` directory from that pinned submodule into the project root, including hidden files and directories. Then inspect the local wrapper, this operator prompt, the full local policy, and the `bootstrap/` package. If a local wrapper already exists, preserve it; do not replace or merge it silently with the bundled package. Report missing required files or conflicts and wait for Product Owner direction. Use the submodule's formats, rules, and procedures together with the local patch package; do not invent replacements.

Install the project-local adoption layer by overlaying the complete contents of `RUPStrikesBack.patch/bootstrap/` onto the project root, including hidden directories such as `.agents/`. The bootstrap package supplies the root compatibility `RUP_patch.md`, `AGENTS.md`, generic portfolio artifacts including an unconfigured `docs/test-profile.md`, and the Codex skill adapters. Keep `RUPStrikesBack.patch/BOOTSTRAP_PROMPT.md` in the local wrapper; do not copy it into the project root. Retain `RUPStrikesBack.patch/RUP_patch.md` as the full, active local policy.

For an existing project, do not overwrite a non-bootstrap artifact silently. Report each conflict and wait for Product Owner direction. Register the submodule in `.gitmodules`.

Do not copy RUPStrikesBack’s AGENTS.md, HUMANS.md, RUP_patch.md, or Claude command files into the project root. The submodule remains the generic method source; the local adoption layer records only project-specific integration and refinements.

Before completing bootstrap, inspect the `origin` remote and the Product Owner's publication instructions. If the Product Owner requests a local-only repository or prohibits publication, do not create a remote repository, add an origin, or push. Preserve any existing origin URL without using it. Otherwise, if `origin` already exists, preserve its URL and do not force-push. If it does not exist, create a private repository on GitHub.com, named after the project directory, under the authenticated GitHub account, and configure it as `origin`. GitHub.com is the default origin service; use another service only when the Product Owner specifies it. Reading the public method repository to install the submodule does not publish project content.

The copied root artifacts are a generic bootstrap portfolio, not a product definition or active delivery commitment. The test-profile template's pending fields are a planning aid, not evidence that a project's code-bearing quality gates are configured. Sprint 0 is preselected with `Status: Progress`, but do not run the RUP manager yet. Do not invent a product vision, product backlog items, requirements, architecture, progress board, or other project artifacts.

After bootstrap setup, stage only the method, local wrapper, and generic-bootstrap artifacts, and create one semantic bootstrap commit. For local-only bootstrap, stop publication here: no remote repository creation and no push. Otherwise, push the current branch to `origin` without force. If required GitHub authentication, repository creation, or the push cannot be completed, stop and report the exact condition requiring Product Owner action.

Report the files created or preserved and the repository and origin status. Then wait for the Product Owner to provide product intent and explicitly request execution of Sprint 0. Sprint 0, Sprint 1, and Sprint 2 will progressively tailor the generic roadmap, plan, and backlog to the actual project; generic work is a proposed default, not mandatory ceremony.
```
