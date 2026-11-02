# orchard-test-app

A small iOS app. It tests the Buildkite pipeline that runs on the `orchard-test` queue.

The app has one screen with a label and a button. Each tap adds one to a counter. The UI test takes a screenshot before and after the tap. The build uploads the screenshots as artifacts. Open them to confirm that the app works.

## Expected screenshots

| Screenshot | Shows |
|---|---|
| `01-before-tap.png` | The label `Taps: 0` and the button **Tap me** |
| `02-after-tap.png` | The label `Taps: 1` and the button **Tap me** |

If a screenshot is missing, or it shows a different label, the build is not correct.

## Requirements

- Xcode 27.2, with the iOS 27.2 simulator runtime.
- [mise](https://mise.jdx.dev). It installs SwiftFormat and XcodeGen at the versions in `mise.lock`.

## Build and test

```sh
mise install
mise run lint
mise run test
```

`mise run test` builds the app and runs the unit tests and the UI test on the simulator `iPhone 17` with iOS 27.2. Set `SIMULATOR` and `IOS_VERSION` to use a different simulator. The script writes these files:

- `build/TestResults.xcresult`: the result bundle. Open it in Xcode.
- `build/screenshots/*.png`: the screenshots of the UI test.

The script exports the screenshots also when a test fails.

## Change the project

`project.yml` is the source of the Xcode project. After a change to it, or after you add or remove a file, run `mise run generate`. Commit `project.yml` and the generated `OrchardTestApp.xcodeproj` together.

## Pipeline

`buildkite-terraform` manages the Buildkite pipeline. Its first step uploads `.buildkite/pipeline.yml`. The pipeline has two steps, and they run at the same time:

| Step | Queue | Does |
|---|---|---|
| Lint | `linux-small`, a Buildkite hosted Linux agent | Requests a GitHub token from Buildkite, installs SwiftFormat with mise, then runs `mise run lint` (`swiftformat --lint`) |
| Build and test | `orchard-test`, a temporary macOS VM from the Orchard controller | Runs `scripts/test.sh`, then uploads the screenshots |

The Build and test step waits until the Orchard controller runs.

The Lint step needs a GitHub token, because mise verifies each download through the GitHub API. Buildkite gives the job a token that is valid for one hour. `.github/workflows/buildkite-token.yml` sets its permissions to `contents: read`. Buildkite reads only the permissions of that file. GitHub Actions runs its job only on a manual run, and the job does nothing.
