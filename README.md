# TV Time builder

MIT-licensed packaging for the Rust desktop app. The reusable workflow accepts full app and builder commit IDs. Each runner runs the locked tests with the tiny-skia backend and builds the app in release mode, packages its native architecture and uploads an archive for the release workflow. No publishing token is needed.

## Local packaging

With sibling app and builder checkouts, run these commands from this directory.

```sh
(cd ../app && ICED_TEST_BACKEND=tiny-skia cargo test --locked --workspace && cargo build --release --locked)
bash package.sh ../app dist
```

On Windows use Git Bash and 7-Zip. macOS builds embed `assets/TVTime.icns` and use ad hoc signatures for local testing. Distribution signing and notarization remain pending. Linux produces a tar archive. Archives include the MIT license, asset notices, app readme, revisions and Rust compiler details. Package only a clean checkout when distributing builds.

Run `actionlint` and `shellcheck *.sh` before committing. When changing the builder, update both references to its commit in the releases workflow.

## Installer builds

Run **Package released desktop binaries** with a published tag such as `v0.4.0`. It authenticates each archive against the tagged public key and checks the embedded source revision. Use the Linux-only option to retest a runtime change without rebuilding Windows or macOS.

- macOS arm64 uses a compressed DMG with a shortcut to Applications. Validate the mounted copy with codesign before publishing.
- Windows x64 uses Inno Setup 6. CI silently installs into a fresh user profile, compares the executable, checks the Start menu shortcut and uninstalls.
- Linux x86_64 uses a pinned AppImage type 2 runtime, a SquashFS filesystem and bundled X11 keyboard libraries. CI verifies extraction and checks that the app shows a window on a virtual display. Update the pinned digest after reviewing new runtime releases.

See the [release instructions](https://github.com/tv-time-app/tv-time-releases) for offline signing. OS-level signing and notarization are separate from TV Time's update signatures.

## Live upgrade check

After promoting the signed release to latest, dispatch **Verify live desktop updates** with the previous and latest stable tags. Each platform verifies both published archive signatures with the previous version's update key. It launches the older application with automatic installation enabled in an empty profile, waits for the replacement, compares the executable with the signed target and restarts it. This exercises the portable archive on Linux. Older AppImages through 0.7.1 require one manual replacement.

**Verify signed AppImage replacement** tests the new AppImage updater on Ubuntu. It builds the given revision as a local version 0.0.0, launches it against the stable feed and checks the downloaded image against the signed release before restarting it. The disposable build stays on the runner.
