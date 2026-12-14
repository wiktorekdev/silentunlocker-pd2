import argparse
import json
import struct
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
MOD_NAME = "SilentDLCUnlocker"
LOCAL_HEADER = b"PK\x03\x04"


def local_header_names(path: Path):
    names = []
    with path.open("rb") as archive:
        while archive.read(4) == LOCAL_HEADER:
            header = archive.read(26)
            if len(header) != 26:
                raise ValueError("truncated ZIP local header")

            fields = struct.unpack("<HHHHHIIIHH", header)
            flags = fields[1]
            compression = fields[2]
            compressed_size = fields[6]
            name_length = fields[8]
            extra_length = fields[9]
            name = archive.read(name_length).decode("utf-8")

            if flags & 0x08:
                raise ValueError(f"data descriptors are unsupported by SuperBLT: {name}")
            if flags & 0x01:
                raise ValueError(f"encrypted files are unsupported by SuperBLT: {name}")
            if fields[0] >= 45 or fields[6] == 0xFFFFFFFF or fields[7] == 0xFFFFFFFF:
                raise ValueError(f"ZIP64 is unsupported by SuperBLT: {name}")
            if compression not in (0, 8):
                raise ValueError(f"unsupported compression method {compression}: {name}")

            names.append((name, flags, compression, fields[5], fields[6], fields[7]))
            archive.seek(extra_length + compressed_size, 1)

    return names


def verify_archive(path: Path) -> None:
    with zipfile.ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise ValueError("ZIP CRC validation failed")
        central_names = [(info.filename, info.flag_bits, info.compress_type,
                          info.CRC, info.compress_size, info.file_size)
                         for info in archive.infolist()]

    local_names = local_header_names(path)
    if not local_names or local_names != central_names:
        raise ValueError("ZIP local headers do not match the central directory")

    names = {row[0] for row in local_names}
    if len(names) != len(local_names):
        raise ValueError("Duplicate ZIP entries")
    for name in names:
        if "\\" in name:
            raise ValueError(f"SuperBLT-incompatible backslash in ZIP path: {name}")
        if not name.startswith(MOD_NAME + "/"):
            raise ValueError(f"file is outside {MOD_NAME}/: {name}")
        if any(part in ("", ".", "..") for part in name.rstrip("/").split("/")):
            raise ValueError(f"invalid ZIP path: {name}")

    manifest = f"{MOD_NAME}/mod.txt"
    if manifest not in names:
        raise ValueError(f"ZIP does not contain {manifest}")
    with zipfile.ZipFile(path) as archive:
        mod = json.loads(archive.read(manifest))
    required = {mod["image"], "core.lua"}
    required.update(hook["script_path"] for hook in mod["hooks"])
    missing = {f"{MOD_NAME}/{name}" for name in required} - names
    if missing:
        raise ValueError(f"Missing mod files: {sorted(missing)}")


def bundle_core() -> bytes:
    # SuperBLT hooks still load a single core.lua. Keep each module's locals private.
    core = SRC / "core"
    init = core / "init.lua"
    modules = [init, *sorted(set(core.glob("*.lua")) - {init})]
    chunks = []
    for module in modules:
        text = module.read_text(encoding="utf-8").rstrip()
        chunks.append(f"-- core/{module.name}\ndo\n{text}\nend\n")
    return "\n".join(chunks).encode("utf-8")


def release_files() -> dict[str, bytes]:
    files = {
        "mod.txt": (SRC / "mod.txt").read_bytes(),
        "logo.png": (SRC / "assets" / "logo.png").read_bytes(),
        "core.lua": bundle_core(),
    }
    for folder in ("hooks", "ui"):
        for source in (SRC / folder).glob("*.lua"):
            if source.name in files:
                raise ValueError(f"Duplicate mod file: {source.name}")
            files[source.name] = source.read_bytes()
    return files


def build_archive(path: Path) -> None:
    files = release_files()
    path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for filename, contents in sorted(files.items()):
            name = f"{MOD_NAME}/{filename}"
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.create_system = 0
            info.external_attr = 0x20
            archive.writestr(
                info,
                contents,
                compress_type=zipfile.ZIP_DEFLATED,
                compresslevel=9,
            )

    verify_archive(path)


def main() -> None:
    parser = argparse.ArgumentParser(description="Build a SuperBLT-compatible release ZIP")
    parser.add_argument(
        "--output",
        type=Path,
        default=ROOT / f"{MOD_NAME}.zip",
        help="output ZIP path",
    )
    parser.add_argument("--check", type=Path, help="check an existing ZIP without building it")
    args = parser.parse_args()

    if args.check:
        verify_archive(args.check)
        print(f"Verified SuperBLT ZIP headers and CRC: {args.check}")
        return

    output = args.output.resolve()
    build_archive(output)
    print(f"Built and verified {output}")


if __name__ == "__main__":
    main()
