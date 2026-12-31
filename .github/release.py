"""Choose exact dev, release and moving aliases from one PyPI snapshot."""
import json
import re
import sys
import urllib.request


def select(data, requested):
    current = data["info"]["version"]
    version = requested or current
    if not re.fullmatch(r"[0-9][0-9A-Za-z._-]{0,100}", version):
        raise ValueError("expected a PlatformIO version")
    releases = {v for v, files in data["releases"].items() if any(not f["yanked"] for f in files)}
    if version not in releases:
        raise ValueError("version is missing or yanked")
    stable = {v for v in releases if re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", v)}
    if version not in stable:
        return version, [f"v{version}-dev"]

    def key(v):
        return tuple(map(int, v.split(".")))

    aliases = ["v" + version]
    for prefix in (version.rsplit(".", 1)[0], version.split(".")[0]):
        if version == max((v for v in stable if v.startswith(prefix + ".")), key=key):
            aliases.append("v" + prefix)
    tags = [v + "-dev" for v in aliases] + aliases
    if version == current == max(stable, key=key):
        tags.append("latest")
    return version, tags


if __name__ == "__main__":
    with urllib.request.urlopen("https://pypi.org/pypi/platformio/json", timeout=30) as page:
        version, tags = select(json.load(page), sys.argv[1])
    print("version=" + version)
    print("refs<<EOF")
    for tag in tags:
        for registry in ("ghcr.io", "forgejo.treyturner.info"):
            print(f"{registry}/treyturner/platformio-builder:{tag}")
    print("EOF")
