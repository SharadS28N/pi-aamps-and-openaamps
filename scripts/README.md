# Project Utility & Build Scripts

This directory houses development, build, deployment, and documentation generation scripts for OpenAAMPS and Pi-AAMPS.

## Script Index

| Script | Purpose | Language |
| :--- | :--- | :--- |
| `build_ios_ipa.py` | Packages and signs ARM64 iOS IPA bundle and updates `altstore.json` | Python |
| `build_master_proposal_and_export.py` | Generates formatted academic proposal DOCX, PDF, and HTML into `documentation/` | Python |
| `check-pi-status.py` | LAN diagnostic probe for Raspberry Pi server status and MPV daemon | Python |
| `deploy-to-pi.py` | Automated SSH deployment tool for syncing backend & web files to the Pi | Python |
| `generate_figma_screens.py` | Renders production SVG design wireframes into `docs/assets/open_aamps_figma_screens.svg` | Python |
| `generate_openamps_backlog_excel.py` | Compiles 9-week Agile backlog & sprint metrics into `OpenAamps_Agile_Project_Backlog.xlsx` | Python |
| `publish_release.py` | Automates release staging and binary checksum verification | Python |
| `setup-pi.sh` | Shell provisioning script for ALSA, BlueZ, Python, and MPV prerequisites | Bash |

## Usage
Run scripts from the repository root:
```bash
python scripts/generate_figma_screens.py
python scripts/check-pi-status.py
```
