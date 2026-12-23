# Mobile application

## Stack

Swift for iOS and Kotlin for Android when the application should feel native on each. A shared Rust core under both when there is real logic to share. A web application when the browser can do the job; see [web-app.md](web-app.md).

## Shape

- **Core.** Rules and data, independent of the interface framework, tested on a development machine without a device.
- **State.** One direction: state produces the screen, events produce new state.
- **Storage.** Local first. The application is useful without a connection and synchronizes when there is one.
- **Interface.** Platform components and platform navigation. Follows [interface.md](../interface.md#graphical-interfaces).

## First slice

One screen with real data that survives a restart, running on a real device from a signed build delivered through the test channel of the platform.

## Hard parts

- **Lifecycle.** The system suspends and kills the application at any moment. State is saved continuously and restored exactly.
- **Offline and sync.** Decide the conflict rule early. Every request can fail, repeat or arrive late.
- **Battery and data.** No background work the user did not ask for. No polling.
- **Screen sizes and settings.** Small phones, tablets, rotation, large text, dark mode, right to left.
- **Permissions.** Asked at the moment of need, with the feature still usable when refused.
- **Start time.** The first frame is fast and shows real content, not a spinner.
- **Review and release.** Store rules, privacy declarations and signing take time. Set up the pipeline with the first slice.

## Tests

The core is tested off device. Interface tests cover the main flows on the smallest and largest supported screens. Every release is used by hand on real devices, including an old one.

## Finished when

- Cold start to content in under a second on a three year old device.
- Fully usable offline for everything that does not need the network.
- Killing it at any moment loses nothing.
- Works with the largest text size and with a screen reader.
- Requests no permission it can work without.
