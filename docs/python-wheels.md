# pyrmathoutdoorsound wheels

## Platforms

The workflow [wheels.yml](../.github/workflows/wheels.yml) builds these wheels.

| Operating system | CPU | Wheel platform tag | ABI tag |
|---|---|---|---|
| Linux (glibc) | x86_64 | `manylinux*_x86_64` | `cp311-abi3` |
| Linux (glibc) | aarch64 | `manylinux*_aarch64` | `cp311-abi3` |
| macOS | x86_64 | `macosx_*_x86_64` | `cp311-abi3` |
| macOS | arm64 | `macosx_*_arm64` | `cp311-abi3` |
| Windows | amd64 | `win_amd64` | `cp311-abi3` |

The `*` shows a version that the build tool selects.
The workflow installs each wheel on its platform and runs the Python tests on it.

## Contents of a wheel

- The compiled pyo3 module `pyrmathoutdoorsound._native_pyo3`.
- The Python files of the package.
- The marker file `py.typed` and the type stub `__init__.pyi`.
- The licence file `LICENSE-MIT`.

## Runtime dependencies

The package has no runtime dependency.

## Source distribution

The workflow builds no source distribution.
To build from source, see [the install guide](python-install.md).

## How a release is made

A maintainer pushes the tag `py-v<version>`.
The tag starts the wheels workflow.
The `publish` job starts only after all the build jobs pass.
It checks that the tag matches the version in `python/pyproject.toml`.
It uploads the wheels with PyPI trusted publishing, so it uses no API token.
See [the release steps](python-release.md).
