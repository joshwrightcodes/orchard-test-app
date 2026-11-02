# orchard-test-app

A small iOS app. It tests the Buildkite pipeline that runs on the `orchard-test` queue.

The app has one screen with a label and a button. Each tap adds one to a counter. The UI test takes a screenshot before and after the tap. The build uploads the screenshots as artifacts. Open them to confirm the app works.
