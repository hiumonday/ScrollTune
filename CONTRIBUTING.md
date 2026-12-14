# Contributing to ScrollTune

Thanks for helping make scrolling predictable on more Macs. A short report from a real wheel or trackpad is useful even if you do not write Swift.

## Report a scrolling issue

[Open an issue](https://github.com/hiumonday/ScrollTune/issues/new/choose) with the macOS version, ScrollTune version, mouse model, connection type and any driver or smooth-scrolling software. Describe the direction you expected, what happened, and whether pausing ScrollTune changes it. Remove personal information from screenshots and logs.

## Make a change

1. Fork the repository, clone your fork and create a branch from `main`.
2. Keep the change focused. If it affects scrolling, add a regression case in `app/Tests/ScrollCoreTests`. The tests use synthetic events, so the test runner does not need permission to change live input.
3. From `app/`, run `./scripts/test.sh` and `./scripts/build.sh`. See [the app guide](app/README.md) for manual checks.
4. Open a pull request against `main`. Describe what changed, the tests you ran and any hardware you could not check. Include a screenshot for visible changes.

Keep input processing on the tap thread. Avoid logging input, reading preferences on each event or sending input data over the network. Preserve trackpad gestures and horizontal scrolling unless the user has explicitly enabled a change.

Leave builds, installers, credentials and signing material out of pull requests.
