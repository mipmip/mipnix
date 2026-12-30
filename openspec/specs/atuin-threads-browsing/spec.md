# atuin-threads-browsing Specification

## Purpose

TBD - created by archiving change add-atuin-threads-tui. Update Purpose after archive.

## Requirements

### Requirement: ook ships with atuin

Every host whose Home Manager configuration imports `pim-atuin` SHALL have the
`ook` command on `PATH`. The package SHALL be added in the same module that
configures atuin, so that the tool and the data it reads are activated
together. Hosts that do not import `pim-atuin` SHALL NOT receive `ook`.
Activation SHALL stay driven by the module import list; no new enable option
exists.

#### Scenario: Host with atuin gets ook

- **WHEN** a host's Home Manager configuration imports `pim-atuin`
- **THEN** `ook` SHALL resolve on that user's `PATH`
- **AND** `atuin` SHALL also be on `PATH`, because `ook` runs it as a subprocess

#### Scenario: Host without atuin does not get ook

- **WHEN** a host does not import `pim-atuin`
- **THEN** `ook` SHALL NOT be installed by this change

### Requirement: ook is consumed as an external flake input

The package SHALL come from the `ook` flake input, referenced by
the GitHub URI `github:mipmip/ook`. The input SHALL declare
`inputs.nixpkgs.follows = "nixpkgs"`. The configuration SHALL NOT reference a
filesystem path or a local checkout, and SHALL NOT carry the source under
`packages/`. Upgrading the tool SHALL be a flake input update, not a source-tree
edit.

#### Scenario: Build without a local checkout

- **WHEN** the flake is evaluated on a host that has no copy of the
  ook repository
- **THEN** the input SHALL resolve from GitHub
- **AND** the build SHALL NOT require `~/gh.mipmip/ook`

#### Scenario: Upgrade without touching the module

- **WHEN** the user runs `nix flake update ook`
- **THEN** the installed `ook` SHALL move to the new upstream revision
- **AND** no module or role file SHALL need editing

### Requirement: ook leaves atuin's own configuration alone

This change SHALL NOT alter atuin's settings, database, or thread capture. `ook`
SHALL run as an ordinary read path over what `atuin threads` reports.

#### Scenario: Atuin settings unchanged

- **WHEN** the Home Manager configuration is built with `ook` installed
- **THEN** the generated atuin configuration SHALL be identical to the one
  without `ook`
- **AND** `threads.capture` SHALL keep its current value
