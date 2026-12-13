# esp8266-mqtt-client – an ESP8266 MQTT client with OTA updates

A small firmware project, based on
[esp8266-ota-capable](https://github.com/TheRealArthurDent/esp8266-ota-capable)
(the "upstream", itself based on
[esp8266-wifi-participant](https://github.com/TheRealArthurDent/esp8266-wifi-participant)),
that makes an ESP8266 (NodeMCU v2) a client of an MQTT broker. It connects to
the WiFi, keeps the connection, and informs registered `WifiDependent`s when
the connection is established or lost. It has two: upstream's `OtaHandler`,
which `loop()` asks to start ArduinoOTA and handle uploads, and `MqttClient`,
which connects to the broker on every established connection with
[AsyncMqttClient](https://github.com/marvinroger/async-mqtt-client) (on top
of ESPAsyncTCP), publishes its connection status (with a last will), subscribes
to a test topic and echoes what it receives. The LEDs show the state (ESP LED
flashes while connecting, node LED blinks once connected). Built with
PlatformIO and the Arduino framework, and kept buildable in the Arduino IDE.

## State of the repo

<<<<<<< HEAD
This repo is a copy of upstream plus the MQTT functionality. Almost everything
(tooling, CI, guardrails, skills, the OTA code, most of `src/` and `include/`)
comes from upstream (or from esp8266-wifi-participant further up) and is
changed there, not here. `loop()` blocks for a whole 5 s LED cycle; upstream's
non-blocking `loop()` (esp8266-wifi-participant#5) arrives with an upstream
merge. MQTT itself is asynchronous and doesn't depend on `loop()`.
[leakage-sensor](https://github.com/TheRealArthurDent/leakage-sensor) is
downstream of this repo and merges its `main` on its own schedule.
=======
This repo is a copy of upstream plus the OTA functionality. Almost everything
(tooling, CI, guardrails, skills, most of `src/` and `include/`) comes from
upstream and is changed there, not here. `loop()` blocks for a whole 5 s LED
cycle, so `ArduinoOTA.handle()` runs only once per cycle; upstream's #5
makes `loop()` non-blocking, and this repo gets that with an upstream merge.
>>>>>>> upstream/main
Check open issues before changing an affected area, and reference them in
commits.

The repo was recreated on 2026-12-12 with a cleaned history (no private e-mail
addresses). Issues and PRs from before that live in the private
<<<<<<< HEAD
`TheRealArthurDent/esp8266-mqtt-client-archive`; old numbers in commit messages,
=======
`TheRealArthurDent/esp8266-ota-capable-archive`; old numbers in commit messages,
>>>>>>> upstream/main
comments and docs point there. Never push from a clone made before that date: it
would bring back the old history.

## Upstream merges

The `Merge upstream` workflow (`.github/workflows/merge-upstream.yaml`) runs
daily, merges esp8266-ota-capable's `main` into the `merge-upstream` branch
and opens a PR, even when the merge conflicts; the conflicting files are then
committed with their markers. It rebuilds the branch from `main` on every
run, but only while it holds nothing but its own commits: once anyone else
has pushed to it, it is left alone until its PR is merged. When resolving
such a PR:

- Keep this repo's own changes, take upstream's everywhere else.
- Push a fix commit on top of the merge to `merge-upstream`; never rebase or
  force-push it.
- This repo's own changes, where conflicts show up:
  - `src/mqtt-client.cpp`, `include/mqtt-client.hpp`, and `main.cpp`
    registering the static `MqttClient` next to `OtaHandler`
  - `platformio.ini`: `lib_deps` with AsyncMqttClient and the
    `SECRET_MQTT_*` build flags
  - `secrets.ini.template`: `mqtt_host`, `mqtt_port`, `mqtt_user`,
    `mqtt_passwd`
  - `test-sil/`: the `SECRET_MQTT_*` flags and the `-I` for `fakes/` in
    `run.sh`, the fakes for AsyncMqttClient and Ticker (the host emulation
    has neither lwIP's raw TCP API nor `os_timer`), the
    `mqtt_connects_on_wifi` scenario and its lines in `README.md`
  - `compile-sketch.yaml`: the AsyncMqttClient and ESPAsyncTCP libraries
  - `.gitignore`, `scripts/migrate_to_ino.sh`, `compile-sketch.yaml`: the
    sketch folder is `esp8266-mqtt-client/`
  - `README.md`, `docs/`, the `.code-workspace` file, `merge-upstream.yaml`
    (upstream repo and the "MQTT functionality" wording), and this
    `CLAUDE.md`
- Upstream changes can break the MQTT code without a conflict (a SIL scenario
  whose output changes, a stricter Doxygen or clang-tidy config), so run the
  commands below before pushing.

## Layout

- `src/` – implementation (`main.cpp` holds `setup()`/`loop()`)
- `include/` – headers (`.hpp` for classes, `.h` for plain C-style helpers like
  `debug.h`, `led.h`)
- `lib/` – PlatformIO's library folder (empty on `main`)
- `test/` – unit tests, one `test_<name>/` folder per suite, plus shared test
  helpers such as `fakeit-unity.hpp` and a `.clang-tidy` for test code
- `test-sil/` – software-in-the-loop (SIL) tests: the real firmware and ESP8266
  core libraries built as a Linux program, see `test-sil/README.md`
- `scripts/migrate_to_ino.sh` – copies `src/` and `include/` into a flat Arduino
  IDE sketch folder
- `scripts/setup-dev.sh` – sets up a local checkout (venv, `secrets.ini`,
  pre-commit hooks), see Commands
- `scripts/flash.sh` – flashes the board with the real credentials from
  outside the repo, see Secrets; only the user runs it
- `scripts/github-settings.sh` – exports, diffs and applies the GitHub
  settings kept as files: the rulesets in `.github/rulesets/`,
  `.github/repo-settings.json` (auto merge, branch cleanup, secret scanning),
  `.github/actions-settings.json` (`GITHUB_TOKEN` defaults, PR approval by
  Actions), `.github/pages.json` (Pages built by GitHub Actions) and, where a
  repo has one, `.github/actions-variables.json` (Actions variables; only
  values that aren't secret) and `.github/actions-secrets.json` (names of the
  secrets the workflows need; checked, never written). It targets the `origin`
  remote's repo, so downstream repos use it unchanged; it needs `gh` as a repo
  admin, so the user runs it. Tests: `scripts/github-settings-test.sh` (fake
  `gh`, runs in the "Guard Tests" CI job)
- `docs/` – Doxygen config; the docs are published to GitHub Pages
- `.github/workflows/` – CI (see below)

## Hardware

Board: NodeMCU v2 (ESP8266), with two PlatformIO envs:

- `nodemcuv2_DEBUG` – **default**; debug build with `-D DEBUG`, serial logging
  at 115200 baud
- `nodemcuv2` – release build

Two more envs, `unit_test` and `unit_test_DEBUG` (the same with `-D DEBUG`),
build the unit tests for the host (`platform = native`), not for the board.
A fifth, `coverage`, is `unit_test_DEBUG` with gcov instrumentation for the
coverage report.

Platform: `espressif8266`, framework: `arduino`. Never flash a board unless the
user explicitly asks.

## Secrets

`secrets.ini` holds the hostname, WiFi SSID and WiFi password, the OTA
settings (the board's IP address, port and password) and the MQTT broker's
host, port, user and password. `platformio.ini` includes it and passes the
values as `SECRET_HOSTNAME`, `SECRET_WIFI_SSID`, `SECRET_WIFI_PASS`,
`SECRET_OTA_PORT`, `SECRET_OTA_PASSWORD` and `SECRET_MQTT_*` build flags; the
board envs upload with `espota` to `ota_ip`, not over USB. Create it from
`secrets.ini.template` (CI does exactly that, with dummy values). `secrets.ini`
is gitignored: never commit it, never print or read its values, and never put
real credentials anywhere else in the repo.

The real values belong in `~/.config/esp8266-wifi-participant/secrets.ini`,
outside the repo. `scripts/flash.sh` (run by the user) passes that file as
`ESP8266_REAL_CONFIG`, which `extra_configs` reads after `secrets.ini`, and
builds into `~/.cache/esp8266-wifi-participant/build`. These paths still
carry esp8266-wifi-participant's name, because the scripts come from
there. Never read those folders, never set `ESP8266_REAL_CONFIG`; on the
user's machine an OS-level sandbox may block them anyway (README, "Keeping
the WiFi credentials away from Claude").

## Commands

```sh
scripts/setup-dev.sh                  # local setup, idempotent, see below
pio run                               # build the default env (nodemcuv2_DEBUG)
pio run -e nodemcuv2                  # build the release env
pio check -e nodemcuv2_DEBUG          # static analysis: cppcheck + clang-tidy
pio test -e unit_test -e unit_test_DEBUG   # unit tests on the host
pio test -e coverage && gcovr         # unit test coverage, see gcovr.cfg
test-sil/run.sh                      # SIL tests (firmware in host emulation)
pre-commit run --all-files            # hygiene, JSON/YAML, Renovate, linters
clang-format --dry-run --Werror src/*.cpp include/*.h*   # see .clang-format
```

`scripts/setup-dev.sh` installs `requirements.txt` (PlatformIO and pre-commit,
pinned) into a venv at `~/.venvs/esp8266-wifi-participant` (`VENV` overrides
it), copies `secrets.ini.template` to `secrets.ini` if there is none (dummy
values build fine), runs `pre-commit install` and `pre-commit install-hooks`,
installs the PlatformIO packages of all envs and the `pio check` tools (so
everything also runs offline in the sandbox), and says how to put the venv
on `PATH`. Run it again after
`requirements.txt` or `.pre-commit-config.yaml` changed.

In Claude cloud sessions, `.claude/hooks/session-start.sh` does the setup above
(PlatformIO and pre-commit in a venv that is put on `PATH`, a dummy
`secrets.ini`, the pre-commit hooks and the PlatformIO packages), so every
command here runs there without manual steps. The pre-commit hooks don't use
Docker, because cloud sessions can't run containers.

CI on every PR: PlatformIO build, `pio check` and the unit tests in both envs
(plus a coverage report in the job summary, without a minimum),
software-in-the-loop tests (`test-sil/run.sh`), cpp-linter (clang-format +
clang-tidy, reports only, doesn't fail the build), Arduino IDE compile
(`compile-sketch`) and `arduino-lint` (`check-arduino`), CodeQL (on PRs only
when they touch code or its build, see `codeql.yaml`), codespell,
markdownlint, reviewdog, and `guardrails.yaml` (gitleaks secret scan, the
suppression check, the `guard.sh` tests).

## Conventions

- Commit messages: [Conventional Commits](https://www.conventionalcommits.org/)
  (`feat:`, `fix:`, `docs:`, `style:`, `refactor:`, `perf:`, `test:`, `build:`,
  `ci:`, `chore:`, `revert:`), referencing issues (`Refs #1`).
- Work on feature branches; `main` is the default branch and the
  `no-commit-to-branch` pre-commit hook blocks commits to it.
- C++ formatting follows `.clang-format` (Allman braces, 2-space indent, no
  column limit), static checks follow `.clang-tidy`. Suppress a finding only
  with a targeted `NOLINT(<check>)` or `cppcheck-suppress <id>` comment, as the
  existing code does.
- Keep the code buildable in the Arduino IDE: `migrate_to_ino.sh` flattens
  `src/` and `include/` into one folder and renames `.cpp` to `.ino`, so no
  subfolders in `src/`/`include/`, no duplicate file names across them, and
  `main.cpp` stays the sketch entry point.
- Document public classes and methods with Doxygen comments (`\brief`, `\param`,
  `\c`), as the existing headers do.
- Dependencies (GitHub Actions, Python packages, pre-commit hooks) are pinned
  and updated by Renovate; keep them pinned. Renovate runs as the
  `P4ranoidAndroid` account. Its minor/patch/pin/digest PRs carry the
  `auto-merge` label: `renovate-approve.yaml` approves them (`main` requires a
  review) and GitHub auto-merge, enabled by Renovate, merges them once the
  required checks are green. Majors, PlatformIO and the ESP8266 platform/core
  stay manual. Leave Renovate PRs alone unless asked.
- Supply chain (homelab-security#10): GitHub Actions are pinned to a commit
  SHA with the tag as a comment (`uses: owner/action@<sha> # v1.2.3`), and
  Renovate proposes no update before its release is 14 days old
  (`minimumReleaseAge` in `renovate.json`). Every workflow sets
  `permissions: contents: read` at the top; a job that needs more asks for
  it at job level. `zizmor` (pre-commit) audits the workflows; suppress a
  finding only with a targeted `# zizmor: ignore[<audit>]` and a reason.
- The required checks on `main` are listed by job name in
  `.github/rulesets/require-green-checks.json`. Renaming or removing a CI job
  means updating that file in the same PR, and the user then runs
  `scripts/github-settings.sh apply`; otherwise PRs wait forever for the old
  check.
- Work test-driven where it's feasible, and say why when it isn't. Logic that
  doesn't touch hardware (like `Metronome`) belongs under unit tests.
- YAML files use the `.yaml` extension, not `.yml`.
- Everything in the repo is written in English (code, comments, docs, commit
  messages), even when the user chats in German.

## Guardrails

`.claude/hooks/guard.sh` runs before every Bash, Edit, Write, Read and Grep
call and blocks or asks for confirmation on the risky actions: reading or
printing `secrets.ini` or the build outputs that embed its values
(`.pio/build`, also via `pio run -v`), the real values and builds outside the
repo (see Secrets), pushing to `main` or force-pushing, skipping or
uninstalling pre-commit hooks, flashing or opening a serial port (`pio`,
`platformio` or `scripts/flash.sh`), Docker, untargeted
`NOLINT`/`cppcheck-suppress` in C/C++ files, weakening CI or check configs,
and changing the guardrails themselves (`.claude/settings*.json`,
`.claude/hooks/`, `.git/hooks/`). A block is a stop sign, not an obstacle:
don't work around it, tell the user what you wanted to do.

Don't add `Read(...)` deny rules to `.claude/settings.json` for files the
build reads (`secrets.ini`, `.pio/build`): with the sandbox enabled, Claude
Code merges them into its read restrictions, and PlatformIO then fails with
`No section: 'secret'`. `guard.sh` covers the Read tool for those paths.

The guard matches command text, so it catches mistakes, not deliberate
workarounds; what must be impossible is enforced server-side by the rulesets
in `.github/rulesets/` and the required CI checks. CI repeats the secret scan
and the suppression check and runs `.claude/hooks/guard-test.sh`; add a case
there with every change to `guard.sh`.

## Unit tests

- Tests use Unity and run on the host in the `unit_test` env, and again with
  `-D DEBUG` in `unit_test_DEBUG`; guard checks that differ between the two
  with `#ifdef DEBUG`. Plain `pio test` runs nothing, because the board envs
  ignore all tests; always pass `-e unit_test -e unit_test_DEBUG`.
- Arduino functions (`millis()`, `delay()`, `digitalWrite()`, …) come from
  [ArduinoFake](https://github.com/FabioBatSilva/ArduinoFake), which mocks them
  with fakeit: stub with `When(Method(ArduinoFake(), millis)).Return(…)`, check
  with `Verify(Method(ArduinoFake(), delay).Using(…)).Once()`. Call
  `ArduinoFakeReset()` in `setUp()` and `installFakeitUnityAdapter()` (from
  `test/fakeit-unity.hpp`) before `UNITY_BEGIN()`, so a failed `Verify` fails
  its test instead of aborting the program.
- Only code listed in `build_src_filter` of `[env:unit_test]` is built for the
  tests (`unit_test_DEBUG` inherits it). Add a source file there when you test
  it; code that needs the ESP8266 SDK (like `WifiConnection`) can't be built on
  the host, so keep its hardware-free logic in separate classes (like
  `WifiDependentNotifier`) and test those.
- `main()` returns `UNITY_END()`, so failures fail the process.
- Coverage counts only the files in `build_src_filter`, so code the tests
  don't build (like `WifiConnection` or `main.cpp`) is missing from the
  report rather than shown as uncovered. The HTML report lands in
  `.pio/build/coverage/coverage.html`.

## Software-in-the-loop (SIL) tests

- `test-sil/run.sh` builds `src/` with the ESP8266 core's host emulation and
  runs scenarios (shell functions `scenario_<name>`) that check the serial
  output. Use it for what unit tests can't reach: `setup()`/`loop()` wiring,
  object lifetimes (AddressSanitizer is on) and WiFi event callbacks
  (`WIFI_EVENTS="got_ip@1000,disconnected@2000"`). `WiFi.status()` follows
  those events, so `setup()` only returns once `got_ip` is fired.
- A scenario that fails because of a known bug goes in `known_failures` with
  its issue; the fix removes it from there.
- The core version is pinned in `run.sh` and must match the one PlatformIO
  uses.

## ESP8266 pitfalls

- Long blocking `delay()` loops starve the WiFi stack and can trigger watchdog
  resets; yield or keep loops short.
- Heap is small and fragments easily; avoid repeated `new`/`String` churn in
  `loop()`.
- Objects handed to callbacks or singletons must outlive them, like the
  `OtaHandler` singleton and the static `MqttClient` in `setup()` that
  `WifiConnection` keeps.
- `WifiDependent` callbacks run in the SDK's system context and must return
  quickly: `OtaHandler` only sets a flag there, and `handleUpload()` in
  `loop()` starts ArduinoOTA, once, since it survives reconnects
<<<<<<< HEAD
  (esp8266-ota-capable-archive#139). `MqttClient` only starts an asynchronous
  connect there.
=======
  (esp8266-ota-capable-archive#139).
>>>>>>> upstream/main

## Working with the user

- Whenever a task would benefit from a skill you don't have, say so: which
  skill, what it would be for, and whether a ready-made one exists or it would
  have to be written.
