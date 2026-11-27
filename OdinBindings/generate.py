#!/usr/bin/env python3
"""Generate NRI's Odin package using an unmodified odin-c-bindgen executable."""

import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
BINDGEN = Path(
    os.environ.get("BINDGEN", "~/Developer/odin-c-bindgen/bindgen")
).expanduser()

with tempfile.TemporaryDirectory(prefix="nri-odin-") as tmp:
    stage = Path(tmp)
    shutil.copytree(ROOT / "Include", stage / "Include")
    for header in (stage / "Include/Extensions").glob("*.h"):
        header.write_text('#include "../NRI.h"\n' + header.read_text())
    config = (HERE / "bindgen.sjson").read_text()
    config = config.replace("../Include", "Include")
    (stage / "bindgen.sjson").write_text(config)
    (stage / "imports.odin").write_text((HERE / "imports.odin").read_text())
    print(str(BINDGEN))
    result = subprocess.run(
        [str(BINDGEN), "."],
        cwd=stage,
        check=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    print(result.stdout, end="")
    # bindgen can report Clang errors while still exiting successfully.
    if "[ERROR]" in result.stdout or "[FATAL]" in result.stdout:
        raise SystemExit(
            "Header translation failed; existing bindings were not replaced."
        )
    generated = stage / "nri"
    headers = "\n".join(h.read_text() for h in (ROOT / "Include").rglob("*.h"))
    for path in generated.glob("*.odin"):
        text = path.read_text()
        # C uses a sized integer typedef plus a separate enum of constants.
        # Combine those into a single Odin enum with the ABI's actual width.
        for name, ctype in re.findall(r"NriEnum\((\w+),\s*(u?int\d+_t)", headers):
            width = ctype.replace("uint", "u").replace("int", "i").removesuffix("_t")
            text = re.sub(
                r"^" + name + r"\s*:: (?:u|i)\d+[^\n]*\n", "", text, flags=re.M
            )
            text = re.sub(
                r"^" + name + r"_\s*:: enum \w+",
                name + " :: enum " + width,
                text,
                flags=re.M,
            )
        # bit_setify works on C's companion enum. Use the typedef's ABI width
        # and expose the bit set under the public type name.
        for name, ctype in re.findall(r"NriBits\((\w+),\s*(u?int\d+_t)", headers):
            width = ctype.replace("uint", "u").replace("int", "i").removesuffix("_t")
            text = re.sub(
                r"^" + name + r"\s*:: (?:u|i)\d+[^\n]*\n", "", text, flags=re.M
            )
            text = re.sub(r"\b" + name + r"_\b", name, text)
            text = re.sub(
                r"(" + name + r"\s*:: bit_set\[[^;]+;) \w+(\])",
                r"\1 " + width + r"\2",
                text,
            )
        # Shared forward declarations appear in multiple public headers.
        duplicates = {
            "NRIWrapperD3D12.odin": ("DXGIFormat", "AGSContext"),
            "NRIImgui.odin": ("Streamer",),
        }
        for name in duplicates.get(path.name, ()):
            text = re.sub(r"^" + name + r"\s*::[^\n]*\n", "", text, flags=re.M)
        if path.name == "NRIRayTracing.odin":
            text = re.sub(
                r"TopLevelInstance :: struct \{.*?^}",
                """TopLevelInstance :: struct {
    transform: [3][4]f32,
    using instance: bit_field u32 {
        instanceId: u32 | 24,
        mask: u32 | 8,
    },
    using shader: bit_field u32 {
        shaderBindingTableRecordOffset: u32 | 24,
        flags: u32 | 8, // Raw mask: Odin bit fields cannot contain bit sets.
    },
    accelerationStructureHandle: u64,
}""",
                text,
                flags=re.M | re.S,
            )
        path.write_text(text)
    # shutil.copy2(HERE / "nri/helpers.odin", generated / "helpers.odin")
    subprocess.run(["odin", "check", str(generated), "-no-entry-point"], check=True)
    (HERE / "nri").mkdir(exist_ok=True)
    for path in generated.glob("*.odin"):
        shutil.copy2(path, HERE / "nri" / path.name)
    # copy the helpers.odin to the generated package
    shutil.copy2(HERE / "helpers.odin", HERE / "nri/helpers.odin")
