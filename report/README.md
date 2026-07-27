# Report builder

`build-report.sh` converts a Markdown report into PDF with Pandoc, Tectonic,
and the bundled Eisvogel template.

## Public template test

From the repository root:

```bash
./report/build-report.sh templates/report.md /tmp/osai-report-template.pdf
```

## Private workspace use

Copy these files into the private report directory:

```bash
cp report/build-report.sh report/eisvogel.latex \
  "$OSAI_PRIVATE_WORKSPACE/Report/"
```

Then build from the private directory:

```bash
cd "$OSAI_PRIVATE_WORKSPACE/Report"
./build-report.sh report.md
```

Always inspect the generated PDF manually. A successful build does not detect
missing screenshots, clipped terminal output, incorrect findings, or stale
evidence.
