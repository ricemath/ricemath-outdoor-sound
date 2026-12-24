"""Workflow-only JDK provisioning and Central availability check; never run by the gate."""

import contextlib
import hashlib
import http.client
import json
import os
import platform
import shutil
import sys
import urllib.error
import urllib.request
import xml.parsers.expat
from pathlib import Path


def _open_https(
    url: str, timeout: int
) -> contextlib.AbstractContextManager[http.client.HTTPResponse]:
    """Open an https URL only; refuse every other scheme."""
    if not url.startswith("https://"):
        message = f"refusing non-https URL: {url}"
        raise ValueError(message)
    secure = f"https://{url.removeprefix('https://')}"
    return urllib.request.urlopen(secure, timeout=timeout)


def _pom_version(pom: Path) -> str:
    """Return the text of the top-level version element of a pom file."""
    depth = 0
    inside = False
    found: list[str] = []

    def start(name: str, _attributes: dict[str, str]) -> None:
        nonlocal depth, inside
        depth += 1
        inside = depth == 2 and name.rsplit("}", 1)[-1] == "version"

    def end(_name: str) -> None:
        nonlocal depth, inside
        depth -= 1
        inside = False

    def text(data: str) -> None:
        if inside:
            found.append(data)

    parser = xml.parsers.expat.ParserCreate(namespace_separator="}")
    handlers = {
        "StartElementHandler": start,
        "EndElementHandler": end,
        "CharacterDataHandler": text,
    }
    for attribute, handler in handlers.items():
        setattr(parser, attribute, handler)
    with pom.open("rb") as stream:
        parser.ParseFile(stream)
    return "".join(found).strip()


def jdk() -> None:
    """Install a checksum-verified Java 22 JDK for the real runner architecture."""
    system = {"Linux": "linux", "Darwin": "mac", "Windows": "windows"}[
        platform.system()
    ]
    arch = {"x86_64": "x64", "AMD64": "x64", "arm64": "aarch64", "aarch64": "aarch64"}[
        platform.machine()
    ]
    url = f"https://api.adoptium.net/v3/assets/latest/22/hotspot?architecture={arch}&image_type=jdk&os={system}"
    with _open_https(url, 60) as response:
        package = json.load(response)[0]["binary"]["package"]
    archive = Path(os.environ["RUNNER_TEMP"]) / package["name"]
    with (
        _open_https(package["link"], 120) as response,
        archive.open("wb") as output,
    ):
        shutil.copyfileobj(response, output)
    if hashlib.sha256(archive.read_bytes()).hexdigest() != package["checksum"]:
        message = "JDK checksum mismatch"
        raise ValueError(message)
    root = Path(os.environ["RUNNER_TEMP"]) / "outdoorsound-jdk"
    shutil.unpack_archive(archive, root)
    home = next(
        p.parent.parent
        for p in root.rglob("javac.exe" if system == "windows" else "javac")
    )
    with Path(os.environ["GITHUB_ENV"]).open("a", encoding="utf-8") as output:
        output.write(f"JAVA_HOME={home}\n")
    with Path(os.environ["GITHUB_PATH"]).open("a", encoding="utf-8") as output:
        output.write(f"{home / 'bin'}\n")


def central() -> None:
    """Treat only an HTTP 404 as permission to publish a new version."""
    version = _pom_version(Path("java/pom.xml"))
    if os.environ["GITHUB_REF_NAME"] != f"v{version}":
        message = f"tag must be v{version}, matching java/pom.xml"
        raise ValueError(message)
    url = f"https://repo.maven.apache.org/maven2/com/ricemath/ricemath-outdoor-sound/{version}/ricemath-outdoor-sound-{version}.pom"
    try:
        with _open_https(url, 60):
            exists = True
    except urllib.error.HTTPError as error:
        if error.code != 404:
            raise
        exists = False
    with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as output:
        output.write(f"exists={str(exists).lower()}\n")
    state = "already published; skipping" if exists else "not published"
    print(f"Maven Central version {version}: {state}")


if __name__ == "__main__":
    {"jdk": jdk, "central": central}[sys.argv[1]]()
