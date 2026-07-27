# Contributing

Contributions must remain reusable, synthetic, and independent of private exam
content.

## Accepted contributions

- generic workflow improvements;
- empty target, credential, timeline, and report templates;
- original reporting utilities;
- synthetic vulnerable demonstrations using reserved addresses;
- documentation corrections;
- defensive guidance and evidence-quality checks.

## Prohibited contributions

- exam solutions or attack chains;
- real target data or screenshots;
- candidate reports or report excerpts derived from an exam;
- credentials, flags, tokens, certificates, hashes, or private keys;
- proprietary target source code or artifacts;
- Git history copied from a private exam workspace.

## Pull-request checklist

- [ ] All examples use synthetic data and reserved documentation addresses.
- [ ] No exam or client content is present.
- [ ] No secrets or personal information are present.
- [ ] Third-party material has attribution and compatible licensing.
- [ ] Commands were tested in a disposable demonstration environment.
- [ ] Markdown links and code fences render correctly.
- [ ] Report templates build successfully when modified.

Run a secret scan before opening a pull request. Manual review remains required
because scanners cannot recognize proprietary exam content reliably.
