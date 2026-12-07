# Migration and acceptance

A release implementing this proposal must migrate or explicitly adopt root BUGS.md,
global stable IDs and reference-only legacy aliases together. Do not overwrite
project-local records or silently drop unresolved historical findings.

Verify that all distinct legacy records have global IDs and retained evidence;
old heading links resolve; duplicate IDs and stale next-ID markers are rejected;
two reports allocate distinct IDs; a bug-only sprint assigns an existing global
ID without a new PBI; one bug cannot have two active corrective owners; a defect
found after closure does not reopen the origin; root bug status and planned work
stay consistent; ordinary PBI promotion still requires recorded criteria and
Product Owner authority. Validate all links after rebasing source text.

Update installed adapters explicitly during adoption. Do not modify a pinned
submodule merely to prepare or apply a downstream override. Add no automatic
cloud execution, remote publication or acceptance claim to migration.
