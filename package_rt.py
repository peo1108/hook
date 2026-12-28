"""Create a versioned Android ZIP from an explicitly selected RT folder."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess
import sys
import zipfile

repo = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument("folder", type=Path)
parser.add_argument("--publish", action="store_true", help="Publish the entire driver folder publicly on GitHub")
args = parser.parse_args()
root = args.folder.resolve()
match = re.fullmatch(r"rt (v\d+\.\d+(?:\.\d+)*)", root.name, re.ASCII)
driver = root / "driver"
if not match or not driver.is_dir():
    parser.error("Expected a folder like 'rt v1.3' containing driver/")
version = match[1]
archive = root.parent / f"rt-{version}.zip"


def pack(folder, output):
    if folder.is_symlink() or folder.is_junction():
        raise ValueError
    for item in folder.iterdir():
        if item.is_symlink() or item.is_junction():
            raise ValueError
        if item.is_dir():
            pack(item, output)
        elif item.is_file():
            output.write(item, item.relative_to(root.parent))
        else:
            raise ValueError


try:
    with zipfile.ZipFile(archive, "x", compression=zipfile.ZIP_STORED) as output:
        output.write(repo / "flash.sh", root.name + "/flash.sh")
        pack(driver, output)
except FileExistsError:
    sys.exit("ZIP already exists. Move it before creating a new build.")
except (ValueError, OSError, RuntimeError):
    sys.exit("Packaging failed. Check permissions and links. Do not distribute a partial ZIP.")

with archive.open("rb") as stream:
    checksum = hashlib.file_digest(stream, "sha256").hexdigest()
print(archive.name, checksum, flush=True)
if args.publish:
    target = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=repo, text=True).strip()
    subprocess.run([
        "gh", "release", "create", version, str(archive),
        "--repo", "peo1108/hook", "--target", target, "--title", f"RT {version}",
        "--notes", f"Android • Root • insmod\n\nGiải nén, mở thư mục rt {version} và chạy `sh flash.sh`. "
        "Chỉ nạp module bạn tin cậy và biết phù hợp với kernel.\n\n"
        f"SHA-256 của {archive.name}\n\n`{checksum}`"
    ], cwd=repo, check=True)
