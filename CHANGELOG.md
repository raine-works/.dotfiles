# Changelog

Changes worth noting go under `## Unreleased`; the release pull request turns that heading into the version it
releases.

## Unreleased

- Containers run on [Kiri](https://runkiri.com) instead of Docker Engine (Linux) and Colima (macOS). Servers get
  Kiri's engine alone with Docker's CLI, Compose and buildx; desktops get the full Kiri. Machines set up before keep
  their old engine and its data: docker switches to the `kiri` context, Colima stops starting at login, and the
  installer prints the commands to remove the rest.

## 1.0.0

The first versioned release: `version.json` carries the version, and each release is a `v<version>` tag with a
GitHub release.
