# Idriç CLI

Command-line tools that belong around Idriç but do not belong in the compiler itself.

This repository is the consolidation point for the CLI/API-access programs that were previously scattered across service-specific branches, especially `isomorphisms/az`.

## Installation

Build the client first, then use its own target, `make install-indeed`,
`make install-jobicy KITCHEN_ROOT=/absolute/path/to/kitchen` or
`make install-nhtsa-vin`. Each accepts `DESTDIR` and `PREFIX`.
Plain `make install` stops before writing anything. Its old recipe installed
only two shopping commands copied during the [September 1 migration](PROVENANCE.md).

[Ashtray-Archer/az](https://github.com/Ashtray-Archer/az) maintains and installs
`az` and `abe`. Cat Food runs those sources through its own workbench wrappers.
Keep the workbench bin directory separate from a standalone installation.
The local `bin/az` and `bin/abe` remain historical test inputs. Keep this
repository's source `bin` off PATH.

For Linux host installs, use these Make targets with Grease on PATH or pass
`GREASE=/absolute/path/to/grease`. All three check the launcher and the flat
`*_app` tree before copying. Use a private absolute prefix with no concurrent
writers. Reinstalling the same build is supported. Stage changed builds in a
fresh prefix, verify them and switch consumers together. The underlying copy
recipes alone do not provide this check.

For the offline Linux x86-64 integration test, first build Indeed, Jobicy
and NHTSA with their ICU libraries and source receipts. Run `make test-coinstall`
with absolute `GREASE` (native D), `AZ_ROOT` and `KITCHEN_ROOT` settings.
It stages both installation orders twice in fresh temporary directories,
checks the installed commands and files, then exercises deliberate collisions.
Use `test/verify-installed.grease` with separate trusted build/exec and installed
prefix paths before running acceptance against an existing installation.
The test compares bytes and modes. It cannot establish compiler provenance.

## Current programs

- `jobicy` — executable Idriç Jobicy public remote-job CLI: bounded cursor
  traversal, complete descriptions, status/taxonomy commands, TSV/JSONL output,
  and installed-command tests. See `checkpoints/jobicy/README.md` for executed
  host acceptance and the separately unexecuted Android targets.

- `Indeed.idric` — executable Idriç Indeed CLI for public search links, authorized API access, captured-response inspection and conservative proof-requirement auditing. See [Indeed build and acceptance](checkpoints/indeed/README.md). Live provider queries require permission and a valid token.

- `Ap.idric` — Associated Press API checkpoint.
- `Economist.idric` — Economist API checkpoint.
- `Ft.idric` — Financial Times API checkpoint.
- `Guardian.idric` — Guardian API checkpoint.
- `Nyt.idric` — New York Times API checkpoint.
- `Reddit.idric` — Reddit Data API checkpoint, with a synthetic fixture and manual receipt.
- `Sec.idric` — SEC EDGAR public-data checkpoint: submissions, XBRL facts/frames, ticker maps, and bulk archives.
- `Stripe.idric` — Stripe API checkpoint; first slice is pinned, read-only Balance access with a synthetic fixture and manual receipt.
- `nhtsa-vin` — typed Idriç NHTSA vPIC vehicle decoder using ICU captured HTTPS responses; see [NHTSA command](checkpoints/nhtsa/README.md).
- `Reuters.idric` — Reuters GraphQL checkpoint.
- `Wayback.idric` — Internet Archive Wayback/CDX checkpoint.

The top-level `.idric` files are symbolic links to the canonical sources under `checkpoints/`, so the important source is visible without digging through directories.

Some Idriç clients intentionally contain named holes for compiler/library boundaries that are not implemented yet. Keep those boundaries visible; do not make a client appear green by silently substituting another HTTP implementation.

## Networking

Where these clients need networking, ICU/Idric-Net remains the intended transport boundary. ICU is deliberately **not** a Git submodule here and is not pinned by this repository.

## Tests

`make test` checks installation ownership in a disposable prefix and runs
the historical Amazon and AbeBooks smoke tests. Reddit, SEC, and Stripe have
separate manual compiler checkpoints under `checkpoints/reddit/check`,
`checkpoints/sec/check`, and `checkpoints/stripe/check`.

See `PROVENANCE.md` for the source branches copied into this repository.
