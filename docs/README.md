# Documentation & GitHub Pages

This directory contains the public documentation and showcase site for OpenAAMPS and Pi-AAMPS.

## Structure
- `index.html`: Responsive GitHub Pages landing page with interactive design previews, download links, and live installer snippets.
- `00-overview.md` - `09-14-project-reference.md`: Detailed engineering specifications covering system architecture, Raspberry Pi OS setup, backend APIs, audio DSP, and MPV integration.
- `assets/`: UI screenshots, logo badges, app icons, and SVG wireframes (`open_aamps_figma_screens.svg`).
- `college-documents/`: University academic proposal submissions (`OpenAamps_Project_Proposal.docx`, `OpenAamps_Project_Proposal.pdf`) and sprint backlog (`OpenAamps_Agile_Project_Backlog.xlsx`).

## Generated Documentation Note
Locally generated proposal deliverables (HTML reports, intermediate Word documents, and high-res chart dumps) produced by `scripts/build_master_proposal_and_export.py` are saved to `documentation/` in the project root (gitignored to prevent repository bloat).
