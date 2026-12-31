import os
import pathlib
import plistlib
import re
import struct
import subprocess
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCES = ROOT / "Test" / "DSDT_Test_Suite"
RESULTS = ROOT / "Test" / "I2C_Patched_Results"
REPORT = RESULTS / "04_BENCHMARK_92_DSDT_REPORT.txt"


class ACPIFixtureTests(unittest.TestCase):
    def test_report_matches_inputs_and_output_directories(self):
        entries = re.findall(r"^\[(PASS|FAIL|SKIP)\] (.*?)(?: ->.*)?$", REPORT.read_text(), re.M)
        self.assertEqual(len(entries), len({name for _, name in entries}))
        self.assertEqual({name for _, name in entries}, {p.stem for p in SOURCES.glob("*.dsl")})
        self.assertFalse([name for status, name in entries if status == "FAIL"])
        self.assertEqual(
            {name for status, name in entries if status == "PASS"},
            {p.name for p in RESULTS.iterdir() if p.is_dir()},
        )

    def test_saved_aml_and_patches_are_well_formed(self):
        for directory in sorted(p for p in RESULTS.iterdir() if p.is_dir()):
            with self.subTest(system=directory.name):
                aml_files = sorted(directory.glob("*.aml"))
                self.assertTrue(aml_files)
                self.assertEqual({p.stem for p in aml_files}, {p.stem for p in directory.glob("*.dsl")})
                for aml in aml_files:
                    data = aml.read_bytes()
                    self.assertGreaterEqual(len(data), 36, str(aml))
                    self.assertEqual(data[:4], b"SSDT", str(aml))
                    self.assertEqual(struct.unpack_from("<I", data, 4)[0], len(data), str(aml))
                    self.assertEqual(sum(data) % 256, 0, str(aml))
                with (directory / "OC-ACPI-Patch.plist").open("rb") as file:
                    patches = plistlib.load(file)["ACPI"]["Patch"]
                for patch in patches:
                    self.assertTrue(patch["Find"], str(directory))
                    self.assertEqual(len(patch["Find"]), len(patch["Replace"]), str(directory))

    @unittest.skipUnless(os.environ.get("GENI2C_IASL"), "requires the macOS iasl executable")
    def test_saved_dsl_compiles(self):
        compiler = os.environ["GENI2C_IASL"]
        with tempfile.TemporaryDirectory(prefix="geni2c-fixtures-") as temp:
            for index, dsl in enumerate(sorted(RESULTS.glob("*/*.dsl"))):
                with self.subTest(dsl=str(dsl.relative_to(ROOT))):
                    output = pathlib.Path(temp) / str(index)
                    result = subprocess.run(
                        [compiler, "-ve", "-p", str(output), str(dsl)],
                        stdout=subprocess.PIPE,
                        stderr=subprocess.STDOUT,
                        text=True,
                        timeout=30,
                    )
                    self.assertEqual(result.returncode, 0, result.stdout)
                    self.assertTrue(output.with_suffix(".aml").is_file(), result.stdout)


if __name__ == "__main__":
    unittest.main()
