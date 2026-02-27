# harbour-losungen

A Sailfish OS app for reading the daily [Herrnhuter Losungen](https://www.losungen.de) — Bible devotionals published annually by the Evangelische Brüder-Unität (Herrnhuter Brüdergemeine).

Each day features:
- **Losung** — a verse from the Old Testament
- **Lehrtext** — a complementary verse from the New Testament

## Setup

The app requires a yearly Losungen XML file, available for free at [www.losungen.de/download](https://www.losungen.de/download). After installing the app, use the pull-down menu to select the downloaded XML file.

## Features

- Browse daily Losungen with forward/backward navigation
- Jump to any date via the date picker
- Displays the Sunday/holiday name where applicable
- Warning when the loaded XML file doesn't match the selected year
- Press and hold on any text to copy it to the clipboard
- Cover page shows today's Losung or Lehrtext (toggle via cover action)

## Building

Requires the [Sailfish SDK](https://sailfishos.org/wiki/Application_SDK) with target `SailfishOS-5.0.0.62-aarch64`.

```bash
sfdk build
sfdk deploy --sdk   # emulator or device must be running
```

## License

App source code: [GPLv3](https://www.gnu.org/licenses/gpl-3.0.html)

The Losungen text content is © Evangelische Brüder-Unität, Herrnhuter Brüdergemeine — [www.herrnhuter.de](https://www.herrnhuter.de)
