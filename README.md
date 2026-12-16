# Airlume builder

MIT-licensed packaging for the Rust desktop app. The reusable workflow accepts full app and builder commit IDs. Each runner runs the locked tests with the tiny-skia backend and builds the app in release mode, packages its native architecture and uploads an archive for the release workflow. No publishing token is needed.

## Local packaging

With sibling app and builder checkouts, run these commands from this directory.

```sh
(cd ../app && ICED_TEST_BACKEND=tiny-skia cargo test --locked --workspace && cargo build --release --locked)
bash package.sh ../app dist
```

On Windows use Git Bash and 7-Zip. macOS builds embed `assets/Airlume.icns` and use ad hoc signatures for local testing. Distribution signing and notarization remain pending. Linux produces a tar archive. Archives include the MIT license, asset notices, app readme, revisions and Rust compiler details. Package only a clean checkout when distributing builds.

Run `actionlint` and `shellcheck *.sh` before committing. When changing the builder, update both references to its commit in the releases workflow.
