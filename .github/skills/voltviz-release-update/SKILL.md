---
name: voltviz-release-update
description: Update the VoltViz add-on to the latest upstream release, including version bump, changelog, e2e test, and PR creation. Use when releasing new VoltViz versions.
argument-hint: 'Optional: specific target version. If omitted, uses the newest GitHub release of sanderdw/voltviz.'
user-invocable: true
disable-model-invocation: false
---

# VoltViz Release Update

## What This Skill Produces
A complete VoltViz add-on release, including:
- Updated app version in `voltviz/config.json`
- New release entry in `voltviz/CHANGELOG.md` with upstream changes
- New git branch `voltviz-{version}` based on `origin/main`
- Passing e2e test against the new upstream image
- When publishing (see step 7): committed changes and a pull request to `main` with changelog summary

## When to Use
Use this skill when:
- A new VoltViz version is released upstream
- You want to bring the add-on in sync with upstream
- You need consistent version tracking across config, changelog, and CI/CD

## Inputs
Provide:
- Optional: Target upstream version (example: `0.18.0`). If omitted, uses the newest GitHub release of `sanderdw/voltviz`.

## Procedure

### 1. Discover Current and Target Versions
   - Read `voltviz/config.json` to find current add-on version (it mirrors the upstream version).
   - The target version is upstream's newest GitHub release (or the user-provided version). Do **not** take the highest branch or image tag: a version branch and its `-rc` images exist before the release. Do not compare with the `latest` image either: every push to upstream's `main` moves it.
     ```bash
     gh release view -R sanderdw/voltviz --json tagName,publishedAt   # v{VERSION}
     gh run list -R sanderdw/voltviz --branch main -L 3               # is a release being published?
     ```
     When the newest release is the current add-on version, but a run on `main` is queued or in progress and `package.json` there has a newer version, that release is on its way: wait for the run (about 15 minutes) and look again.
   - The add-on builds on `ghcr.io/sanderdw/voltviz:{VERSION}-ha` (see `voltviz/Dockerfile`), not on `{VERSION}`. Verify that this tag is published for `linux/amd64` and `linux/arm64` (ignore `unknown/unknown` attestation entries):
     ```bash
     IMAGE=sanderdw/voltviz
     TOKEN=$(curl -s "https://ghcr.io/token?scope=repository:${IMAGE}:pull" | jq -r .token)
     curl -s -H "Authorization: Bearer ${TOKEN}" \
       -H 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json' \
       "https://ghcr.io/v2/${IMAGE}/manifests/${VERSION}-ha" | jq -r '.manifests[].platform | "\(.os)/\(.architecture)"'
     ```
   - Compare to confirm a version bump is needed.

### 2. Fetch Upstream Changelog
   - Read the upstream CHANGELOG.md at https://github.com/sanderdw/voltviz/blob/main/CHANGELOG.md
   - Extract the entries for **every** upstream version after the current add-on version up to and including the target. Upstream may have versions the add-on skipped (e.g. `0.21.2` and `0.21.3` were folded into add-on `0.22.0`); their changes belong in this release's entry.
   - Upstream's GitHub releases copy their notes from CHANGELOG.md, which stays the source of truth.

### 3. Create the Release Branch
   - Branch from the latest `main` **before** editing anything, so the release never picks up unrelated local work:
     ```
     git status --porcelain   # must be empty; if not, stop and ask the user
     git fetch origin
     git switch --no-track -c voltviz-{VERSION} origin/main
     ```
   - The name matches the `voltviz-*.*.*` trigger in `.github/workflows/voltviz.yml` so the workflow runs on push.

### 4. Update Configuration Files
   - Update `voltviz/config.json`: set `version` to the target version.
   - Update `voltviz/CHANGELOG.md`: prepend a new entry at the top with:
     - Version heading: `## [VERSION] - YYYY-MM-DD` (use today's date — the date the add-on is released — not the upstream release date)
     - The same section headings upstream uses for those versions (`### Added`, `### Changed`, `### Fixed`, `### Known limitations`, …), in upstream order, omitting empty sections
     - When consolidating several upstream versions, merge their bullets under a single set of headings
     - Keep existing format and style
     - When the changelog starts with an `## [Unreleased]` section (app changes made here since the last release), move its bullets into the new entry, keeping any `**Breaking:**` bullet first, and remove the section
   - Leave `.github/workflows/voltviz.yml` alone: the base image follows the `config.json` version (see `AGENTS.md`), so the image check in step 1 is what keeps the build working.

### 5. Validate
   - `voltviz/config.json` version and the changelog heading both show the target version.
   - `git status --short` lists only the two files above.

### 6. Test in the e2e VM
The test builds the add-on from the working tree, so it runs the new upstream image with Music Assistant:
```
./e2e/haos.mjs up
./e2e/haos.mjs test e2e/tests/voltviz.test.mjs
```
   - Then follow "Before a release" under End-to-end tests in `AGENTS.md`.

### 7. Commit, Push and Open Pull Request
Write the forum post `announcements/voltviz/{VERSION}.md` when users notice this release, as
"Release announcements" in `AGENTS.md` describes, and check it with
`node announcements/announce.mjs --dry-run "VoltViz"`. Say in the PR body whether the merge posts it.
When there are new visualizers, add one image with all of them and their names, made from upstream's
`src/images/previews/{id}.jpg` at the release tag. Look at the image before you use it: some previews
have a grey strip at the top, which must be cropped off.

Only publish when the user asked for a release or PR in this request (invoking this skill by name counts). If they only asked to check or prepare the update, stop after step 6 and summarize the diff and the test results.
   - Stage changes: `git add voltviz/config.json voltviz/CHANGELOG.md`, and the announcement if there is one
   - Commit with message (subject example: `chore: update voltviz to 0.22.2`):
     ```
     chore: update voltviz to {VERSION}

     - Update add-on version from {OLD} to {NEW}
     - Add CHANGELOG entry for {VERSION} release
     - [List key upstream changes]

     Upstream changelog: https://github.com/sanderdw/voltviz/blob/main/CHANGELOG.md
     ```
   - Push to remote: `git push -u origin voltviz-{VERSION}`
   - Create PR to `main` with title: `chore: update voltviz to {VERSION}`
   - PR body should include:
     - Summary of upstream changes
     - Added features / visualizers, changes, and fixes (matching the changelog sections)
     - Link to upstream changelog

## Decision Points
- If upstream CHANGELOG contains duplicates or formatting issues: clean and consolidate.
- If the upstream CHANGELOG has no entry for the target version: stop and ask the user for release notes rather than inventing them.
- If the `{VERSION}-ha` image is not published for `linux/amd64` or `linux/arm64`: stop and tell the user; do not bump to it.
- If the newest release equals the current add-on version and no newer one is being published: stop and tell the user there is nothing to release.

## Completion Criteria
- `voltviz/config.json` version matches target version.
- `voltviz/CHANGELOG.md` has new top entry with the target version, today's date, and the upstream changes for every version since the last add-on release.
- `ghcr.io/sanderdw/voltviz:{VERSION}-ha` exists for `linux/amd64` and `linux/arm64`.
- Branch `voltviz-{VERSION}` created from `origin/main`.
- `e2e/tests/voltviz.test.mjs` passes, or the user agreed to publish without it.
- If published: the files (config, changelog, and the announcement if there is one) committed together in one atomic commit with subject `chore: update voltviz to {VERSION}`, branch pushed, and PR opened to `main` with descriptive body linking upstream changes.

## Example Prompt
```
Update voltviz to the latest upstream release.
Use the upstream CHANGELOG as the base and create a PR.
```
