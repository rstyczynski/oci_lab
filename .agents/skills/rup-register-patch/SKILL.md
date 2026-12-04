---
name: rup-register-patch
description: Register a downstream RUP Strikes Back patch as an upstream proposal, classify its changes, and optionally submit a proposal-only PR from a fork when requested.
---

# Register a RUP Strikes Back patch

Run from the root of the downstream project. Read its `AGENTS.md` and applicable local RUP policy. Identify the proposed files, diff, or patch sections and record the submodule commit the proposal was developed against. Keep the downstream backlog, workflow, and method pin unchanged.

1. Read the upstream `CONTRIBUTING.md` from the methodology branch for this skill version at `https://github.com/rstyczynski/RUPStrikesBack/blob/release/2.5.0/CONTRIBUTING.md`. Follow any successor it identifies. Verify the designated upstream branch and use a separate local method checkout or worktree at its verified tip. An older copy of the downstream patch README may still link to a previous branch.
2. Register the shareable inputs under `proposals/<id>/files/` and record their source, originating method commit, intended behavior, and evidence in `proposals/<id>/README.md`. Reuse an existing record for the same submission. Preserve submitted files and keep analysis in the record. Use sanitized material for private inputs.
3. Identify each independently selectable change, classify its compatibility impact as MAJOR, MINOR, or PATCH under the guide, and record its dependencies and acceptance criterion. Check the release baseline and unreleased changes on the methodology branch before recommending a scope and provisional version. Record missing baseline information for the maintainer to resolve.
4. Report the proposal path, classifications, and decisions needed from the maintainer. Local registration is sufficient. When the contributor explicitly requests submission, use a topic branch in their fork based on the designated methodology branch. Verify the full PR diff contains only the approved shareable files under the single `proposals/<id>/` directory, then open a proposal-only PR against that methodology branch in `rstyczynski/RUPStrikesBack`.

Stop after local registration and analysis or the optional PR. Maintainers use `CONTRIBUTING.md` to approve scope, create a release branch, integrate changes, and approve a release tag.
