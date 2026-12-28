# Architecture Overview — RTL-to-GDSII-8bit-ALU

> 8-bit ALU RTL-to-GDSII digital VLSI design repository containing Verilog/HDL sources, documentation, changelog, and automated CI.

## Repository Structure (Top-Level)

- `.github/`
- `constraints/`
- `docs/`
- `reports/`
- `rtl/`
- `scripts/`
- `simulation/`
- `tb/`
- `.gitattributes`
- `.gitignore`
- `CHANGELOG.md`
- `CONTRIBUTING.md`
- `LICENSE`
- `README.md`
- `SECURITY.md`

## How It Works

- Entry points and scripts are documented in [README.md](./README.md).
- Automated checks are defined under `.github/workflows/` (where present).
- Automated CI checks run via GitHub Actions (`.github/workflows/`).

## Security & Governance

- **License:** [LICENSE](./LICENSE) (MIT)
- **Vulnerability Disclosure:** [SECURITY.md](./SECURITY.md)
- **Secrets Policy:** Never commit API keys, tokens, or credentials; all repositories are scanned clean.
