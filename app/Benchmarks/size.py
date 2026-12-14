"""Measure the sum of regular file sizes. Pass paths to extracted .app bundles."""
import pathlib
import subprocess
import sys
import tempfile

for arg in sys.argv[1:]:
    app = pathlib.Path(arg)
    if not (app / "Contents/Info.plist").is_file():
        raise SystemExit(f"Expected an extracted app bundle at {app}")
    total = arm = frameworks = 0
    with tempfile.TemporaryDirectory() as directory:
        for f in sorted(app.rglob("*")):
            if f.is_symlink() or not f.is_file():
                continue
            size = f.stat().st_size
            total += size
            if "Frameworks" in f.relative_to(app).parts:
                frameworks += size
            if "Mach-O" in subprocess.check_output(["file", "-b", str(f)], text=True):
                arch = subprocess.check_output(["lipo", "-archs", str(f)], text=True).split()
                if "arm64" not in arch:
                    continue
                if len(arch)>1:
                    part = pathlib.Path(directory) / "part"
                    subprocess.run(["lipo", str(f), "-thin", "arm64", "-output", str(part)], check=True)
                    size = part.stat().st_size
            arm += size
    print(f"{app.name}: total={total} framework_files={frameworks} arm64_estimate={arm} bytes")
