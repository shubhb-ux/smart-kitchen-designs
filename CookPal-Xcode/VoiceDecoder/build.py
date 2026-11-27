"""Rebuild bundled Apple static libraries from the PocketSphinx 5.0.4 PyPI source distribution."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys
import tempfile

source = Path(sys.argv[1]).resolve()
output = Path(__file__).resolve().parent
files = [source / "src" / path for path in re.findall(r"^([\w/]+\.c)$", (source / "src/CMakeLists.txt").read_text(), re.M)]
files.append(output / "Commands.c")
config = """#pragma once
#define HAVE_LONG_LONG 1
#define HAVE_SNPRINTF 1
#define HAVE_SYS_STAT_H 1
#define HAVE_SYS_TYPES_H 1
#define HAVE_UNISTD_H 1
#define HAVE_INTTYPES_H 1
#define HAVE_STDINT_H 1
#define DEFAULT_RADIX 12
#define SIZEOF_LONG 8
#define SIZEOF_LONG_LONG 8
#define PACKAGE_VERSION "5.0.4"
"""
for sdk, triples in [("iphoneos", ["arm64-apple-ios17.0"]),
                     ("iphonesimulator", ["arm64-apple-ios17.0-simulator", "x86_64-apple-ios17.0-simulator"]),
                     ("macosx", ["arm64-apple-macos13.0"])]:
    with tempfile.TemporaryDirectory() as scratch:
        tmp = Path(scratch)
        (tmp / "pocketsphinx").mkdir()
        (tmp / "config.h").write_text(config)
        (tmp / "pocketsphinx/sphinx_config.h").write_text(config)
        sdkpath = subprocess.check_output(["xcrun", "--sdk", sdk, "--show-sdk-path"], text=True).strip()
        slices = []
        for triple in triples:
            def compile_file(pair):
                i, path = pair
                obj = tmp / f"{i}.o"
                subprocess.run(["clang", "-O2", "-include", "sys/time.h", "-include", "unistd.h", "-Wno-deprecated-declarations", "-target", triple,
                                "-isysroot", sdkpath, "-I", str(tmp), "-I", str(source / "src"),
                                "-I", str(source / "include"), "-c", str(path), "-o", str(obj)], check=True)
                return obj
            with ThreadPoolExecutor(max_workers=6) as pool:
                objects = list(pool.map(compile_file, enumerate(files)))
            archive = tmp / (triple + ".a")
            subprocess.run(["libtool", "-static", "-o", archive, *objects], check=True)
            slices.append(archive)
        folder = Path("/tmp/cookpal-decoder-test") if sdk == "macosx" else output / sdk
        folder.mkdir(exist_ok=True)
        subprocess.run(["lipo", "-create", *slices, "-output", folder / "libCookPalCommands.a"], check=True)
