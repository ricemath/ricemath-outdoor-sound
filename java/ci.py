"""Workflow-only JDK provisioning and Central availability check; never run by the gate."""

import hashlib
import json
import os
import platform
import shutil
import sys
import urllib.error
import urllib.request
from pathlib import Path


def jdk():
    """Install a checksum-verified Java 22 JDK for the real runner architecture."""
    system = {"Linux": "linux", "Darwin": "mac", "Windows": "windows"}[
        platform.system()
    ]
    arch = {"x86_64": "x64", "AMD64": "x64", "arm64": "aarch64", "aarch64": "aarch64"}[
        platform.machine()
    ]
    url = f"https://api.adoptium.net/v3/assets/latest/22/hotspot?architecture={arch}&image_type=jdk&os={system}"
    with urllib.request.urlopen(url, timeout=60) as response:
        package = json.load(response)[0]["binary"]["package"]
    archive = Path(os.environ["RUNNER_TEMP"]) / package["name"]
    with (
        urllib.request.urlopen(package["link"], timeout=120) as response,
        archive.open("wb") as output,
    ):
        shutil.copyfileobj(response, output)
    if hashlib.sha256(archive.read_bytes()).hexdigest() != package["checksum"]:
        raise ValueError("JDK checksum mismatch")
    root = Path(os.environ["RUNNER_TEMP"]) / "outdoorsound-jdk"
    shutil.unpack_archive(archive, root)
    home = next(
        p.parent.parent
        for p in root.rglob("javac.exe" if system == "windows" else "javac")
    )
    with open(os.environ["GITHUB_ENV"], "a", encoding="utf-8") as output:
        output.write(f"JAVA_HOME={home}\n")
    with open(os.environ["GITHUB_PATH"], "a", encoding="utf-8") as output:
        output.write(f"{home / 'bin'}\n")


def central():
    """Treat only an HTTP 404 as permission to publish a new version."""
    import xml.etree.ElementTree as ET

    version = ET.parse("java/pom.xml").getroot().findtext("{*}version")
    if os.environ["GITHUB_REF_NAME"] != f"v{version}":
        raise ValueError(f"tag must be v{version}, matching java/pom.xml")
    url = f"https://repo.maven.apache.org/maven2/com/ricemath/ricemath-outdoor-sound/{version}/ricemath-outdoor-sound-{version}.pom"
    try:
        with urllib.request.urlopen(url, timeout=60):
            exists = True
    except urllib.error.HTTPError as error:
        if error.code != 404:
            raise
        exists = False
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
        output.write(f"exists={str(exists).lower()}\n")
    print(
        f"Maven Central version {version}: {'already published; skipping' if exists else 'not published'}"
    )


if __name__ == "__main__":
    {"jdk": jdk, "central": central}[sys.argv[1]]()
