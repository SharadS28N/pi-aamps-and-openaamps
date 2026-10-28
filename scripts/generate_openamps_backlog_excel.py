import os
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

def build_agile_backlog_workbook():
    wb = openpyxl.Workbook()
    # Remove default sheet
    wb.remove(wb.active)

    # Common styling elements
    navy_dark = "1B365D"
    blue_header = "2563EB"
    blue_light = "DBEAFE"
    blue_accent = "1D4ED8"
    gray_header = "F1F5F9"
    gray_border = "CBD5E1"
    white = "FFFFFF"

    font_title = Font(name="Cambria", size=15, bold=True, color=white)
    font_sub = Font(name="Cambria", size=11, bold=True, color="1E293B")
    font_sec = Font(name="Cambria", size=11, bold=True, color=white)
    font_tbl_header = Font(name="Cambria", size=10, bold=True, color=white)
    font_bold_cell = Font(name="Cambria", size=9.5, bold=True, color="0F172A")
    font_regular = Font(name="Cambria", size=9.5, color="1E293B")
    font_italic = Font(name="Cambria", size=9, italic=True, color="475569")
    font_link = Font(name="Cambria", size=9.5, color="1D4ED8", underline="single")

    fill_title = PatternFill(start_color=navy_dark, end_color=navy_dark, fill_type="solid")
    fill_sec = PatternFill(start_color=blue_header, end_color=blue_header, fill_type="solid")
    fill_tbl_header = PatternFill(start_color="1E3A8A", end_color="1E3A8A", fill_type="solid")
    fill_tbl_header_alt = PatternFill(start_color="2563EB", end_color="2563EB", fill_type="solid")
    fill_zebra = PatternFill(start_color="F8FAFC", end_color="F8FAFC", fill_type="solid")
    fill_must = PatternFill(start_color="DC2626", end_color="DC2626", fill_type="solid")
    fill_should = PatternFill(start_color="D97706", end_color="D97706", fill_type="solid")
    fill_could = PatternFill(start_color="2563EB", end_color="2563EB", fill_type="solid")
    fill_wont = PatternFill(start_color="64748B", end_color="64748B", fill_type="solid")
    fill_high = PatternFill(start_color="FEE2E2", end_color="FEE2E2", fill_type="solid")
    fill_med = PatternFill(start_color="FEF3C7", end_color="FEF3C7", fill_type="solid")
    fill_low = PatternFill(start_color="E0E7FF", end_color="E0E7FF", fill_type="solid")

    thin_border_side = Side(border_style="thin", color=gray_border)
    border_all = Border(left=thin_border_side, right=thin_border_side, top=thin_border_side, bottom=thin_border_side)
    border_header = Border(left=thin_border_side, right=thin_border_side, top=thin_border_side, bottom=Side(border_style="medium", color="0F172A"))

    align_center = Alignment(horizontal="center", vertical="center", wrap_text=True)
    align_left = Alignment(horizontal="left", vertical="center", wrap_text=True)
    align_right = Alignment(horizontal="right", vertical="center")

    # =========================================================================
    # TAB 1: Introduction
    # =========================================================================
    ws1 = wb.create_sheet(title="Introduction")
    ws1.views.sheetView[0].showGridLines = True

    ws1.merge_cells("A1:K2")
    ws1["A1"] = "OPENAAMPS: AGILE PROJECT SPRINT LOG & PRODUCT BACKLOG"
    ws1["A1"].font = font_title
    ws1["A1"].fill = fill_title
    ws1["A1"].alignment = align_center

    intro_meta = [
        ("Institution:", "Softwarica College of IT & E-Commerce / Coventry University"),
        ("Course / Module:", "BSc (Hons) Computer Science with AI / ST5005CMD Software Engineering"),
        ("Project Title:", "OpenAamps: Edge-Computing Audiophile Player, Decentralized State Sync & Virtual Concert Telemetry"),
        ("Module Supervisor:", "Sandis Prajapati / Manoj Shrestha (Representing Product Owner & Academic Stakeholders)"),
        ("Sprint Cycle:", "9 Weekly Sprints (Sprint 1 Start Date: November 15, 2026 - Sprint 9 End Date: January 16, 2027)"),
        ("Scrum Master Policy:", "Weekly Rotating Scrum Master across Student Development Team (First Scrum Master: Sharad Bhandari)"),
        ("Student Team Note:", "Product Owner role is strictly excluded from the student team and held by Module Supervisors.")
    ]

    r = 4
    for label, val in intro_meta:
        ws1.cell(row=r, column=2, value=label).font = font_sub
        ws1.cell(row=r, column=2).alignment = align_left
        ws1.merge_cells(start_row=r, start_column=3, end_row=r, end_column=10)
        ws1.cell(row=r, column=3, value=val).font = font_regular
        ws1.cell(row=r, column=3).alignment = align_left
        r += 1

    r += 1
    ws1.merge_cells(start_row=r, start_column=2, end_row=r, end_column=10)
    ws1.cell(row=r, column=2, value="STUDENT DEVELOPMENT TEAM ROLES & RESPONSIBILITIES").font = font_sec
    ws1.cell(row=r, column=2).fill = fill_sec
    ws1.cell(row=r, column=2).alignment = align_center

    r += 1
    team_headers = ["Member Name", "Student ID", "Primary Development Role", "Sprint 1 Responsibility", "Rotated Scrum Master Sprint(s)"]
    for c_idx, th in enumerate(team_headers, start=2):
        cell = ws1.cell(row=r, column=c_idx, value=th)
        cell.font = font_tbl_header
        cell.fill = fill_tbl_header
        cell.alignment = align_center
        cell.border = border_header

    team_data = [
        ("Sharad Bhandari", "250313", "Developer / Mobile Systems Lead", "First Scrum Master & Flutter Clean Architecture Scaffold", "Sprint 1, Sprint 5, Sprint 9"),
        ("Deepershan Mainali", "250277", "Developer / Backend", "JSON-RPC Protocol Schemas & Firestore NoSQL Data Modeling", "Sprint 2, Sprint 6"),
        ("Rehanna Manandhar", "250308", "Developer / UI-UX", "Material 3 Design Tokens, Figma High-Fidelity UI & Personas", "Sprint 3, Sprint 7"),
        ("Kaustuv Acharya", "250389", "Developer / Embedded & DSP", "Raspberry Pi OS Lite Headless Baseline, ALSA & BlueZ Config", "Sprint 4, Sprint 8")
    ]

    for row_val in team_data:
        r += 1
        for c_idx, val in enumerate(row_val, start=2):
            cell = ws1.cell(row=r, column=c_idx, value=val)
            cell.font = font_regular if c_idx != 2 else font_bold_cell
            cell.alignment = align_center if c_idx in [3, 6] else align_left
            cell.border = border_all

    r += 2
    ws1.merge_cells(start_row=r, start_column=2, end_row=r, end_column=10)
    ws1.cell(row=r, column=2, value="OFFICIAL PROJECT REPOSITORY & ARTIFACT HYPERLINKS").font = font_sec
    ws1.cell(row=r, column=2).fill = fill_sec
    ws1.cell(row=r, column=2).alignment = align_center

    links_data = [
        ("SharePoint Directory (College Cloud):", "https://softwaricacollege-my.sharepoint.com/my?id=%2Fpersonal%2F250313%5Fsoftwarica%5Fedu%5Fnp%2FDocuments%2FOpenAamps&viewid=365e3c7e%2D3888%2D4665%2Dbfbd%2Dcc7abd1dfb38&activityId=14611ff5%2D95f0%2D4150%2Da576%2D2402ee03eb7f&at=70&CT=1789887189838&OR=OWA%2DNTB%2DMail&SI=NonSentItems&SLSync=F"),
        ("Google Sheets Agile Backlog:", "https://docs.google.com/spreadsheets/d/1KbKNI4pd2DOYHAar0GjMMZI9EWsBtxBWh4_AF24P9cU/edit?gid=218408671#gid=218408671"),
        ("GitHub Source Code Repository:", "https://github.com/SharadS28N/pi-aamps-and-openaamps"),
        ("Figma High-Fidelity Design System:", "https://www.figma.com/design/openaamps-audiophile-hub"),
        ("Trello Agile Sprint Board:", "https://trello.com/b/openaamps-agile-board")
    ]

    for label, url in links_data:
        r += 1
        ws1.cell(row=r, column=2, value=label).font = font_sub
        ws1.cell(row=r, column=2).alignment = align_left
        ws1.merge_cells(start_row=r, start_column=4, end_row=r, end_column=10)
        c = ws1.cell(row=r, column=4, value=url)
        c.font = font_link
        c.hyperlink = url
        c.alignment = align_left

    r += 2
    ws1.merge_cells(start_row=r, start_column=2, end_row=r, end_column=10)
    ws1.cell(row=r, column=2, value="TARGET USER PERSONAS SUMMARY (5-6 PERSONAS)").font = font_sec
    ws1.cell(row=r, column=2).fill = fill_sec
    ws1.cell(row=r, column=2).alignment = align_center

    r += 1
    persona_headers = ["Persona Name", "Archetype / Demographic", "Primary Pain Point", "Core Requirement from OpenAamps", "Associated Epics"]
    for c_idx, ph in enumerate(persona_headers, start=2):
        cell = ws1.cell(row=r, column=c_idx, value=ph)
        cell.font = font_tbl_header
        cell.fill = fill_tbl_header
        cell.alignment = align_center
        cell.border = border_header

    personas_info = [
        ("Alex", "Audiophile Student (22)", "OS mixer 48kHz resampling and dynamic range compression", "Bit-perfect direct AAudio playback and 10-band biquad parametric equalizer", "Epic 1, Epic 4"),
        ("Priya", "Party Host & Social Listener (21)", "Audio dropouts, Bluetooth pairing delays, lack of sing-along lyrics", "Sub-15ms multi-device jamming, synchronized karaoke lyrics and live queueing", "Epic 3, Epic 5"),
        ("Tina", "Tech-Savvy Archivist (24)", "Cloud subscription paywalls, privacy invasion, proprietary DAC lock-in", "Direct WebDAV/SMB NAS streaming, local FLAC indexing and headless Pi I2S DAC bypass", "Epic 1, Epic 6"),
        ("Ram", "Daily Commuter (20)", "High mobile data consumption, complex interfaces while on crowded transit", "Offline caching, low-power playback (<3.5% CPU), large tactile buttons and gesture scrub", "Epic 1, Epic 5"),
        ("Nita", "Casual Student Listener (19)", "Loud disruptive audio advertisements shattering academic study focus", "1-tap zero-setup Spotify/YouTube taste sync, ad-free playback and one-touch EQ presets", "Epic 1, Epic 4"),
        ("Rohan", "Independent Indie Musician (23)", "High platform intermediary fees and lack of virtual concert streaming spaces", "Virtual live concert room telemetry, real-time fan tipping and low-latency audio broadcast", "Epic 2, Epic 7")
    ]

    for p_row in personas_info:
        r += 1
        for c_idx, val in enumerate(p_row, start=2):
            cell = ws1.cell(row=r, column=c_idx, value=val)
            cell.font = font_bold_cell if c_idx == 2 else font_regular
            cell.alignment = align_center if c_idx in [2, 3] else align_left
            cell.border = border_all

    # Auto-adjust column widths for ws1
    for col in ws1.columns:
        col_letter = get_column_letter(col[0].column)
        if col_letter == 'A':
            ws1.column_dimensions[col_letter].width = 4
        elif col_letter == 'B':
            ws1.column_dimensions[col_letter].width = 24
        elif col_letter in ['C', 'D']:
            ws1.column_dimensions[col_letter].width = 28
        else:
            ws1.column_dimensions[col_letter].width = 22

    # =========================================================================
    # MASTER USER STORIES DATA (52 Stories spanning 9 Sprints)
    # =========================================================================
    # Format: (S.N., Feature ID, Feature Name, Story ID, MoSCoW, Type of User, Need To, So That, Acceptance Criteria, Sprint, Assignee, Points, Est Hours)
    stories_master = [
        # SPRINT 1 (Nov 15 - Nov 21, 2026) - Scrum Master: Sharad Bhandari
        (1, "F1", "Architecture & Setup", "1.1", "Must Have", "Sharad (Lead Engineer)",
         "scaffold the Flutter mobile application using Clean Architecture and BLoC state management",
         "the presentation, domain, and data layers remain decoupled for scalable multi-engineer development.",
         "- Project scaffolds with presentation, domain, and data layers.\n- Strict analysis_options.yaml with flutter_lints enforced.\n- Zero compiler warnings and clean unit testing harness established.",
         1, "Sharad Bhandari", 5, 12),
        (2, "F1", "Architecture & Setup", "1.2", "Must Have", "Deepershan (Backend Specialist)",
         "define formal JSON-RPC 2.0 schemas and WebSocket communication protocols",
         "bidirectional commands between mobile client and Raspberry Pi audio daemon execute deterministically.",
         "- Full JSON-RPC 2.0 specification documented for play, pause, seek, volume, and queue.\n- WebSocket request/response message formats validated against JSON Schema.\n- Error codes standard (-32600 to -32603) implemented.",
         1, "Deepershan Mainali", 3, 8),
        (3, "F2", "Design System & Tokens", "1.3", "Must Have", "Rehanna (UI/UX Designer)",
         "design a high-fidelity Material 3 design system with dark-mode color tokens in Figma",
         "the user interface delivers an immersive, distraction-free aesthetic for nighttime listening.",
         "- Material 3 color system configured with 60-30-10 palette (OLED black, deep indigo, neon cyan accent).\n- Typography scale defined using Cambria and Roboto.\n- Figma component library published with buttons, sliders, and card widgets.",
         1, "Rehanna Manandhar", 5, 12),
        (4, "F3", "Embedded Station Baseline", "1.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "flash Raspberry Pi OS Lite (64-bit) and configure ALSA audio daemons with headless SSH access",
         "the hardware audio station boots cleanly and exposes direct hardware playback interfaces.",
         "- Headless 64-bit Raspberry Pi OS boots under 18 seconds.\n- Static IP and mDNS hostname 'openaamps-hub.local' discoverable.\n- ALSA sound cards detected via 'aplay -l' with zero kernel errors.",
         1, "Kaustuv Acharya", 3, 8),
        (5, "F1", "Primary Research Survey", "1.5", "Should Have", "Deepershan (Researcher)",
         "draft and distribute a 15-question Google Form survey to 60 university students",
         "primary requirements regarding streaming fatigue, ad disruption, and audio quality are empirically validated.",
         "- Google Form survey with 15 questions created covering streaming cost, ads, and audio quality.\n- Minimum 50-60 verified student responses collected from Softwarica College.\n- Results aggregated into demographic and preference matrices.",
         1, "Deepershan Mainali", 3, 6),
        (6, "F2", "User Persona Synthesis", "1.6", "Should Have", "Rehanna (UX Researcher)",
         "synthesize 6 distinct User Personas (Alex, Priya, Tina, Ram, Nita, Rohan) with visual persona cards",
         "engineering priorities reflect validated student listener pain points and workflows.",
         "- 6 complete persona profiles documented with goals, technical literacy, and frustration points.\n- High-resolution visual persona infographic cards generated.\n- Primary user journeys mapped to feature backlog.",
         1, "Rehanna Manandhar", 2, 5),

        # SPRINT 2 (Nov 22 - Nov 28, 2026) - Scrum Master: Deepershan Mainali
        (7, "F4", "Bit-Perfect Audio Engine", "2.1", "Must Have", "Alex (Audiophile Student)",
         "stream lossless 24-bit 96kHz FLAC audio via native Android AAudio/AudioTrack C++ APIs",
         "the Android operating system mixer 48kHz resampling is completely bypassed for bit-perfect output.",
         "- AudioTrack / AAudio C++ pipeline streams PCM audio directly to DAC.\n- Verified bypass of Android AudioFlinger 48kHz polynomial resampling.\n- Total output buffer rendering latency measured under 20ms.",
         2, "Sharad Bhandari", 8, 16),
        (8, "F5", "Local Media Indexing", "2.2", "Must Have", "Tina (Tech-Savvy Archivist)",
         "scan device storage and index ID3, FLAC, Vorbis, and AAC audio tags into an embedded SQLite database",
         "a 1,000-song library is parsed with album thumbnails and track metadata in under 3 seconds.",
         "- High-speed tag parser reads Title, Artist, Album, Duration, Bitrate, and embedded artwork.\n- SQLite index stores metadata with FTS5 full-text search capability.\n- Benchmark: 1,000 FLAC tracks indexed in less than 3.0 seconds.",
         2, "Deepershan Mainali", 5, 12),
        (9, "F2", "Library Navigation UI", "2.3", "Must Have", "Ram (Daily Commuter)",
         "browse tracks, artists, and albums through a fluid 60fps Flutter scrollable list with quick scrub letters",
         "I can rapidly navigate to my desired track with one thumb while standing in transit.",
         "- Smooth sliver list view rendered at constant 60 frames per second.\n- Fast alphabet scroll indicator jumps directly to letter sections.\n- Cached network and local album art loaded asynchronously with zero UI jank.",
         2, "Rehanna Manandhar", 5, 10),
        (10, "F3", "Hardware I2S DAC Tuning", "2.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "configure hardware I2S master clocking and optimize Linux ALSA ring buffer sizes on the Raspberry Pi",
         "external Hi-Fi DACs receive clean digital audio streams with zero buffer underruns or audio crackle.",
         "- Linux sound driver configured with direct hardware addressing.\n- ALSA period size calibrated to 64 samples at 44.1kHz and 96kHz.\n- Zero buffer underruns (xruns) logged over a continuous 4-hour playback stress test.",
         2, "Kaustuv Acharya", 5, 12),
        (11, "F6", "Firebase NoSQL Scaffolding", "2.5", "Must Have", "Deepershan (Backend Specialist)",
         "scaffold Google Firebase Firestore collections for user accounts, active queues, and playback states",
         "the unstructured NoSQL document database supports real-time state synchronization without schema rigidity.",
         "- Firebase Firestore project initialized with security rules in production mode.\n- Schemaless document structures defined for users, device_states, and shared_queues.\n- Document update propagation latency verified under 120ms.",
         2, "Deepershan Mainali", 3, 8),
        (12, "F2", "Low-Fidelity Prototype Test", "2.6", "Should Have", "Rehanna (UI/UX Designer)",
         "conduct low-fidelity Figma prototype usability walkthroughs with 5 representative students",
         "navigation roadblocks and confusing controls are identified and resolved before code freeze.",
         "- Interactive Figma wireframe tested across 5 participants.\n- Task completion rate measured (>90% success rate on play, search, and queue tasks).\n- UX feedback documented and revisions integrated into sprint backlog.",
         2, "Rehanna Manandhar", 3, 6),

        # SPRINT 3 (Nov 29 - Dec 05, 2026) - Scrum Master: Rehanna Manandhar
        (13, "F4", "Foreground Audio Service", "3.1", "Must Have", "Ram (Daily Commuter)",
         "control playback, view rich album artwork, and scrub tracks from the Android lockscreen and status bar",
         "music continues playing reliably when the phone screen turns off or when switching apps.",
         "- Android Foreground Service instantiated with ongoing notification.\n- MediaSessionCompat callback handlers mapped to play, pause, next, previous, and seek.\n- Notification renders high-res artwork, track title, artist, and live seekbar.",
         3, "Sharad Bhandari", 5, 12),
        (14, "F7", "Circular Queue & Shuffle", "3.2", "Must Have", "Priya (Party Host)",
         "reorder, add, and remove upcoming tracks in an in-memory circular playback queue with non-repeating shuffle",
         "the party playlist flows continuously without awkward silences or repeated songs.",
         "- Circular queue data structure supports dynamic drag-and-drop reordering.\n- Fisher-Yates shuffle algorithm implemented with non-repeating history ring.\n- Smooth crossfade capability (0 to 6 seconds) between consecutive tracks.",
         3, "Deepershan Mainali", 3, 8),
        (15, "F2", "Interactive Now Playing UI", "3.3", "Must Have", "Alex (Audiophile Student)",
         "interact with an expandable Now Playing sheet featuring fluid gestures, vinyl spin animation, and seek scrub",
         "the primary playback view offers an aesthetic, tactile, and highly responsive audio dashboard.",
         "- Expandable bottom sheet smoothly expands from mini-player to full screen.\n- Interactive slider with millisecond seek resolution and haptic tick on drag.\n- Animated rotating vinyl / artwork disc responds to playback state.",
         3, "Rehanna Manandhar", 5, 12),
        (16, "F3", "Bluetooth A2DP Sink Daemon", "3.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "pair smartphones to the Raspberry Pi over Bluetooth using BlueZ 5.66 and the A2DP Sink audio profile",
         "friends can stream high-quality audio to the Pi speaker hub without Wi-Fi password friction.",
         "- BlueZ Bluetooth daemon configured with audio A2DP Sink profile.\n- Automatic pairing and trusted device management configured.\n- Incoming audio routes straight into ALSA playback pipeline with under 150ms latency.",
         3, "Kaustuv Acharya", 5, 10),
        (17, "F1", "Sprint 1-3 Academic Checkpoint", "3.5", "Should Have", "Sharad (Lead Engineer)",
         "compile Sprint 1 to 3 agile deliverables, code commits, and test reports for supervisor review",
         "the academic supervisor validates progress against the module specification.",
         "- Consolidated progress document compiled matching Softwarica formatting.\n- GitHub commit tree reviewed with 100% clean test passes.\n- Supervisor feedback incorporated into Sprint 4 planning backlog.",
         3, "Sharad Bhandari", 2, 4),
        (18, "F5", "Remote Directory Scanner", "3.6", "Could Have", "Tina (Tech-Savvy Archivist)",
         "run a headless Python media scanner on the Pi to index local USB hard drives into Firestore",
         "the mobile app displays music stored on external drives connected to the audio hub.",
         "- Python background script monitors USB plug-in events via udev.\n- Mutagen tag extractor parses FLAC/MP3 files into JSON payloads.\n- Track metadata synchronizes to Firebase Firestore collection in real time.",
         3, "Kaustuv Acharya", 3, 6),

        # SPRINT 4 (Dec 06 - Dec 12, 2026) - Scrum Master: Kaustuv Acharya
        (19, "F8", "10-Band Biquad DSP Engine", "4.1", "Must Have", "Alex (Audiophile Student)",
         "adjust 10 distinct audio frequency bands (31Hz to 16kHz) with +/-12dB gain using C++ biquad IIR filters",
         "I can sculpt the sound profile to match my audiophile headphones and correct room resonances.",
         "- 10-band second-order biquad IIR peaking equalizer implemented in C++ via Dart FFI.\n- Frequencies centered at 31Hz, 62Hz, 125Hz, 250Hz, 500Hz, 1kHz, 2kHz, 4kHz, 8kHz, 16kHz.\n- Audio DSP processing introduces less than 1.5ms calculation overhead per buffer.",
         4, "Sharad Bhandari", 8, 16),
        (20, "F8", "Preset Management Engine", "4.2", "Must Have", "Nita (Casual Student Listener)",
         "switch between pre-tuned acoustic presets (Bass Boost, Vocal Clarity, Acoustic, Rock, Flat) with one tap",
         "I do not have to manually tune complex frequency sliders to get satisfying sound.",
         "- Pre-configured equalization curves bundled in local JSON store.\n- One-tap preset switcher updates all 10 biquad coefficient matrices instantly.\n- Users can save and export custom user presets to Firebase cloud profile.",
         4, "Deepershan Mainali", 3, 8),
        (21, "F2", "Interactive Bezier Equalizer UI", "4.3", "Must Have", "Alex (Audiophile Student)",
         "view a smooth dynamic frequency response Bezier curve that animates in real time as sliders move",
         "I receive intuitive visual feedback of the exact acoustic equalization curve applied.",
         "- Custom Flutter CustomPainter renders smooth cubic Bezier curve through slider points.\n- Gradient fill beneath curve dynamically colors according to frequency boost level.\n- Interactive slider handles provide haptic feedback when crossing 0dB unity gain.",
         4, "Rehanna Manandhar", 5, 12),
        (22, "F3", "Pi LADSPA ALSA Equalizer", "4.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "run a server-side 10-band LADSPA equalizer plugin on the Raspberry Pi ALSA sound subsystem",
         "audio routed to the Pi speaker hub retains equalized acoustic tuning even when streaming standalone.",
         "- LADSPA mbeq (multiband equalizer) plugin integrated into /etc/asound.conf.\n- Python daemon controls LADSPA band gains via IPC sockets.\n- Zero audible distortion or clipping when running at maximum digital gain.",
         4, "Kaustuv Acharya", 5, 12),
        (23, "F8", "Bass Boost & Pre-Amp Gain", "4.5", "Should Have", "Priya (Party Host)",
         "enable a dedicated +6dB sub-bass boost and pre-amp gain limiter with soft-clipping protection",
         "small portable speakers output punchy bass without causing harsh digital distortion.",
         "- Sub-bass shelf filter (cutoff 80Hz) with selectable gain curve.\n- Soft-knee digital limiter prevents digital inter-sample clipping.\n- One-toggle switch in equalizer modal with visual peak limiter LED.",
         4, "Sharad Bhandari", 3, 6),
        (24, "F2", "Equalizer A/B Comparison", "4.6", "Could Have", "Alex (Audiophile Student)",
         "toggle a momentary A/B bypass button to compare equalized sound with flat unprocessed audio",
         "I can objectively evaluate the acoustic improvement of my equalization profile.",
         "- Instantaneous DSP bypass toggle without click or pop artifacts.\n- State retains active curve in memory for instantaneous re-enable.\n- Tooltip shows calculated RMS gain difference.",
         4, "Rehanna Manandhar", 2, 4),

        # SPRINT 5 (Dec 13 - Dec 19, 2026) - Scrum Master: Sharad Bhandari
        (25, "F9", "Synced Karaoke Lyrics Engine", "5.1", "Must Have", "Priya (Party Host)",
         "view real-time synchronized karaoke lyrics that highlight and auto-scroll with millisecond accuracy",
         "party guests can read and sing along to playing songs like a dedicated karaoke machine.",
         "- LRC and ELRC timestamp parser parses line and word-level timing markers.\n- Microsecond playback clock synchronizes lyric highlight with zero visible drift.\n- Supports multi-line lyrics with character encodings (UTF-8).",
         5, "Sharad Bhandari", 5, 12),
        (26, "F9", "LRCLIB API & Offline Cache", "5.2", "Must Have", "Tina (Tech-Savvy Archivist)",
         "fetch synchronized lyrics automatically from the open-source LRCLIB REST API and cache them locally",
         "lyrics display instantly on subsequent plays without incurring recurring cellular data traffic.",
         "- REST API client queries LRCLIB by track title, artist name, and duration.\n- Fetched LRC files cached in local SQLite database with AES-128 encryption.\n- Cache hit rate exceeds 95% on repeated library playback.",
         5, "Deepershan Mainali", 5, 10),
        (27, "F2", "Animated Lyrics Glow UI", "5.3", "Must Have", "Priya (Party Host)",
         "interact with an Apple Music-style lyrics interface where the active line glows with an animated gradient",
         "lyrics are effortless to read from a distance across the room during social gatherings.",
         "- Active lyric line displayed in 24pt bold with glowing gradient highlight.\n- Inactive lines smoothly dimmed to 40% opacity with subtle vertical blur.\n- Clicking any past or future lyric line automatically seeks playback to that exact timestamp.",
         5, "Rehanna Manandhar", 5, 12),
        (28, "F3", "Systemd Watchdog & Resiliency", "5.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "configure a Linux systemd watchdog and auto-restart daemon for all Pi audio processes",
         "the headless sound station recovers automatically from unexpected network or buffer crashes.",
         "- Systemd unit file configured with 'Restart=always' and 5-second restart delay.\n- Watchdog ping script verifies audio loop health every 15 seconds.\n- Crash logs written to rotating systemd journal with timestamped stack traces.",
         5, "Kaustuv Acharya", 3, 8),
        (29, "F9", "Manual Lyric Time Offset", "5.5", "Should Have", "Alex (Audiophile Student)",
         "adjust lyric synchronization timing offset by +/-50ms increments to calibrate Bluetooth latency",
         "lyrics remain perfectly aligned even when listening through high-latency Bluetooth headphones.",
         "- Offset slider in lyrics view allows manual adjustments from -2000ms to +2000ms.\n- Offset preference stored per audio output device (phone speaker, Bluetooth, Pi hub).\n- Real-time visual re-alignment without restarting playback.",
         5, "Sharad Bhandari", 2, 4),
        (30, "F5", "Embedded Lyric Fallback", "5.6", "Could Have", "Tina (Tech-Savvy Archivist)",
         "extract synchronized lyrics embedded inside FLAC Vorbis Comment and ID3v2 USLT tags",
         "offline audio files with embedded lyrics display without needing internet connectivity.",
         "- Tag parser checks for USLT, SYLT, and LYRICS Vorbis comments.\n- Embedded lyrics supersede online queries when present.\n- Offline indicator badge displayed on Now Playing screen.",
         5, "Deepershan Mainali", 2, 4),

        # SPRINT 6 (Dec 20 - Dec 26, 2026) - Scrum Master: Deepershan Mainali
        (31, "F10", "Progressive Streaming Buffer", "6.1", "Must Have", "Alex (Audiophile Student)",
         "stream high-bitrate 24-bit 192kHz FLAC audio over fluctuating Wi-Fi using an intelligent ring buffer",
         "playback never stutters or stops when moving between rooms or on weak network signals.",
         "- Ring buffer pre-loads 16MB of audio data ahead of active read pointer.\n- Dynamic buffer starvation detector triggers preemptive burst reads on packet drops.\n- Zero audio dropouts observed across simulated 30% Wi-Fi packet loss test.",
         6, "Sharad Bhandari", 8, 16),
        (32, "F10", "WebDAV & SMB Protocol Client", "6.2", "Must Have", "Tina (Tech-Savvy Archivist)",
         "mount and stream audio from home NAS storage using secure WebDAV and SMBv2/v3 protocols",
         "I can stream my multi-terabyte lossless music archive without filling up my phone storage.",
         "- Native WebDAV and SMBv2/v3 client handles remote directory traversal.\n- Secure credential storage using Android EncryptedSharedPreferences.\n- Streaming pipeline reads chunked byte ranges with HTTP/2 multiplexing.",
         6, "Deepershan Mainali", 5, 12),
        (33, "F2", "Cloud Connection Wizard UI", "6.3", "Must Have", "Nita (Casual Student Listener)",
         "connect to a local network share through a simplified setup dialog with auto-discovery and validation",
         "casual users can link network storage in under one minute without typing raw terminal paths.",
         "- Wizard dialog with fields for Server Host/IP, Port, Username, and Password.\n- 'Test Connection' button verifies credentials and ping before saving.\n- Connection status indicator shows active latency (ms) and throughput.",
         6, "Rehanna Manandhar", 3, 8),
        (34, "F3", "Pi Auto-Mounting Storage Daemon", "6.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "automatically detect and mount external USB drives formatted in NTFS, exFAT, and ext4 on the Pi",
         "plugging a thumb drive into the Pi immediately makes all music tracks playable.",
         "- Udev rule detects USB mass storage insertion and triggers automount script.\n- Automatic filesystem mounting with read-only protection for library safety.\n- Music folder scanned and registered with mDNS audio service.",
         6, "Kaustuv Acharya", 5, 10),
        (35, "F10", "Bandwidth Adaptive Streaming", "6.5", "Should Have", "Ram (Daily Commuter)",
         "automatically throttle buffer download rate when running on metered cellular data",
         "my mobile data plan is conserved without compromising local listening playback.",
         "- Network connectivity monitor detects Cellular vs Wi-Fi interfaces.\n- On cellular, buffer prefetch cap reduced from 16MB to 4MB.\n- User settings toggle: 'Stream lossless on Wi-Fi only'.",
         6, "Deepershan Mainali", 3, 6),
        (36, "F10", "NAS Offline Pinning", "6.6", "Could Have", "Tina (Tech-Savvy Archivist)",
         "pin favorite NAS albums to local device storage with one tap for offline road-trip listening",
         "I can listen to high-resolution tracks when traveling completely off-grid.",
         "- Download manager queues background track downloads over Wi-Fi.\n- Local files cryptographically validated with SHA-256 against NAS source.\n- Offline badge displayed on pinned albums.",
         6, "Rehanna Manandhar", 3, 6),

        # SPRINT 7 (Dec 27, 2026 - Jan 02, 2027) - Scrum Master: Rehanna Manandhar
        (37, "F11", "Zero-Config mDNS Discovery", "7.1", "Must Have", "Priya (Party Host)",
         "discover the Raspberry Pi audio hub automatically on the local Wi-Fi subnet using mDNS Zeroconf",
         "I never have to look up or manually type an IP address to link my phone to the sound system.",
         "- mDNS service discovers '_openaamps._tcp' service on local subnet in under 1.5 seconds.\n- Discovered device metadata includes device name, IP, and supported audio sample rates.\n- Fallback manual IP entry modal provided for complex enterprise subnets.",
         7, "Sharad Bhandari", 5, 10),
        (38, "F11", "WebSocket Real-Time RPC Daemon", "7.2", "Must Have", "Deepershan (Backend Specialist)",
         "send real-time transport commands over WebSocket JSON-RPC with sub-25ms round-trip latency",
         "pressing play, pause, or volume on my phone reflects instantaneously on the Raspberry Pi speaker.",
         "- Lightweight asynchronous WebSocket server running on Pi.\n- Command execution response latency verified under 25 milliseconds.\n- Heartbeat ping/pong ensures immediate detection of network disconnection.",
         7, "Deepershan Mainali", 8, 16),
        (39, "F2", "Device Switcher Modal UI", "7.3", "Must Have", "Nita (Casual Student Listener)",
         "switch between 'This Phone' and 'Raspberry Pi Speaker Hub' from a sleek bottom sheet switcher",
         "I can redirect sound from my headphones to room speakers with a single intuitive tap.",
         "- Bottom sheet modal displays active audio output route with signal strength icon.\n- Animated icon transitions between phone headphones and sound hub.\n- Volume slider in sheet adjusts remote hardware master volume in real time.",
         7, "Rehanna Manandhar", 3, 8),
        (40, "F3", "GPIO Rotary Encoder & OLED", "7.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "display active track title, bitrate, and volume on an SSD1306 OLED and control volume via rotary knob",
         "listeners can adjust volume and see song details directly on the physical hardware box.",
         "- I2C driver drives 128x64 monochrome OLED screen with scrolling track title.\n- Rotary encoder interrupt service routine modulates ALSA mixer volume in 2% steps.\n- Hardware pushbutton click triggers play/pause toggle.",
         7, "Kaustuv Acharya", 5, 12),
        (41, "F11", "Multi-Device State Broadcast", "7.5", "Should Have", "Priya (Party Host)",
         "broadcast active playback track and position to all connected smartphones on the party Wi-Fi",
         "anyone in the room can see what song is playing on their own phone screen.",
         "- Firebase Firestore 'device_states' document emits real-time snapshot listeners.\n- All connected client devices update track progress bar in lockstep.\n- Multi-client conflict resolution: last command timestamp takes precedence.",
         7, "Deepershan Mainali", 3, 6),
        (42, "F3", "Hardware Temperature Monitor", "7.6", "Could Have", "Kaustuv (Embedded Engineer)",
         "monitor Raspberry Pi CPU temperature and throttle display animations if thermal limits exceed 70C",
         "the embedded audio player runs cool and silent inside living room entertainment cabinets.",
         "- Python background loop queries '/sys/class/thermal/thermal_zone0/temp'.\n- Thermal stats logged; OLED display switches to low-power static mode above 70C.\n- CPU fan PWM speed dynamically modulated.",
         7, "Kaustuv Acharya", 2, 4),

        # SPRINT 8 (Jan 03 - Jan 09, 2027) - Scrum Master: Kaustuv Acharya
        (43, "F12", "Seamless Audio Handoff Engine", "8.1", "Must Have", "Alex (Audiophile Student)",
         "transfer active playback between phone headphones and the Pi hub with zero track position loss",
         "I can walk into my home listening to music on my phone and seamlessly continue on room speakers.",
         "- Handoff routine synchronizes millisecond seek position, active queue, and volume.\n- Handoff execution completes in under 350 milliseconds without audible glitches.\n- Playback state transitions gracefully without restarting track from beginning.",
         8, "Sharad Bhandari", 8, 16),
        (44, "F12", "NTP-Lite Clock Synchronization", "8.2", "Must Have", "Priya (Party Host)",
         "synchronize audio rendering clocks across multiple devices within 15 milliseconds using NTP-lite",
         "multiple speakers playing the same song across adjacent rooms do not produce echo or phase delay.",
         "- Lightweight clock synchronization algorithm calculates network propagation jitter.\n- Playback buffer start times scheduled with high-precision POSIX monotonic clock.\n- Measured inter-device audio drift verified below 15ms over 1-hour playback.",
         8, "Deepershan Mainali", 5, 12),
        (45, "F2", "Real-Time FFT Visualizer UI", "8.3", "Must Have", "Alex (Audiophile Student)",
         "watch a 60fps real-time 32-bar audio spectrum visualizer dancing to the music on the playback screen",
         "the visual interface reinforces the acoustic energy and high fidelity of lossless playback.",
         "- Fast Fourier Transform (FFT) algorithm computes 32 frequency bin magnitudes.\n- Flutter custom painter renders animated vertical bars with dynamic peak hold.\n- Zero frame drops; GPU shader overhead remains below 5% on mid-range devices.",
         8, "Rehanna Manandhar", 5, 12),
        (46, "F3", "A2DP Hardware Latency Calibrator", "8.4", "Must Have", "Kaustuv (Embedded Engineer)",
         "measure and calibrate end-to-end Bluetooth and ALSA buffer latency on the Raspberry Pi",
         "synced karaoke lyrics and visualizers match the acoustic sound coming out of physical speakers.",
         "- Acoustic impulse response calibration routine measures hardware propagation delay.\n- Configurable ALSA buffer delay offset applied to the master timestamp clock.\n- Resulting visual-to-audio synchronization error measured under 20ms.",
         8, "Kaustuv Acharya", 5, 10),
        (47, "F13", "Persona Field Usability Testing", "8.5", "Must Have", "Deepershan (Researcher)",
         "conduct qualitative usability testing sessions with 6 students matching our target personas",
         "the team captures empirical feedback, System Usability Scale (SUS) scores, and video testimonials.",
         "- 6 formal testing sessions completed covering Alex, Priya, Tina, Ram, Nita, and Rohan workflows.\n- System Usability Scale (SUS) questionnaire administered to all participants.\n- Average SUS score benchmarked above 85/100 across all usability dimensions.",
         8, "Deepershan Mainali", 5, 10),
        (48, "F13", "Usability Video Demonstration", "8.6", "Should Have", "Rehanna (UX Researcher)",
         "record high-definition demonstration video footage of persona users operating OpenAamps features",
         "the final presentation and supervisor evaluation includes verifiable empirical user testing proof.",
         "- Video recordings captured showing phone UI, Pi hardware box, and speaker output.\n- User interaction clips edited into concise feature walkthrough clips.\n- Video assets formatted for embedding into academic proposal presentation.",
         8, "Rehanna Manandhar", 3, 6),

        # SPRINT 9 (Jan 10 - Jan 16, 2027) - Scrum Master: Sharad Bhandari
        (49, "F14", "Automated Test Suite Verification", "9.1", "Must Have", "Sharad (Lead Engineer)",
         "execute comprehensive automated unit, widget, and integration testing across mobile client and Pi daemons",
         "the codebase achieves over 80% test coverage with zero regressions before final release.",
         "- 45+ automated unit tests cover audio decoders, queue management, and biquad DSP math.\n- Widget tests verify navigation, Now Playing controls, and equalizer UI curves.\n- Integration tests validate end-to-end WebSocket RPC commands with 100% pass rate.",
         9, "Sharad Bhandari", 5, 12),
        (50, "F14", "Network Stress & Security Audit", "9.2", "Must Have", "Deepershan (Backend Specialist)",
         "subject the WebSocket daemon and Firebase Firestore rules to packet drop and penetration tests",
         "the system is resilient against malformed socket payloads and unauthorized cloud data access.",
         "- Network fuzzing test sends 1,000 malformed JSON packets without daemon crash.\n- Firebase security rules verified: users can only read/write their authorized collections.\n- Network credentials stored in AES-256 encrypted storage.",
         9, "Deepershan Mainali", 5, 10),
        (51, "F14", "Single-Command System Installer", "9.3", "Must Have", "Kaustuv (Embedded Engineer)",
         "package all Raspberry Pi daemons into a single reproducible bash installer script",
         "anyone with a fresh Raspberry Pi can install and run the complete audio station in 5 minutes.",
         "- Single bash script 'curl ... | bash' automates ALSA, BlueZ, Python, and systemd setup.\n- Dependencies installed automatically with error rollback handling.\n- Complete installation verified on clean Raspberry Pi OS Lite image.",
         9, "Kaustuv Acharya", 5, 10),
        (52, "F14", "Academic Proposal & Defense Polish", "9.4", "Must Have", "Sharad (Lead Engineer)",
         "review, polish, and finalize the complete academic proposal report, Excel backlog, and presentation",
         "the final submission complies strictly with Softwarica College and Coventry University academic criteria.",
         "- Word proposal text calibrated strictly under 2,000 words with rich infographics.\n- All hyperlinks verified: SharePoint directory, Figma design, Trello board, and GitHub.\n- Final signoff completed by all team members and submitted to supervisor.",
         9, "Sharad Bhandari", 5, 12)
    ]

    # =========================================================================
    # TAB 2: Agile user Story
    # =========================================================================
    ws2 = wb.create_sheet(title="Agine user Story")
    ws2.views.sheetView[0].showGridLines = True

    ws2.merge_cells("A1:C2")
    ws2["A1"] = "LIST OF AGILE USER STORIES - OPENAAMPS"
    ws2["A1"].font = font_title
    ws2["A1"].fill = fill_title
    ws2["A1"].alignment = align_center

    ws2.cell(row=3, column=1, value="S.N.").font = font_tbl_header
    ws2.cell(row=3, column=1).fill = fill_tbl_header
    ws2.cell(row=3, column=1).alignment = align_center
    ws2.cell(row=3, column=1).border = border_header

    ws2.cell(row=3, column=2, value="User Story").font = font_tbl_header
    ws2.cell(row=3, column=2).fill = fill_tbl_header
    ws2.cell(row=3, column=2).alignment = align_center
    ws2.cell(row=3, column=2).border = border_header

    ws2.cell(row=3, column=3, value="Acceptance Criteria").font = font_tbl_header
    ws2.cell(row=3, column=3).fill = fill_tbl_header
    ws2.cell(row=3, column=3).alignment = align_center
    ws2.cell(row=3, column=3).border = border_header

    r = 4
    for item in stories_master:
        sn, fid, fname, sid, prio, persona, need, so_that, criteria, sprint, member, pts, hrs = item
        full_story = f"As {persona}, I need to {need}, so that {so_that}"

        c1 = ws2.cell(row=r, column=1, value=sn)
        c1.font = font_bold_cell
        c1.alignment = align_center
        c1.border = border_all

        c2 = ws2.cell(row=r, column=2, value=full_story)
        c2.font = font_regular
        c2.alignment = align_left
        c2.border = border_all

        c3 = ws2.cell(row=r, column=3, value=criteria)
        c3.font = font_regular
        c3.alignment = align_left
        c3.border = border_all

        if sn % 2 == 0:
            c1.fill = fill_zebra
            c2.fill = fill_zebra
            c3.fill = fill_zebra
        r += 1

    ws2.column_dimensions["A"].width = 8
    ws2.column_dimensions["B"].width = 65
    ws2.column_dimensions["C"].width = 75

    # =========================================================================
    # TAB 3: User Story With Priority
    # =========================================================================
    ws3 = wb.create_sheet(title="User Story With Priority")
    ws3.views.sheetView[0].showGridLines = True

    ws3.merge_cells("A1:H2")
    ws3["A1"] = "AGILE USER STORY WITH PRIORITY MAPPING"
    ws3["A1"].font = font_title
    ws3["A1"].fill = fill_title
    ws3["A1"].alignment = align_center

    ws3_headers = ["Feature ID", "Feature Name", "User Story ID", "Priority", "As a <Type of user / Persona>", "I need to <perform some task>", "So that I can <achieve something>", "Acceptance Criteria"]
    for c_idx, h in enumerate(ws3_headers, start=1):
        cell = ws3.cell(row=3, column=c_idx, value=h)
        cell.font = font_tbl_header
        cell.fill = fill_tbl_header
        cell.alignment = align_center
        cell.border = border_header

    r = 4
    for item in stories_master:
        sn, fid, fname, sid, prio, persona, need, so_that, criteria, sprint, member, pts, hrs = item

        ws3.cell(row=r, column=1, value=fid).alignment = align_center
        ws3.cell(row=r, column=2, value=fname).alignment = align_left
        ws3.cell(row=r, column=3, value=sid).alignment = align_center

        prio_cell = ws3.cell(row=r, column=4, value=prio)
        prio_cell.alignment = align_center
        prio_cell.font = font_bold_cell
        if prio == "Must Have":
            prio_cell.fill = fill_high
        elif prio == "Should Have":
            prio_cell.fill = fill_med
        else:
            prio_cell.fill = fill_low

        ws3.cell(row=r, column=5, value=persona).alignment = align_left
        ws3.cell(row=r, column=6, value=need).alignment = align_left
        ws3.cell(row=r, column=7, value=so_that).alignment = align_left
        ws3.cell(row=r, column=8, value=criteria).alignment = align_left

        for c_idx in range(1, 9):
            ws3.cell(row=r, column=c_idx).border = border_all
            if c_idx != 4:
                ws3.cell(row=r, column=c_idx).font = font_regular if c_idx not in [1, 3] else font_bold_cell
                if sn % 2 == 0:
                    ws3.cell(row=r, column=c_idx).fill = fill_zebra
        r += 1

    ws3.column_dimensions["A"].width = 12
    ws3.column_dimensions["B"].width = 24
    ws3.column_dimensions["C"].width = 14
    ws3.column_dimensions["D"].width = 14
    ws3.column_dimensions["E"].width = 26
    ws3.column_dimensions["F"].width = 45
    ws3.column_dimensions["G"].width = 45
    ws3.column_dimensions["H"].width = 65

    # =========================================================================
    # TAB 4: User Story Priority Hierarchy
    # =========================================================================
    ws4 = wb.create_sheet(title="User Story Priority Hierarchy")
    ws4.views.sheetView[0].showGridLines = True

    ws4.merge_cells("A1:G2")
    ws4["A1"] = "AGILE USER STORY - MOSCOW PRIORITY HIERARCHY"
    ws4["A1"].font = font_title
    ws4["A1"].fill = fill_title
    ws4["A1"].alignment = align_center

    ws4_headers = ["Feature ID", "User Story ID", "MoSCoW Priority", "As a <Persona User>", "I need to <perform some task>", "So that I can <achieve something>", "Acceptance Criteria"]
    for c_idx, h in enumerate(ws4_headers, start=1):
        cell = ws4.cell(row=3, column=c_idx, value=h)
        cell.font = font_tbl_header
        cell.fill = fill_tbl_header
        cell.alignment = align_center
        cell.border = border_header

    # Sort stories by MoSCoW: Must Have, Should Have, Could Have, Won't Have
    priority_order = {"Must Have": 1, "Should Have": 2, "Could Have": 3, "Won't Have": 4}
    sorted_stories = sorted(stories_master, key=lambda x: (priority_order.get(x[4], 5), x[9], x[0]))

    r = 4
    current_group = None
    for item in sorted_stories:
        sn, fid, fname, sid, prio, persona, need, so_that, criteria, sprint, member, pts, hrs = item

        # Group banner
        if prio != current_group:
            current_group = prio
            ws4.merge_cells(start_row=r, start_column=1, end_row=r, end_column=7)
            banner = ws4.cell(row=r, column=1, value=f"--- {prio.upper()} USER STORIES ---")
            banner.font = font_sec
            if prio == "Must Have":
                banner.fill = fill_must
            elif prio == "Should Have":
                banner.fill = fill_should
            elif prio == "Could Have":
                banner.fill = fill_could
            else:
                banner.fill = fill_wont
            banner.alignment = align_center
            r += 1

        ws4.cell(row=r, column=1, value=fid).alignment = align_center
        ws4.cell(row=r, column=2, value=sid).alignment = align_center

        prio_c = ws4.cell(row=r, column=3, value=prio)
        prio_c.alignment = align_center
        prio_c.font = font_bold_cell
        if prio == "Must Have":
            prio_c.fill = fill_high
        elif prio == "Should Have":
            prio_c.fill = fill_med
        else:
            prio_c.fill = fill_low

        ws4.cell(row=r, column=4, value=persona).alignment = align_left
        ws4.cell(row=r, column=5, value=need).alignment = align_left
        ws4.cell(row=r, column=6, value=so_that).alignment = align_left
        ws4.cell(row=r, column=7, value=criteria).alignment = align_left

        for c_idx in range(1, 8):
            ws4.cell(row=r, column=c_idx).border = border_all
            if c_idx != 3:
                ws4.cell(row=r, column=c_idx).font = font_regular if c_idx not in [1, 2] else font_bold_cell
        r += 1

    ws4.column_dimensions["A"].width = 12
    ws4.column_dimensions["B"].width = 14
    ws4.column_dimensions["C"].width = 16
    ws4.column_dimensions["D"].width = 26
    ws4.column_dimensions["E"].width = 45
    ws4.column_dimensions["F"].width = 45
    ws4.column_dimensions["G"].width = 65

    # =========================================================================
    # TAB 5: User Story Map Board
    # =========================================================================
    ws5 = wb.create_sheet(title="User Story Map Board")
    ws5.views.sheetView[0].showGridLines = True

    ws5.merge_cells("A1:H2")
    ws5["A1"] = "AGILE USER STORY MAP BOARD - EPICS & WALKING SKELETON"
    ws5["A1"].font = font_title
    ws5["A1"].fill = fill_title
    ws5["A1"].alignment = align_center

    epics = [
        "Epic 1: Bit-Perfect Core & Decoders",
        "Epic 2: Virtual Concert & Telemetry",
        "Epic 3: Multi-Device Jamming & Bluetooth",
        "Epic 4: 10-Band Biquad DSP Equalizer",
        "Epic 5: Synced Karaoke Lyrics Engine",
        "Epic 6: Cloud Storage (WebDAV/SMB)",
        "Epic 7: Firebase State Sync & Auth"
    ]

    ws5.cell(row=3, column=1, value="Sprint / Release").font = font_tbl_header
    ws5.cell(row=3, column=1).fill = fill_tbl_header
    ws5.cell(row=3, column=1).alignment = align_center
    ws5.cell(row=3, column=1).border = border_header

    for c_idx, ep in enumerate(epics, start=2):
        cell = ws5.cell(row=3, column=c_idx, value=ep)
        cell.font = font_tbl_header
        cell.fill = fill_tbl_header_alt
        cell.alignment = align_center
        cell.border = border_header

    # Map user stories into grid cells
    sprint_epic_map = {s: {e: [] for e in range(1, 8)} for s in range(1, 10)}
    # Assign each story to an epic index 1-7
    for item in stories_master:
        sn, fid, fname, sid, prio, persona, need, so_that, criteria, sprint, member, pts, hrs = item
        # map feature ID to epic
        if fid in ["F1", "F4"]:
            ep_idx = 1
        elif fid in ["F7"]:
            ep_idx = 2
        elif fid in ["F3", "F11"]:
            ep_idx = 3
        elif fid in ["F8"]:
            ep_idx = 4
        elif fid in ["F9"]:
            ep_idx = 5
        elif fid in ["F10", "F5"]:
            ep_idx = 6
        elif fid in ["F6", "F12", "F13", "F14", "F2"]:
            ep_idx = 7
        else:
            ep_idx = 1
        sprint_epic_map[sprint][ep_idx].append(f"[US-{sid}] {persona.split()[0]}: {need[:35]}...")

    r = 4
    for s in range(1, 10):
        c1 = ws5.cell(row=r, column=1, value=f"Sprint {s}")
        c1.font = font_bold_cell
        c1.fill = fill_sec
        c1.alignment = align_center
        c1.border = border_all

        for ep_idx in range(1, 8):
            stories_in_cell = sprint_epic_map[s][ep_idx]
            val = "\n".join(stories_in_cell) if stories_in_cell else "-"
            cell = ws5.cell(row=r, column=ep_idx + 1, value=val)
            cell.font = font_regular if val != "-" else font_italic
            cell.alignment = align_left if val != "-" else align_center
            cell.border = border_all
            if s % 2 == 0:
                cell.fill = fill_zebra
        ws5.row_dimensions[r].height = 45
        r += 1

    ws5.column_dimensions["A"].width = 16
    for c_idx in range(2, 9):
        ws5.column_dimensions[get_column_letter(c_idx)].width = 28

    # =========================================================================
    # TAB 6: Agile Release Plan
    # =========================================================================
    ws6 = wb.create_sheet(title="Agile Release Plan")
    ws6.views.sheetView[0].showGridLines = True

    ws6.merge_cells("A1:I2")
    ws6["A1"] = "AGILE 9-WEEK RELEASE PLAN - OPENAAMPS"
    ws6["A1"].font = font_title
    ws6["A1"].fill = fill_title
    ws6["A1"].alignment = align_center

    ws6_headers = ["AT RISK", "SPRINT", "USER STORY NAME & ID", "FEATURE TYPE", "START DATE", "FINISH DATE", "DURATION (Hours)", "STORY POINTS", "STATUS"]
    for c_idx, h in enumerate(ws6_headers, start=1):
        cell = ws6.cell(row=3, column=c_idx, value=h)
        cell.font = font_tbl_header
        cell.fill = fill_tbl_header
        cell.alignment = align_center
        cell.border = border_header

    # Sprint start dates (Sprint 1 starts Nov 15, 2026)
    sprint_dates = {
        1: ("15/11/2026", "21/11/2026"),
        2: ("22/11/2026", "28/11/2026"),
        3: ("29/11/2026", "05/12/2026"),
        4: ("06/12/2026", "12/12/2026"),
        5: ("13/12/2026", "19/12/2026"),
        6: ("20/12/2026", "26/12/2026"),
        7: ("27/12/2026", "02/01/2027"),
        8: ("03/01/2027", "09/01/2027"),
        9: ("10/01/2027", "16/01/2027"),
    }

    r = 4
    for item in stories_master:
        sn, fid, fname, sid, prio, persona, need, so_that, criteria, sprint, member, pts, hrs = item
        start_d, end_d = sprint_dates[sprint]

        ws6.cell(row=r, column=1, value="No").alignment = align_center
        ws6.cell(row=r, column=2, value=sprint).alignment = align_center
        ws6.cell(row=r, column=3, value=f"US-{sid}: {need[:40]}...").alignment = align_left
        ws6.cell(row=r, column=4, value=fname).alignment = align_left
        ws6.cell(row=r, column=5, value=start_d).alignment = align_center
        ws6.cell(row=r, column=6, value=end_d).alignment = align_center
        ws6.cell(row=r, column=7, value=hrs).alignment = align_center
        ws6.cell(row=r, column=8, value=pts).alignment = align_center
        
        status_c = ws6.cell(row=r, column=9, value="Completed" if sprint <= 2 else "Planned")
        status_c.alignment = align_center
        status_c.font = font_bold_cell
        if sprint <= 2:
            status_c.fill = fill_low
        else:
            status_c.fill = fill_zebra

        for c_idx in range(1, 10):
            ws6.cell(row=r, column=c_idx).border = border_all
            if c_idx not in [2, 7, 8, 9]:
                ws6.cell(row=r, column=c_idx).font = font_regular
            else:
                ws6.cell(row=r, column=c_idx).font = font_bold_cell
            if sn % 2 == 0 and c_idx != 9:
                ws6.cell(row=r, column=c_idx).fill = fill_zebra
        r += 1

    # Add Summary Row with Formulas
    ws6.merge_cells(start_row=r, start_column=1, end_row=r, end_column=6)
    tot_label = ws6.cell(row=r, column=1, value="TOTALS (STORY POINTS & ESTIMATED HOURS):")
    tot_label.font = font_sec
    tot_label.fill = fill_sec
    tot_label.alignment = align_right

    c_hrs = ws6.cell(row=r, column=7, value=f"=SUM(G4:G{r-1})")
    c_hrs.font = font_sec
    c_hrs.fill = fill_sec
    c_hrs.alignment = align_center

    c_pts = ws6.cell(row=r, column=8, value=f"=SUM(H4:H{r-1})")
    c_pts.font = font_sec
    c_pts.fill = fill_sec
    c_pts.alignment = align_center

    c_stat = ws6.cell(row=r, column=9, value="9 Sprints")
    c_stat.font = font_sec
    c_stat.fill = fill_sec
    c_stat.alignment = align_center

    for c_idx in range(1, 10):
        ws6.cell(row=r, column=c_idx).border = border_header

    ws6.column_dimensions["A"].width = 10
    ws6.column_dimensions["B"].width = 10
    ws6.column_dimensions["C"].width = 46
    ws6.column_dimensions["D"].width = 24
    ws6.column_dimensions["E"].width = 14
    ws6.column_dimensions["F"].width = 14
    ws6.column_dimensions["G"].width = 16
    ws6.column_dimensions["H"].width = 14
    ws6.column_dimensions["I"].width = 14

    # =========================================================================
    # SPRINT BACKLOG GENERATOR FOR ALL 9 WEEKS
    # =========================================================================
    sprint_metadata = {
        1: {
            "dates": "Week 1: November 15, 2026 - November 21, 2026",
            "sm": "Sharad Bhandari (Developer / Mobile Systems Lead)",
            "goal": "Scaffold Clean Architecture, define WebSocket schemas, baseline Pi OS Lite, and publish Figma design system."
        },
        2: {
            "dates": "Week 2: November 22, 2026 - November 28, 2026",
            "sm": "Deepershan Mainali (Developer / Backend)",
            "goal": "Direct AAudio bit-perfect engine, local SQLite tag indexing, I2S DAC clock tuning, and Firebase Firestore collection setup."
        },
        3: {
            "dates": "Week 3: November 29, 2026 - December 05, 2026",
            "sm": "Rehanna Manandhar (Developer / UI-UX)",
            "goal": "Android foreground service notification, circular queue shuffle, interactive Now Playing sheet, and Bluetooth A2DP Sink daemon."
        },
        4: {
            "dates": "Week 4: December 06, 2026 - December 12, 2026",
            "sm": "Kaustuv Acharya (Developer / Embedded & DSP)",
            "goal": "10-band C++ biquad IIR DSP equalizer, Bezier curve UI, Pi LADSPA equalizer plugin, and bass-boost limiter."
        },
        5: {
            "dates": "Week 5: December 13, 2026 - December 19, 2026",
            "sm": "Sharad Bhandari (Developer / Mobile Systems Lead)",
            "goal": "Real-time synchronized karaoke lyrics, LRCLIB REST query & cache, animated lyrics glow UI, and systemd watchdog resiliency."
        },
        6: {
            "dates": "Week 6: December 20, 2026 - December 26, 2026",
            "sm": "Deepershan Mainali (Developer / Backend)",
            "goal": "16MB progressive streaming ring buffer, WebDAV & SMBv2/v3 storage client, cloud connection wizard, and USB auto-mounting daemon."
        },
        7: {
            "dates": "Week 7: December 27, 2026 - January 02, 2027",
            "sm": "Rehanna Manandhar (Developer / UI-UX)",
            "goal": "Zero-config mDNS Zeroconf discovery, WebSocket JSON-RPC transport daemon, device switcher modal, and OLED & rotary encoder control."
        },
        8: {
            "dates": "Week 8: January 03, 2027 - January 09, 2027",
            "sm": "Kaustuv Acharya (Developer / Embedded & DSP)",
            "goal": "Sub-350ms seamless audio handoff, NTP-lite clock synchronization (<15ms), 60fps FFT spectrum visualizer, and persona field usability testing."
        },
        9: {
            "dates": "Week 9: January 10, 2027 - January 16, 2027",
            "sm": "Sharad Bhandari (Developer / Mobile Systems Lead)",
            "goal": "Automated unit & integration testing (>80% coverage), network stress & security audit, single-command system installer, and final proposal polish."
        }
    }

    member_roles = {
        "Sharad Bhandari": "Sharad Bhandari (Developer / Mobile Systems Lead)",
        "Deepershan Mainali": "Deepershan Mainali (Developer / Backend)",
        "Rehanna Manandhar": "Rehanna Manandhar (Developer / UI-UX)",
        "Kaustuv Acharya": "Kaustuv Acharya (Developer / Embedded & DSP)"
    }

    import re

    # Generate sheets for all 9 sprints
    for s_num in range(1, 10):
        s_meta = sprint_metadata[s_num]
        ws_sp = wb.create_sheet(title=f"Sprint {s_num} Backlog")
        ws_sp.views.sheetView[0].showGridLines = True

        ws_sp.merge_cells("A1:K2")
        ws_sp["A1"] = f"AGILE SPRINT {s_num} BACKLOG & DAILY TASK BURNDOWN LOG"
        ws_sp["A1"].font = font_title
        ws_sp["A1"].fill = fill_title
        ws_sp["A1"].alignment = align_center

        meta_rows = [
            ("Sprint Number:", f"Sprint {s_num} ({s_meta['dates']})"),
            ("Scrum Master:", f"{s_meta['sm']} - Rotates Weekly across Student Dev Team"),
            ("Sprint Goal:", s_meta["goal"]),
            ("Product Owner:", "Sandis Prajapati / Manoj Shrestha (Academic Supervisors - Excluded from Student Dev Team)")
        ]

        r = 3
        for label, val in meta_rows:
            ws_sp.cell(row=r, column=1, value=label).font = font_sub
            ws_sp.merge_cells(start_row=r, start_column=3, end_row=r, end_column=11)
            ws_sp.cell(row=r, column=3, value=val).font = font_regular
            r += 1

        r += 1
        sp_headers = ["BACKLOG TASK & ID", "STORY POINTS", "ASSIGNED TO", "STATUS", "ESTIMATE (Hrs)", "DAY 1", "DAY 2", "DAY 3", "DAY 4", "DAY 5", "LOGGED (Hrs)"]
        for c_idx, h in enumerate(sp_headers, start=1):
            cell = ws_sp.cell(row=r, column=c_idx, value=h)
            cell.font = font_tbl_header
            cell.fill = fill_tbl_header
            cell.alignment = align_center
            cell.border = border_header

        data_start_r = r + 1
        r += 1

        if s_num == 1:
            # Sprint 1 has actual demo hours
            sprint_1_tasks = [
                ("header", "User Story #1.1: Mobile Clean Architecture & BLoC Scaffolding", 5, "", "Completed", 12),
                ("subtask", "Scaffold presentation, domain, and data layer folders", 2, "Sharad Bhandari (Developer / Mobile Systems Lead)", "Done", 4, 4, 2, 0, 0, 0),
                ("subtask", "Configure analysis_options.yaml with strict linter rules", 1, "Sharad Bhandari (Developer / Mobile Systems Lead)", "Done", 3, 2, 1, 0, 0, 0),
                ("subtask", "Implement core BLoC state observers and logging middleware", 1, "Sharad Bhandari (Developer / Mobile Systems Lead)", "Done", 3, 0, 2, 1, 0, 0),
                ("subtask", "Establish unit testing harness and initial mock tests", 1, "Sharad Bhandari (Developer / Mobile Systems Lead)", "Done", 2, 0, 0, 1, 1, 0),

                ("header", "User Story #1.2: JSON-RPC 2.0 & WebSocket Protocol Definition", 3, "", "Completed", 8),
                ("subtask", "Draft JSON-RPC 2.0 payload specifications for playback actions", 1, "Deepershan Mainali (Developer / Backend)", "Done", 3, 2, 1, 0, 0, 0),
                ("subtask", "Define WebSocket handshake and heartbeat message schemas", 1, "Deepershan Mainali (Developer / Backend)", "Done", 3, 0, 2, 1, 0, 0),
                ("subtask", "Validate schemas using Python jsonschema validator", 1, "Deepershan Mainali (Developer / Backend)", "Done", 2, 0, 0, 1, 1, 0),

                ("header", "User Story #1.3: Material 3 Design System & Figma UI Tokens", 5, "", "Completed", 12),
                ("subtask", "Construct 60-30-10 dark-mode color palette tokens in Figma", 2, "Rehanna Manandhar (Developer / UI-UX)", "Done", 4, 3, 1, 0, 0, 0),
                ("subtask", "Design atomic component library (buttons, cards, sliders)", 2, "Rehanna Manandhar (Developer / UI-UX)", "Done", 5, 0, 3, 2, 0, 0),
                ("subtask", "Export ThemeData assets and hex codes for Flutter implementation", 1, "Rehanna Manandhar (Developer / UI-UX)", "Done", 3, 0, 0, 2, 1, 0),

                ("header", "User Story #1.4: Raspberry Pi OS Lite Baseline & ALSA Setup", 3, "", "Completed", 8),
                ("subtask", "Flash 64-bit Raspberry Pi OS Lite and configure SSH keys", 1, "Kaustuv Acharya (Developer / Embedded & DSP)", "Done", 2, 2, 0, 0, 0, 0),
                ("subtask", "Configure static IP, mDNS hostname 'openaamps-hub.local'", 1, "Kaustuv Acharya (Developer / Embedded & DSP)", "Done", 3, 0, 2, 1, 0, 0),
                ("subtask", "Test ALSA PCM devices using speaker-test and aplay utilities", 1, "Kaustuv Acharya (Developer / Embedded & DSP)", "Done", 3, 0, 0, 1, 2, 0),

                ("header", "User Story #1.5: 15-Question Primary Research Survey Distribution", 3, "", "Completed", 6),
                ("subtask", "Draft 15 survey questions covering ads, cost, and sound quality", 1.5, "Deepershan Mainali (Developer / Backend)", "Done", 3, 2, 1, 0, 0, 0),
                ("subtask", "Distribute Google Form across student cohort and gather 60 responses", 1.5, "Deepershan Mainali (Developer / Backend)", "Done", 3, 0, 0, 1, 1, 1),

                ("header", "User Story #1.6: 6 User Personas & Journey Mapping", 2, "", "Completed", 5),
                ("subtask", "Analyze survey responses and define 6 listener archetypes", 1, "Rehanna Manandhar (Developer / UI-UX)", "Done", 2.5, 2, 0.5, 0, 0, 0),
                ("subtask", "Design visual persona cards in Canva and export high-res PNGs", 1, "Rehanna Manandhar (Developer / UI-UX)", "Done", 2.5, 0, 1, 1, 0.5, 0),
            ]

            for task_info in sprint_1_tasks:
                if task_info[0] == "header":
                    ws_sp.cell(row=r, column=1, value=task_info[1]).font = font_sec
                    ws_sp.cell(row=r, column=1).fill = fill_sec

                    ws_sp.cell(row=r, column=2, value=task_info[2]).alignment = align_center
                    ws_sp.cell(row=r, column=2).font = font_sec
                    ws_sp.cell(row=r, column=2).fill = fill_sec

                    ws_sp.cell(row=r, column=3, value=task_info[3]).fill = fill_sec

                    ws_sp.cell(row=r, column=4, value=task_info[4]).alignment = align_center
                    ws_sp.cell(row=r, column=4).font = font_sec
                    ws_sp.cell(row=r, column=4).fill = fill_sec

                    ws_sp.cell(row=r, column=5, value=task_info[5]).alignment = align_center
                    ws_sp.cell(row=r, column=5).font = font_sec
                    ws_sp.cell(row=r, column=5).fill = fill_sec

                    for c_idx in range(6, 12):
                        ws_sp.cell(row=r, column=c_idx).fill = fill_sec
                        ws_sp.cell(row=r, column=c_idx).border = border_all
                    for c_idx in range(1, 6):
                        ws_sp.cell(row=r, column=c_idx).border = border_all
                else:
                    _, tname, pts, assignee, stat, est, d1, d2, d3, d4, d5 = task_info
                    ws_sp.cell(row=r, column=1, value=f"   {tname}").alignment = align_left
                    ws_sp.cell(row=r, column=1).font = font_regular

                    ws_sp.cell(row=r, column=2, value=pts).alignment = align_center
                    ws_sp.cell(row=r, column=2).font = font_regular

                    ws_sp.cell(row=r, column=3, value=assignee).alignment = align_center
                    ws_sp.cell(row=r, column=3).font = font_bold_cell

                    ws_sp.cell(row=r, column=4, value=stat).alignment = align_center
                    ws_sp.cell(row=r, column=4).font = font_bold_cell
                    ws_sp.cell(row=r, column=4).fill = fill_low

                    ws_sp.cell(row=r, column=5, value=est).alignment = align_center
                    ws_sp.cell(row=r, column=5).font = font_regular

                    ws_sp.cell(row=r, column=6, value=d1).alignment = align_center
                    ws_sp.cell(row=r, column=7, value=d2).alignment = align_center
                    ws_sp.cell(row=r, column=8, value=d3).alignment = align_center
                    ws_sp.cell(row=r, column=9, value=d4).alignment = align_center
                    ws_sp.cell(row=r, column=10, value=d5).alignment = align_center
                    ws_sp.cell(row=r, column=11, value=f"=SUM(F{r}:J{r})").alignment = align_center
                    ws_sp.cell(row=r, column=11).font = font_bold_cell

                    for c_idx in range(1, 12):
                        ws_sp.cell(row=r, column=c_idx).border = border_all
                        if c_idx >= 6 and c_idx <= 10:
                            ws_sp.cell(row=r, column=c_idx).font = font_regular
                r += 1

            # Sprint 1 Total Row
            ws_sp.cell(row=r, column=1, value="SPRINT 1 TOTALS:").font = font_tbl_header
            ws_sp.cell(row=r, column=1).fill = fill_tbl_header
            ws_sp.cell(row=r, column=1).alignment = align_right

            ws_sp.cell(row=r, column=2, value=21).font = font_tbl_header
            ws_sp.cell(row=r, column=2).fill = fill_tbl_header
            ws_sp.cell(row=r, column=2).alignment = align_center

            ws_sp.cell(row=r, column=3, value="4 Members").font = font_tbl_header
            ws_sp.cell(row=r, column=3).fill = fill_tbl_header
            ws_sp.cell(row=r, column=3).alignment = align_center

            ws_sp.cell(row=r, column=4, value="100% Done").font = font_tbl_header
            ws_sp.cell(row=r, column=4).fill = fill_tbl_header
            ws_sp.cell(row=r, column=4).alignment = align_center

            ws_sp.cell(row=r, column=5, value=51).font = font_tbl_header
            ws_sp.cell(row=r, column=5).fill = fill_tbl_header
            ws_sp.cell(row=r, column=5).alignment = align_center

            for c_idx in range(6, 12):
                cell = ws_sp.cell(row=r, column=c_idx, value=f"=SUM({get_column_letter(c_idx)}{data_start_r}:{get_column_letter(c_idx)}{r-1})")
                cell.font = font_tbl_header
                cell.fill = fill_tbl_header
                cell.alignment = align_center
                cell.border = border_header
            for c_idx in range(1, 6):
                ws_sp.cell(row=r, column=c_idx).border = border_header
        else:
            # Sprints 2 through 9: Generated from stories_master with blank Day 1-5 for manual logging
            s_stories = [st for st in stories_master if st[9] == s_num]
            total_sprint_pts = sum(st[11] for st in s_stories)
            total_sprint_est = sum(st[12] for st in s_stories)

            for st in s_stories:
                sn, fid, fname, sid, prio, persona, need, so_that, criteria, sprint, member, pts, hrs = st
                assignee_formatted = member_roles.get(member, f"{member} (Developer)")

                # Story Header Row
                ws_sp.cell(row=r, column=1, value=f"User Story #{sid}: {fname}").font = font_sec
                ws_sp.cell(row=r, column=1).fill = fill_sec

                ws_sp.cell(row=r, column=2, value=pts).alignment = align_center
                ws_sp.cell(row=r, column=2).font = font_sec
                ws_sp.cell(row=r, column=2).fill = fill_sec

                ws_sp.cell(row=r, column=3, value=assignee_formatted).alignment = align_center
                ws_sp.cell(row=r, column=3).font = font_sec
                ws_sp.cell(row=r, column=3).fill = fill_sec

                ws_sp.cell(row=r, column=4, value="Ready").alignment = align_center
                ws_sp.cell(row=r, column=4).font = font_sec
                ws_sp.cell(row=r, column=4).fill = fill_sec

                ws_sp.cell(row=r, column=5, value=hrs).alignment = align_center
                ws_sp.cell(row=r, column=5).font = font_sec
                ws_sp.cell(row=r, column=5).fill = fill_sec

                for c_idx in range(6, 12):
                    ws_sp.cell(row=r, column=c_idx).fill = fill_sec
                    ws_sp.cell(row=r, column=c_idx).border = border_all
                for c_idx in range(1, 6):
                    ws_sp.cell(row=r, column=c_idx).border = border_all
                r += 1

                # Parse acceptance criteria into subtasks
                raw_lines = [ln.strip() for ln in criteria.split("\n") if ln.strip()]
                subtasks = []
                for ln in raw_lines:
                    clean = re.sub(r'^[-\u2022*]\s*', '', ln).strip()
                    if clean:
                        subtasks.append(clean)
                if not subtasks:
                    subtasks = [f"Implement and verify {fname} core logic", f"Execute automated unit testing for {fname}"]

                num_sub = len(subtasks)
                sub_pts = round(pts / num_sub, 1) if num_sub > 1 else pts
                sub_est = round(hrs / num_sub, 1) if num_sub > 1 else hrs

                for s_task in subtasks:
                    ws_sp.cell(row=r, column=1, value=f"   {s_task}").alignment = align_left
                    ws_sp.cell(row=r, column=1).font = font_regular

                    ws_sp.cell(row=r, column=2, value=sub_pts).alignment = align_center
                    ws_sp.cell(row=r, column=2).font = font_regular

                    ws_sp.cell(row=r, column=3, value=assignee_formatted).alignment = align_center
                    ws_sp.cell(row=r, column=3).font = font_bold_cell

                    ws_sp.cell(row=r, column=4, value="To Do").alignment = align_center
                    ws_sp.cell(row=r, column=4).font = font_bold_cell
                    ws_sp.cell(row=r, column=4).fill = fill_low

                    ws_sp.cell(row=r, column=5, value=sub_est).alignment = align_center
                    ws_sp.cell(row=r, column=5).font = font_regular

                    # Day 1 - Day 5 blank for manual student time logging
                    for day_col in range(6, 11):
                        ws_sp.cell(row=r, column=day_col, value=None).alignment = align_center
                        ws_sp.cell(row=r, column=day_col).font = font_regular

                    # Logged hours formula
                    ws_sp.cell(row=r, column=11, value=f"=SUM(F{r}:J{r})").alignment = align_center
                    ws_sp.cell(row=r, column=11).font = font_bold_cell

                    for c_idx in range(1, 12):
                        ws_sp.cell(row=r, column=c_idx).border = border_all
                    r += 1

            # Sprint Summary Row
            ws_sp.cell(row=r, column=1, value=f"SPRINT {s_num} TOTALS:").font = font_tbl_header
            ws_sp.cell(row=r, column=1).fill = fill_tbl_header
            ws_sp.cell(row=r, column=1).alignment = align_right

            ws_sp.cell(row=r, column=2, value=total_sprint_pts).font = font_tbl_header
            ws_sp.cell(row=r, column=2).fill = fill_tbl_header
            ws_sp.cell(row=r, column=2).alignment = align_center

            ws_sp.cell(row=r, column=3, value="4 Members").font = font_tbl_header
            ws_sp.cell(row=r, column=3).fill = fill_tbl_header
            ws_sp.cell(row=r, column=3).alignment = align_center

            ws_sp.cell(row=r, column=4, value="To Do").font = font_tbl_header
            ws_sp.cell(row=r, column=4).fill = fill_tbl_header
            ws_sp.cell(row=r, column=4).alignment = align_center

            ws_sp.cell(row=r, column=5, value=total_sprint_est).font = font_tbl_header
            ws_sp.cell(row=r, column=5).fill = fill_tbl_header
            ws_sp.cell(row=r, column=5).alignment = align_center

            for c_idx in range(6, 12):
                cell = ws_sp.cell(row=r, column=c_idx, value=f"=SUM({get_column_letter(c_idx)}{data_start_r}:{get_column_letter(c_idx)}{r-1})")
                cell.font = font_tbl_header
                cell.fill = fill_tbl_header
                cell.alignment = align_center
                cell.border = border_header
            for c_idx in range(1, 6):
                ws_sp.cell(row=r, column=c_idx).border = border_header

        # Column dimensions for each sprint sheet
        ws_sp.column_dimensions["A"].width = 54
        ws_sp.column_dimensions["B"].width = 14
        ws_sp.column_dimensions["C"].width = 48
        ws_sp.column_dimensions["D"].width = 14
        ws_sp.column_dimensions["E"].width = 14
        for c_idx in range(6, 12):
            ws_sp.column_dimensions[get_column_letter(c_idx)].width = 11

    # Save workbook
    out_dir = r"d:\Code\Projects\raspberry-pi-music-player\documentation\sheets"
    out_path = os.path.join(out_dir, "OpenAamps_Agile_Project_Backlog.xlsx")
    wb.save(out_path)
    print(f"Successfully generated: {out_path}")

    # Also save to docs/college-documents/
    college_dir = r"d:\Code\Projects\raspberry-pi-music-player\docs\college-documents"
    if os.path.exists(college_dir):
        college_out = os.path.join(college_dir, "OpenAamps_Agile_Project_Backlog.xlsx")
        wb.save(college_out)
        print(f"Successfully duplicated to: {college_out}")

    # Also save to documentation/submission/READY_FOR_SUBMISSION
    sub_dir = r"d:\Code\Projects\raspberry-pi-music-player\documentation\submission\READY_FOR_SUBMISSION"
    os.makedirs(sub_dir, exist_ok=True)
    sub_out = os.path.join(sub_dir, "OpenAamps_Agile_Project_Backlog.xlsx")
    wb.save(sub_out)
    print(f"Successfully duplicated to: {sub_out}")

if __name__ == "__main__":
    build_agile_backlog_workbook()
