# Automated Publishing Guide

This repository uses GitHub Actions ([`.github/workflows/publish.yml`](.github/workflows/publish.yml)) to automatically:
1. Check formatting (`dart format`), run `flutter analyze`, and run `flutter test`.
2. **Auto-bump the version** on every push or PR merge to `main` (updates `pubspec.yaml`, `CHANGELOG.md`, `README.md`, and `INSTALLING.md`).
3. Create and push a `vX.Y.Z` tag.
4. **Publish automatically to [pub.dev](https://pub.dev/packages/equation_painter)** using OIDC.

## Credentials Needed

You only need **1 GitHub Secret** and **1 pub.dev toggle** (no pub.dev API token needed):

### 1. pub.dev Admin Setting (No Secret Required)
1. Open [https://pub.dev/packages/equation_painter/admin](https://pub.dev/packages/equation_painter/admin) as the package owner.
2. Under **Automated publishing**, check **Enable publishing from GitHub Actions**.
3. Set:
   - **Repository:** `junayedahamed/equation_painter`
   - **Tag pattern:** `v{{version}}`
   - **Environment:** *(leave empty)*
4. Save.

### 2. GitHub Secret: `RELEASE_TOKEN`
GitHub's default `GITHUB_TOKEN` will not trigger the `publish` workflow when it pushes a new tag, so create a Personal Access Token:
1. Go to GitHub → **Settings → Developer settings → Personal access tokens → Fine-grained tokens** (or Tokens classic).
2. Create a token with access to `junayedahamed/equation_painter` and **Contents: Read and write** permission (classic: `repo`).
3. Go to your repo → **Settings → Secrets and variables → Actions → New repository secret**.
4. Name: `RELEASE_TOKEN`
5. Value: paste the token and save.

## How Version Bumping Works

Every push or merge to `main` automatically bumps the version based on the commit message:
- **Patch bump (default):** `0.2.1` → `0.2.2` (any normal commit message)
- **Minor bump:** include `[minor]` in the commit message (`0.2.1` → `0.3.0`)
- **Major bump:** include `[major]` in the commit message (`0.2.1` → `1.0.0`)
- **Skip release:** include `[skip ci]` in the commit message (runs nothing)

> **Tip:** The bot commits the version bump back to `main` with `[skip ci]` so it never loops.
