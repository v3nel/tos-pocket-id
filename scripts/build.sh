#!/usr/bin/env bash
# Build the two TOS 7 Docker packages (x86_64 and aarch64) and run the
# official TOSAppSelfTestingTool check. The archive layout is chapter 9.2:
# exactly config.ini, pocket-id.lang, pocket-id.svg and docker-compose.yml.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

TOOL_VERSION="v1.0.3-beta"
TOOL_NAME="TOSAppSelfTestingTool_amd64"
TOOL_URL="https://github.com/terramaster-tos/tos-app-pkg-tools/releases/download/${TOOL_VERSION}/${TOOL_NAME}"
TOOL_SHA="7d4fdc3ad5515322d1b947f344c293d66df6063a6047b1dbd57d5bdecad11234"
TOOL_PATH="${ROOT}/tools/${TOOL_NAME}"

LOCK="${ROOT}/image-lock.json"
LANG_SRC="${ROOT}/package/common/pocket-id.lang"
SVG_SRC="${ROOT}/package/common/pocket-id.svg"
CONFIG_IN="${ROOT}/package/templates/config.ini.in"
COMPOSE_IN="${ROOT}/package/templates/docker-compose.yml.in"

mkdir -p "${ROOT}/tools" "${ROOT}/dist" "${ROOT}/reports"

if [[ ! -x "${TOOL_PATH}" ]]; then
  echo "Downloading ${TOOL_NAME} ${TOOL_VERSION}"
  curl -fsSL -o "${TOOL_PATH}" "${TOOL_URL}"
  chmod 755 "${TOOL_PATH}"
fi
echo "${TOOL_SHA}  ${TOOL_PATH}" | sha256sum -c -

python3 - "${LOCK}" "${LANG_SRC}" "${SVG_SRC}" "${CONFIG_IN}" "${COMPOSE_IN}" "${ROOT}" << 'PY'
import json, pathlib, sys, tarfile, hashlib, io, xml.etree.ElementTree as ET

lock_path, lang_src, svg_src, config_in, compose_in, root = map(pathlib.Path, sys.argv[1:])
lock = json.loads(lock_path.read_text(encoding="utf-8"))
lang = lang_src.read_bytes()
svg = svg_src.read_bytes()
config_tmpl = config_in.read_text(encoding="utf-8")
compose_tmpl = compose_in.read_text(encoding="utf-8")

required_langs = [
    "zh-cn", "zh-hk", "en-us", "ko-kr", "ja-jp", "de-de", "fr-fr", "it-it",
    "es-es", "hu-hu", "pl-pl", "tr-tr", "ru-ru", "pt-pt", "cs-cz", "da-dk",
    "nl-nl", "nb-no", "sv-se", "el-gr", "ro-ro", "th-th", "vi-vn", "id-id",
    "ar-sa", "he-il",
]
if lang.startswith(b"\xef\xbb\xbf"):
    raise SystemExit("pocket-id.lang has a UTF-8 BOM")
if b"\r" in lang or b"\r" in svg:
    raise SystemExit("CRLF found in lang or svg")
text = lang.decode("utf-8")
section = None
fields = {}
order = []
for raw in text.split("\n"):
    line = raw.strip()
    if not line:
        continue
    if line.startswith("[") and line.endswith("]"):
        section = line[1:-1]
        order.append(section)
        fields[section] = {}
        continue
    key, _, value = line.partition("=")
    key = key.strip()
    value = value.strip()
    if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
        value = value[1:-1]
    fields[section][key] = value
missing = [tag for tag in required_langs if tag not in fields]
if missing:
    raise SystemExit(f"missing languages: {missing}")
for tag, body in fields.items():
    for key in ("name", "auth", "descript"):
        if not body.get(key, "").strip():
            raise SystemExit(f"{tag} {key} is empty")
    if "BSD-2-Clause" not in body["descript"] and "BSD-2-Clause" not in body.get("important", ""):
        raise SystemExit(f"{tag} does not declare BSD-2-Clause")
    if "https://github.com/pocket-id/pocket-id/issues" not in body["descript"]:
        raise SystemExit(f"{tag} descript has no support link")
    if body.get("auth") != "Venel":
        raise SystemExit(f"{tag} auth must be Venel")

if svg.startswith(b"\xef\xbb\xbf"):
    raise SystemExit("svg has a BOM")
if len(svg) > 50 * 1024:
    raise SystemExit(f"svg is {len(svg)} bytes, limit is 50 KiB")
root_xml = ET.fromstring(svg)
if root_xml.get("viewBox") != "0 0 512 512":
    raise SystemExit(f"unexpected viewBox {root_xml.get('viewBox')}")
forbidden = {"script", "foreignobject", "iframe", "object", "embed"}
start_tags = 0
for el in root_xml.iter():
    start_tags += 1
    local = el.tag.rsplit("}", 1)[-1].lower()
    if local in forbidden:
        raise SystemExit(f"forbidden svg tag {local}")
    for attr in el.attrib:
        name = attr.rsplit("}", 1)[-1].lower()
        if name.startswith("on"):
            raise SystemExit(f"forbidden svg attribute {attr}")
if start_tags > 50:
    raise SystemExit(f"svg has {start_tags} start tags, limit is 50")

reserved_ports = {22, 80, 443, 445, 3306, 5050, 5432, 6379, 8181, 8443}
if lock["port"] in reserved_ports:
    raise SystemExit("port is reserved")

repo = lock["repository"]
tag = lock["tag"]
for platform, info in lock["platforms"].items():
    digest = info["manifest_digest"]
    if not digest.startswith("sha256:") or len(digest) != 7 + 64:
        raise SystemExit(f"bad digest for {platform}")
    init = lock["init_image"]
    init_digest = init["platforms"][platform]["manifest_digest"]
    if not init_digest.startswith("sha256:") or len(init_digest) != 7 + 64:
        raise SystemExit(f"bad init digest for {platform}")
    image_ref = f"{repo}:{tag}@{digest}"
    init_ref = f"{init['repository']}:{init['tag']}@{init_digest}"
    config = config_tmpl.replace("@PLATFORM@", platform)
    if "@" in config:
        raise SystemExit("unsubstituted token in config.ini")
    parsed = json.loads(config)
    required = [
        "id", "icon", "publisher", "exec", "version", "help", "category",
        "platform", "application_type", "user", "depend", "compose_project",
        "open_path", "path",
    ]
    for key in required:
        if parsed.get(key) in (None, "", [], {}):
            raise SystemExit(f"{platform} config missing {key}")
    if parsed["platform"] != platform or parsed["application_type"] != "docker":
        raise SystemExit("config platform or type mismatch")
    if parsed["id"].startswith("tos") or parsed["user"] == "root":
        raise SystemExit("illegal id or user")
    if "type" in parsed:
        raise SystemExit("type and open_path must not coexist")
    if parsed["open_path"] is not True or not parsed["path"].startswith("http://${ip}:"):
        raise SystemExit("docker UI must use open_path and ${ip}")
    if "DockerEngine" not in parsed["depend"]:
        raise SystemExit("depend must include DockerEngine")
    if parsed["publisher"] != "Venel":
        raise SystemExit("publisher must be Venel")
    if parsed["version"] != lock["package_version"]:
        raise SystemExit("config version does not match package_version")
    segments = parsed["version"].split(".")
    if not 1 <= len(segments) <= 3 or not all(part.isdigit() and part != "" for part in segments):
        raise SystemExit("version must be 1 to 3 numeric segments (chapter 4.2.1)")
    privacy = "https://github.com/v3nel/tos-pocket-id/blob/main/PRIVACY.md"
    if parsed["help"] != privacy:
        raise SystemExit("help must be the direct privacy policy URL")
    if parsed.get("official") != "https://pocket-id.org":
        raise SystemExit("official must stay the upstream site")
    for reserved in ("host_network", "container_runtime", "sandbox", "auto_update", "upstream_url", "license", "min_memory", "min_cpu", "min_disk"):
        if reserved in parsed:
            raise SystemExit(f"reserved config field {reserved}")

    compose = compose_tmpl.replace("@IMAGE_REF@", image_ref).replace("@INIT_IMAGE_REF@", init_ref)
    if "@IMAGE_REF@" in compose or "@INIT_IMAGE_REF@" in compose:
        raise SystemExit("image ref was not substituted")
    lowered = compose.lower()
    for banned in ("privileged", "network_mode", "docker.sock", "ghcr.io", "quay.io", ":latest", "cap_add"):
        if banned in lowered:
            raise SystemExit(f"{platform} compose contains {banned}")
    if compose.count('user: "65532:65532"') < 2:
        raise SystemExit("both services must run as 65532:65532")
    if "TZ=" in compose or "Asia/Shanghai" in compose:
        raise SystemExit("compose must not set a default timezone")
    if "/Volume" in compose or "prepare-data" in compose:
        raise SystemExit("compose must not hardcode a volume path or an external script")
    if "./data:/app/data" not in compose or "./cache:/app/cache" not in compose:
        raise SystemExit("persistent data must use relative bind mounts")
    if "condition: service_healthy" not in compose:
        raise SystemExit("pocket-id must wait until the key service is healthy")
    if "ENCRYPTION_KEY=" in compose:
        raise SystemExit("compose must not embed an encryption key")
    if image_ref not in compose:
        raise SystemExit("digest missing from compose")
    # Comments must not sit inside the volumes or ports sequences.
    in_seq = None
    for line in compose.splitlines():
        stripped = line.strip()
        if stripped.startswith("volumes:"):
            in_seq = "volumes"
            continue
        if stripped.startswith("ports:"):
            in_seq = "ports"
            continue
        if in_seq and stripped and not stripped.startswith("-") and not stripped.startswith("#"):
            in_seq = None
        if in_seq and stripped.startswith("#"):
            raise SystemExit(f"comment inside {in_seq} sequence")
        if in_seq and stripped.startswith("-") and "#" in stripped:
            raise SystemExit(f"inline comment inside {in_seq} sequence")

    out_dir = root / "package" / platform
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "config.ini").write_text(config, encoding="utf-8", newline="\n")
    (out_dir / "pocket-id.lang").write_bytes(lang if lang.endswith(b"\n") else lang + b"\n")
    (out_dir / "pocket-id.svg").write_bytes(svg if svg.endswith(b"\n") else svg + b"\n")
    (out_dir / "docker-compose.yml").write_text(compose, encoding="utf-8", newline="\n")
    for name in ("config.ini", "pocket-id.lang", "pocket-id.svg", "docker-compose.yml"):
        data = (out_dir / name).read_bytes()
        if b"\r" in data:
            raise SystemExit(f"CRLF in {platform}/{name}")

    archive = root / "dist" / f"pocket-id_{platform}.tar.gz"
    with tarfile.open(archive, "w:gz", format=tarfile.GNU_FORMAT) as tar:
        for name in ("config.ini", "pocket-id.lang", "pocket-id.svg", "docker-compose.yml"):
            tar.add(out_dir / name, arcname=name)
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    (root / "dist" / f"pocket-id_{platform}.tar.gz.sha256").write_text(
        f"{digest}  pocket-id_{platform}.tar.gz\n", encoding="utf-8"
    )
    with tarfile.open(archive, "r:gz") as tar:
        names = tar.getnames()
    if names != ["config.ini", "pocket-id.lang", "pocket-id.svg", "docker-compose.yml"]:
        raise SystemExit(f"unexpected archive members: {names}")
    print(f"built {archive.name} sha256={digest}")

print("static checks passed")
PY

(
  cd "${ROOT}/dist"
  sha256sum pocket-id_x86_64.tar.gz pocket-id_aarch64.tar.gz > "${ROOT}/SHA256SUMS"
)
echo "wrote ${ROOT}/SHA256SUMS"

fail=0
for platform in x86_64 aarch64; do
  pkg="${ROOT}/dist/pocket-id_${platform}.tar.gz"
  echo "---- TOSAppSelfTestingTool -c ${pkg}"
  if ! "${TOOL_PATH}" -c "${pkg}" -o "${ROOT}/reports"; then
    fail=1
  fi
  echo "---- TOSAppSelfTestingTool -c package/${platform}"
  if ! "${TOOL_PATH}" -c "${ROOT}/package/${platform}"; then
    fail=1
  fi
done

mkdir -p "${ROOT}/dist/self-test" /opt/cursor/artifacts
if compgen -G "${ROOT}/reports/*" > /dev/null; then
  cp -f "${ROOT}/reports/"*.md "${ROOT}/dist/self-test/"
fi
cp -f "${ROOT}/dist/"*.tar.gz "${ROOT}/dist/"*.sha256 "${ROOT}/SHA256SUMS" /opt/cursor/artifacts/
if compgen -G "${ROOT}/dist/self-test/*" > /dev/null; then
  mkdir -p /opt/cursor/artifacts/self-test
  cp -f "${ROOT}/dist/self-test/"*.md /opt/cursor/artifacts/self-test/
fi

if [[ "${fail}" -ne 0 ]]; then
  echo "official self-test reported a blocking issue" >&2
  exit 1
fi
echo "official self-test passed for both architectures"
