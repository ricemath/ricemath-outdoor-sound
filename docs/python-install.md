# Install pyrmathoutdoorsound

## Install from PyPI

```sh
pip install pyrmathoutdoorsound
```

The package needs CPython 3.11 or a later version (`requires-python = ">=3.11"`).
Each wheel has the tag `cp311-abi3`, so one wheel works for all these versions.
See [the wheel notes](python-wheels.md) for the platforms.

## Use a virtual environment

On Linux and macOS, run these commands:

```sh
python3 -m venv .venv
. .venv/bin/activate
pip install pyrmathoutdoorsound
```

On Windows, run these commands in PowerShell:

```powershell
py -m venv .venv
.venv\Scripts\Activate.ps1
pip install pyrmathoutdoorsound
```

In the Windows command prompt, run `.venv\Scripts\activate.bat` as the second command.

## Check the installation

Run this program:

```python
import pyrmathoutdoorsound as ods

print(f"{ods.molar_concentration_water_vapour(50.0, 293.15, 101325.0):.5f}")
```

The program prints `1.15304`.

## Build from source

Build from source when no wheel matches your platform.
No source distribution is built, so use a checkout of the repository.

```sh
git clone https://github.com/ricemath/ricemath-outdoor-sound
cd ricemath-outdoor-sound/python
```

You need these tools:

- The `stable` Rust toolchain, as `rust-toolchain.toml` sets. The Python module needs Rust 1.85 or later.
- `maturin`, version 1.9 or later and less than 2.
- CPython 3.11 or later.

Build the wheel in the `python/` folder:

```sh
maturin build --release --locked -o ../target/wheels
```

Then install the wheel:

```sh
pip install --no-deps ../target/wheels/*.whl
```

On Windows, type the full name of the wheel file.

## Uninstall

```sh
pip uninstall pyrmathoutdoorsound
```
