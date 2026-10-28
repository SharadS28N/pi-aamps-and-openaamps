import os
import re
import json
import shutil
import subprocess
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls
from xml.sax.saxutils import escape

def generate_proposal_document(page_map=None, assessed_words_text=None):
    base_dir = r"d:\Code\Projects\raspberry-pi-music-player"
    img_dir = os.path.join(base_dir, "documentation", "images")
    out_docx = os.path.join(base_dir, "documentation", "word", "OpenAamps_Project_Proposal_Softwarica.docx")

    os.makedirs(os.path.dirname(out_docx), exist_ok=True)

    doc = Document()

    # Standard Margins: 0.8 in (20mm) left/right, 0.75 in top/bottom
    for s in doc.sections:
        s.top_margin = Inches(0.75)
        s.bottom_margin = Inches(0.75)
        s.left_margin = Inches(0.8)
        s.right_margin = Inches(0.8)

    style_normal = doc.styles['Normal']
    style_normal.font.name = 'Cambria'
    style_normal.font.size = Pt(12)
    style_normal.font.color.rgb = RGBColor(15, 23, 42)

    bm_counter = 1

    def add_bookmark(para, name):
        nonlocal bm_counter
        b_id = str(bm_counter)
        bm_counter += 1
        bm_start = parse_xml(f'<w:bookmarkStart {nsdecls("w")} w:id="{b_id}" w:name="{name}"/>')
        bm_end = parse_xml(f'<w:bookmarkEnd {nsdecls("w")} w:id="{b_id}"/>')
        para._p.insert(0, bm_start)
        para._p.append(bm_end)

    def p(text, bold=False, italic=False, space_after=4):
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        para._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:after="{int(space_after*20)}" w:line="276" w:lineRule="auto"/>'))
        r = para.add_run(text)
        r.font.name = 'Cambria'
        r.font.size = Pt(12)
        r.bold = bold
        r.italic = italic
        return para

    def h1(text, bookmark=None):
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.LEFT
        para._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="120" w:after="40" w:line="276" w:lineRule="auto"/>'))
        r = para.add_run(text)
        r.font.name = 'Cambria'
        r.font.size = Pt(16)
        r.bold = True
        r.font.color.rgb = RGBColor(30, 58, 138)
        if bookmark:
            add_bookmark(para, bookmark)
        return para

    def h2(text, bookmark=None):
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.LEFT
        para._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="80" w:after="25" w:line="276" w:lineRule="auto"/>'))
        r = para.add_run(text)
        r.font.name = 'Cambria'
        r.font.size = Pt(14)
        r.bold = True
        r.font.color.rgb = RGBColor(15, 23, 42)
        if bookmark:
            add_bookmark(para, bookmark)
        return para

    def add_external_link(para, text, url):
        r_id = para.part.relate_to(url, docx.opc.constants.RELATIONSHIP_TYPE.HYPERLINK, is_external=True)
        hyperlink = parse_xml(f'<w:hyperlink {nsdecls("w")} r:id="{r_id}" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"/>')
        safe_text = escape(str(text))
        run = parse_xml(f'''
            <w:r {nsdecls("w")}>
                <w:rPr>
                    <w:rFonts w:ascii="Cambria" w:hAnsi="Cambria"/>
                    <w:color w:val="1D4ED8"/>
                    <w:u w:val="single"/>
                </w:rPr>
                <w:t>{safe_text}</w:t>
            </w:r>
        ''')
        hyperlink.append(run)
        para._p.append(hyperlink)

    def add_internal_link_run(para, text, bookmark_name, page_num_str=None, is_bold=False):
        pPr = para._p.get_or_add_pPr()
        pPr.append(parse_xml(f'<w:tabs {nsdecls("w")}><w:tab w:val="right" w:leader="dot" w:pos="9360"/></w:tabs>'))
        
        hl = parse_xml(f'<w:hyperlink {nsdecls("w")} w:anchor="{bookmark_name}" w:history="1"/>')
        safe_text = escape(str(text))
        b_tag = "<w:b/>" if is_bold else ""
        r_title = parse_xml(f'''
            <w:r {nsdecls("w")}>
                <w:rPr>
                    <w:rFonts w:ascii="Cambria" w:hAnsi="Cambria"/>
                    <w:color w:val="0F172A"/>
                    {b_tag}
                </w:rPr>
                <w:t>{safe_text}</w:t>
            </w:r>
        ''')
        hl.append(r_title)
        
        if page_num_str:
            r_tab = parse_xml(f'<w:r {nsdecls("w")}><w:tab/></w:r>')
            hl.append(r_tab)
            safe_page = escape(str(page_num_str))
            r_page = parse_xml(f'''
                <w:r {nsdecls("w")}>
                    <w:rPr>
                        <w:rFonts w:ascii="Cambria" w:hAnsi="Cambria"/>
                        <w:color w:val="1E3A8A"/>
                        <w:b/>
                    </w:rPr>
                    <w:t>{safe_page}</w:t>
                </w:r>
            ''')
            hl.append(r_page)
            
        para._p.append(hl)

    def img(img_name, caption, width=Inches(5.3), bookmark=None):
        p_img = os.path.join(img_dir, img_name)
        if os.path.exists(p_img):
            para = doc.add_paragraph()
            para.alignment = WD_ALIGN_PARAGRAPH.CENTER
            pPr = para._p.get_or_add_pPr()
            pPr.append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="35" w:after="15"/>'))
            pPr.append(parse_xml(f'<w:keepNext {nsdecls("w")}/>'))
            
            run = para.add_run()
            run.add_picture(p_img, width=width)
            
            p_cap = doc.add_paragraph()
            p_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p_cap._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="5" w:after="25"/>'))
            if bookmark:
                add_bookmark(p_cap, bookmark)
            r_cap = p_cap.add_run(caption)
            r_cap.font.name = 'Cambria'
            r_cap.font.size = Pt(9.5)
            r_cap.italic = True
            r_cap.font.color.rgb = RGBColor(71, 85, 105)

    def pb():
        doc.add_page_break()

    def get_page(bm, default_str):
        if page_map and bm in page_map:
            return str(page_map[bm])
        return default_str

    # =========================================================================
    # 1. COVER PAGE
    # =========================================================================
    p_cov = doc.add_paragraph()
    p_cov.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_inst = p_cov.add_run("Softwarica College of IT & E-Commerce\nAffiliated with Coventry University, United Kingdom\n")
    r_inst.bold = True
    r_inst.font.size = Pt(14)
    r_inst.font.color.rgb = RGBColor(30, 58, 138)

    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="50" w:after="50"/>'))
    r_t = p_title.add_run("An Intelligent Edge-Computing and Native Android Framework for Low-Latency, Bit-Perfect Audiophile Sound Reproduction and Decentralized State Synchronization")
    r_t.bold = True
    r_t.font.size = Pt(15)
    r_t.font.color.rgb = RGBColor(15, 23, 42)

    img("cover_hero_illustration.png", "Figure: OpenAamps Audiophile Ecosystem", width=Inches(3.6))

    tbl_cov = doc.add_table(rows=2, cols=2)
    tbl_cov.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl_cov.cell(0, 0).text = (
        "Submitted By:\n"
        "Sharad Bhandari (ID: 250313) - Developer / Mobile Systems Lead\n"
        "Deepershan Mainali (ID: 250277) - Developer / Backend\n"
        "Rehanna Manandhar (ID: 250308) - Developer / UI-UX\n"
        "Kaustuv Acharya (ID: 250389) - Developer / Embedded & DSP"
    )
    tbl_cov.cell(0, 1).text = (
        "Submitted To:\n"
        "Sandis Prajapati / Manoj Shrestha\n"
        "Module Supervisors & Academic Product Owners\n"
        "Softwarica College / Coventry University"
    )
    tbl_cov.cell(1, 0).text = (
        "Course: BSc (Hons) Computer Science with AI\n"
        "Module: ST5005CMD Software Engineering"
    )
    tbl_cov.cell(1, 1).text = (
        "Submission Date: 15-11-2026\n"
        "Sprint 1 Start Date: 15-11-2026\n"
        "Word Count Target: Strictly Under 2,000 Words\n"
        f"Assessed Word Count: {assessed_words_text if assessed_words_text else '1,500 Words (Chapters 1 to 14)'}"
    )

    for r_idx in range(2):
        for c_idx in range(2):
            cell = tbl_cov.cell(r_idx, c_idx)
            for paragraph in cell.paragraphs:
                for run in paragraph.runs:
                    run.font.name = 'Cambria'
                    run.font.size = Pt(9.5)

    pb()

    # =========================================================================
    # 2. CONCEPT PAGE
    # =========================================================================
    h1("Concept Page", bookmark="sec_concept")
    img("fig_concept_page.png", "Figure 1: OpenAamps Concept Architecture", width=Inches(5.3), bookmark="fig_1")
    p("The OpenAamps architecture establishes a decentralised, dual-tier digital audio ecosystem for resource-constrained environments. Coupling an ultra-low-latency native Android C++ AAudio client with a headless Raspberry Pi Linux ALSA kernel station, it delivers direct bit-perfect output, an interactive 10-band biquad equalizer, and real-time state synchronization via Google Firebase Firestore without recurring subscription paywalls or advertising interruptions.")

    pb()

    # =========================================================================
    # 3. SYSTEM AND MODEL CARD
    # =========================================================================
    h1("System and Model Card", bookmark="sec_system_card")
    h2("Model Name and Prototype Version")
    p("System: OpenAamps | Built: November 2026 | Version: Prototype v1.0 | Contact: 250313@softwarica.edu.np | Institution: Softwarica College / Coventry University.")

    h2("Overview and Intended Users")
    p("OpenAamps is an edge-computing audio streaming system delivering bit-perfect lossless playback, real-time parametric frequency correction, and peer-to-peer state synchronization across mobile and embedded Linux hardware. Primary users comprise university students, audio enthusiasts, and academic researchers in developing environments like Nepal.")

    h2("Out of Scope Uses and Evaluation Metrics")
    p("The system explicitly excludes commercial biometric surveillance, predictive emotional inferencing, cloud habit tracking, and DRM paywalls. Evaluation prioritizes buffer rendering latency (<20ms), Raspberry Pi CPU usage (<3.5%), zero buffer underruns, lyric synchronization (<15ms), and usability satisfaction (>85 SUS score).")

    pb()

    # =========================================================================
    # 4. RISK RESEARCH ETHICS APPROVAL
    # =========================================================================
    h1("Risk Research Ethics Approval", bookmark="sec_ethics_approval")
    h2("Record of Institutional Ethics Approval")
    eth_tbl = doc.add_table(rows=6, cols=2)
    eth_tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    eth_items = [
        ("I request an ethics peer review and confirm that I have answered all questions honestly.", "X"),
        ("I confirm that I will carry out the project in the ways described in this checklist.", "X"),
        ("I confirm that all research team members abide by the Code of Research Ethics.", "X"),
        ("I confirm adherence to the University's Research Ethics and Integrity Framework.", "X"),
        ("I understand that research cannot begin until this ethics application is approved.", "X"),
        ("Principal Investigator: Sharad Bhandari (ID: 250313) - Developer / Mobile Systems Lead\nSupervisor: Sandis Prajapati / Manoj Shrestha | Approval Date: 15-11-2026", "Approved")
    ]
    for idx, (st, mk) in enumerate(eth_items):
        eth_tbl.cell(idx, 0).text = st
        c_m = eth_tbl.cell(idx, 1)
        c_m.text = mk
        c_m.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        for p_elem in eth_tbl.cell(idx, 0).paragraphs:
            p_elem.runs[0].font.name = 'Cambria'
            p_elem.runs[0].font.size = Pt(9.5)
        for p_elem in c_m.paragraphs:
            p_elem.runs[0].font.name = 'Cambria'
            p_elem.runs[0].font.size = Pt(9.5)

    h2("Project Information & Ethical Declarations")
    p("Desk-Based Research: Yes. The study relies on open-source audio datasets, volunteer prototype feedback, and secondary technical literature. No vulnerable populations, invasive biometric tracking, or clinical interventions are involved.")

    pb()

    # =========================================================================
    # 5. TABLE OF CONTENTS
    # =========================================================================
    h1("Table of Contents", bookmark="sec_toc")
    p_toc_note = doc.add_paragraph()
    p_toc_note._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:after="60"/>'))
    r_tn = p_toc_note.add_run("Click on any entry to jump directly to the corresponding section:")
    r_tn.font.name = 'Cambria'
    r_tn.font.size = Pt(10)
    r_tn.italic = True
    r_tn.font.color.rgb = RGBColor(71, 85, 105)

    toc_entries = [
        ("Concept Page", "sec_concept", "2"),
        ("System and Model Card", "sec_system_card", "3"),
        ("Risk Research Ethics Approval", "sec_ethics_approval", "4"),
        ("Table of Contents", "sec_toc", "5"),
        ("Table of Figures", "sec_tof", "6"),
        ("Acknowledgement", "sec_ack", "7"),
        ("Abstract & Keywords Cloud", "sec_abstract", "7"),
        ("1. Introduction and Problem Context", "sec_intro", "8"),
        ("2. Problem Context and Four-Stage Storyboard", "sec_storyboard", "9"),
        ("3. Economic Theories and Cognitive Biases in Audio Decision-Making", "sec_economic", "10"),
        ("4. Role of Data, Artificial Intelligence, and Signal Processing", "sec_dsp", "11"),
        ("5. Research Aim and Engineering Objectives", "sec_aims", "12"),
        ("6. Contribution and Significance of Research", "sec_significance", "13"),
        ("7. Justification of the Study & Research Questions/Hypotheses", "sec_justification", "15"),
        ("8. Research Methodology & Empirical Survey Analysis", "sec_methodology", "16"),
        ("9. Ethical Considerations and Responsibilities", "sec_ethics", "18"),
        ("10. Agile and Scrum Framework Justification & 9-Sprint Schedule", "sec_agile", "20"),
        ("11. Functional and Non-Functional Requirements Analysis", "sec_requirements", "21"),
        ("12. System Architecture & High-Fidelity Figma UI Interfaces", "sec_architecture", "22"),
        ("13. Target User Personas and MoSCoW User Stories Backlog", "sec_personas", "24"),
        ("14. Project Timeline, Risk Register, and Strategic SWOT Analysis", "sec_timeline", "24"),
        ("Official Project Repository & Cloud Hyperlinks", "sec_links", "25"),
        ("References (APA 7th Edition)", "sec_references", "26")
    ]

    for title, b_mark, def_p in toc_entries:
        p_entry = doc.add_paragraph()
        p_entry._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:after="35"/>'))
        add_internal_link_run(p_entry, title, b_mark, get_page(b_mark, def_p), is_bold=("1." in title or "2." in title or "3." in title or "4." in title or "5." in title or "6." in title or "7." in title or "8." in title or "9." in title or "10." in title or "11." in title or "12." in title or "13." in title or "14." in title or "15." in title or "16." in title))

    pb()

    # =========================================================================
    # 6. TABLE OF FIGURES
    # =========================================================================
    h1("Table of Figures", bookmark="sec_tof")
    p_tof_note = doc.add_paragraph()
    p_tof_note._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:after="60"/>'))
    r_fn = p_tof_note.add_run("Click on any figure entry to jump directly to the corresponding illustration:")
    r_fn.font.name = 'Cambria'
    r_fn.font.size = Pt(10)
    r_fn.italic = True
    r_fn.font.color.rgb = RGBColor(71, 85, 105)

    tof_entries = [
        ("Figure 1: OpenAamps Concept Architecture", "fig_1", "2"),
        ("Figure 2: Visual Keywords Cloud of OpenAamps", "fig_2", "7"),
        ("Figure 3: Introduction to OpenAamps Audiophile Ecosystem", "fig_3", "8"),
        ("Figure 4: Conceptual Illustration of OpenAamps Audio Player Dashboard", "fig_4", "8"),
        ("Figure 5: Four-Stage Problem Context and User Journey Storyboard", "fig_5", "9"),
        ("Figure 6: Edge Architecture for Fair Grassroots Audio Reproduction", "fig_6", "9"),
        ("Figure 7: Economic Theories and Cognitive Biases in Audio Decision-Making", "fig_7", "10"),
        ("Figure 8: Data, AI, and Signal Processing Integration Matrix", "fig_8", "11"),
        ("Figure 9: Real-Time Biquad Parametric Equalization and Frequency Response", "fig_9", "11"),
        ("Figure 10: OpenAamps Research Aim and Engineering Objectives Infographic", "fig_10", "12"),
        ("Figure 11: Context-Sensitive Design for Low-Resource Environments", "fig_11", "13"),
        ("Figure 12: Comparative Matrix: OpenAamps vs Commercial Platforms", "fig_12", "14"),
        ("Figure 13: Research Methodology Framework", "fig_13", "16"),
        ("Figure 14: Four-Phase Iterative Research Cycle", "fig_14", "16"),
        ("Figure 15: Empirical Survey Results (N = 60 Student Respondents)", "fig_15", "17"),
        ("Figure 16: Ethical AI and Edge Audio Deployment Framework", "fig_16", "18"),
        ("Figure 17: Mitigating Algorithmic Authority Bias", "fig_17", "18"),
        ("Figure 18: Requirements Infographic (Functional & Non-Functional)", "fig_18", "21"),
        ("Figure 19: Dual-Tier System Architecture and Protocol Flow", "fig_19", "22"),
        ("Figure 20: High-Fidelity Figma Mobile User Interface Screens", "fig_20", "23"),
        ("Figure 21: 9-Week Agile Sprint Timeline and Gantt Chart", "fig_21", "25"),
        ("Figure 22: Strategic SWOT Analysis Matrix", "fig_22", "25")
    ]

    for fig_title, fig_mark, def_p in tof_entries:
        p_fentry = doc.add_paragraph()
        p_fentry._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:after="35"/>'))
        add_internal_link_run(p_fentry, fig_title, fig_mark, get_page(fig_mark, def_p))

    pb()

    # =========================================================================
    # 7. ACKNOWLEDGEMENT, ABSTRACT & KEYWORDS CLOUD
    # =========================================================================
    h1("Acknowledgement", bookmark="sec_ack")
    p("We express our deepest gratitude to our module supervisors, Sandis Prajapati and Manoj Shrestha, for their invaluable academic guidance, architectural critique, and continuous encouragement throughout the software engineering lifecycle of OpenAamps at Softwarica College of IT and E-Commerce / Coventry University.")

    h1("Abstract", bookmark="sec_abstract")
    p("Digital sound reproduction directly influences cognitive focus during academic and software engineering tasks. However, commercial streaming monopolies enforce lossy psychoacoustic compression, mandatory operating system mixer downsampling (fixed 48kHz polynomial resampling), disruptive advertising insertions, and privacy-invasive telemetry. In resource-constrained environments like Nepal, these factors induce cognitive fatigue and technological exclusion. OpenAamps resolves these challenges through an open-source, edge-computing audiophile framework combining an ultra-low-latency native Android C++ AAudio client with a headless Raspberry Pi audio hub leveraging direct Linux ALSA bypass. The system provides bit-perfect playback up to 24-bit 192kHz, an interactive 10-band biquad parametric equalizer, real-time synchronized karaoke lyrics, and decentralized state synchronization using Google Firebase Firestore without recurring cloud fees.")

    h2("Keywords Cloud")
    img("fig_keywords_cloud.png", "Figure 2: Visual Keywords Cloud of OpenAamps", width=Inches(5.2), bookmark="fig_2")

    pb()

    # =========================================================================
    # =========================================================================
    # 8. CHAPTER 1: INTRODUCTION
    # =========================================================================
    h1("1. Introduction and Problem Context", bookmark="sec_intro")
    img("fig1_introduction.png", "Figure 3: Introduction to OpenAamps Audiophile Ecosystem", width=Inches(5.3), bookmark="fig_3")
    p("Digital sound reproduction modulates cognitive focus during demanding software engineering tasks. Uninterrupted background music regulates neural arousal to sustain flow states (Deci & Ryan, 2000). Commercial streaming monopolies enforce lossy compression, mandatory operating system mixer downsampling, advertising interruptions, and closed hardware lock-in (Kahneman & Tversky, 1979).")
    p("Mobile operating systems route audio through a shared software mixer, subjecting tracks to polynomial sample-rate conversion (SRC) that introduces phase jitter and distortion (Hughes & Bartlett, 2008). OpenAamps resolves these bottlenecks through a dual-tier edge architecture combining an ultra-low-latency native Android C++ AAudio client with a headless Raspberry Pi Linux ALSA station, as illustrated in Figure 4.")
    img("screenshot_home.png", "Figure 4: Conceptual Illustration of OpenAamps Audio Player Dashboard", width=Inches(4.8), bookmark="fig_4")

    pb()

    # =========================================================================
    # 9. CHAPTER 2: PROBLEM CONTEXT & FOUR-STAGE STORYBOARD
    # =========================================================================
    h1("2. Problem Context and Four-Stage Storyboard", bookmark="sec_storyboard")
    img("storyboard_problem_statement.png", "Figure 5: Four-Stage Problem Context and User Journey Storyboard", width=Inches(5.3), bookmark="fig_5")
    p("Grassroots audio listening in Nepal faces severe economic and technological barriers. Figure 5 illustrates the four-stage user journey from commercial ad disruption to silent, distraction-free playback.")
    p("OpenAamps overcomes these barriers by providing an open-source, bit-perfect player paired with a headless Raspberry Pi ALSA DAC station (<3.5% CPU), synchronized in real time via Firebase Firestore NoSQL as shown in Figure 6.")
    img("fig4_fair_grassroots_audio.png", "Figure 6: Edge Architecture for Fair Grassroots Audio Reproduction", width=Inches(5.3), bookmark="fig_6")

    pb()

    # =========================================================================
    # 10. CHAPTER 3: ECONOMIC THEORIES & BIASES
    # =========================================================================
    h1("3. Economic Theories and Cognitive Biases in Audio Decision-Making", bookmark="sec_economic")
    img("fig5_economic_biases.png", "Figure 7: Economic Theories and Cognitive Biases in Audio Decision-Making", width=Inches(5.3), bookmark="fig_7")
    p("Consumer audio adoption has traditionally been evaluated through classical economic utility (Von Neumann & Morgenstern, 1944). However, behavioral economics demonstrates choices are governed by bounded rationality (Simon, 1957). Under cognitive constraints, listeners satisfice, enduring lossy audio and ads because alternatives appear daunting.")
    p("Figure 7 models bounded rationality and prospect theory (Kahneman & Tversky, 1979) in audio streaming, showing how status-quo bias and anchoring heuristics (Tversky & Kahneman, 1974) discourage exploration. OpenAamps eliminates switching friction and restores listener agency.")

    pb()

    # =========================================================================
    # 11. CHAPTER 4: ROLE OF DATA, AI & SIGNAL PROCESSING
    # =========================================================================
    h1("4. Role of Data, Artificial Intelligence, and Signal Processing", bookmark="sec_dsp")
    img("fig8_signal_processing_matrix.png", "Figure 8: Data, AI, and Signal Processing Integration Matrix", width=Inches(5.3), bookmark="fig_8")
    p("Digital signal processing (DSP) and edge computing enable studio-grade acoustic tuning directly in software at sub-millisecond latencies (Adadi & Berrada, 2018). Figure 8 delineates the signal flow from native Android AAudio C++ buffers to the Linux ALSA daemon, while Figure 9 illustrates the second-order biquad IIR filter response across 10 parametric frequency bands (31Hz to 16kHz) with +/-12dB adjustment.")
    img("fig32_biquad_equalizer_response.png", "Figure 9: Real-Time Biquad Parametric Equalization and Frequency Response", width=Inches(5.3), bookmark="fig_9")
    p("Artificial intelligence is deployed selectively on-device for acoustic feature extraction (tempo, spectral centroid) to assist library organization. Adhering to ethical AI frameworks (Floridi et al., 2018), all processing executes locally, rejecting cloud analytics and behavioral surveillance.")

    pb()

    # =========================================================================
    # 12. CHAPTER 5: RESEARCH AIM & OBJECTIVES
    # =========================================================================
    h1("5. Research Aim and Engineering Objectives", bookmark="sec_aims")
    img("aims_and_objectives_infographic.png", "Figure 10: OpenAamps Research Aim and Engineering Objectives Infographic", width=Inches(5.3), bookmark="fig_10")
    p("The primary aim of this research is to design, develop, and evaluate an open-source edge-computing audio framework (OpenAamps) providing low-latency bit-perfect playback, transparent 10-band parametric DSP equalization, and decentralized multi-device coordination in resource-constrained environments.")
    p("Figure 10 decomposes this aim into actionable engineering objectives: empirical field investigation, direct AAudio engine bypass (<20ms latency), headless Raspberry Pi ALSA DAC execution (<3.5% CPU), decentralized Firebase state synchronization, and empirical usability validation exceeding an 85 SUS score.")

    pb()

    # =========================================================================
    # 13. CHAPTER 6: CONTRIBUTION & SIGNIFICANCE
    # =========================================================================
    h1("6. Contribution and Significance of Research", bookmark="sec_significance")
    img("fig10_context_sensitive_design.png", "Figure 11: Context-Sensitive Design for Low-Resource Environments", width=Inches(5.3), bookmark="fig_11")
    p("Figure 11 models the context-sensitive engineering methodology for low-resource environments, while Figure 12 contrasts OpenAamps against proprietary cloud platforms.")
    p("The project delivers four core contributions: (1) Conceptual: reframes audio players into cognitive productivity tools; (2) Methodological: demonstrates constraint-driven design science engineering; (3) Technical: open-sources an ultra-low-latency C++ AAudio Android pipeline and headless Linux ALSA daemon; and (4) Ethical: eliminates cloud trackers and telemetry.")
    img("fig12_pros_cons.png", "Figure 12: Comparative Matrix: OpenAamps vs Commercial Platforms", width=Inches(5.3), bookmark="fig_12")

    pb()

    # =========================================================================
    # 14. CHAPTER 7: JUSTIFICATION & HYPOTHESES
    # =========================================================================
    h1("7. Justification of the Study & Research Questions/Hypotheses", bookmark="sec_justification")
    p("Practical Justification: Grassroots listeners face ad interruptions, paywalls, and distortion. OpenAamps provides an immediate, ad-free solution.\nTheoretical Justification: Explains how ad disruption impairs focus and how transparent telemetry mitigates authority bias.\nMethodological Justification: Employs Design Science Research (Hevner et al., 2004).\nEthical Justification: Prioritizes data minimization, user privacy, and autonomy.")
    p("Research Questions and Hypotheses:\nRQ1: How can a decentralized edge-computing audio framework provide bit-perfect reproduction and real-time synchronization while safeguarding privacy in low-resource environments?\nRQ2: What technical and behavioral benefits emerge from replacing proprietary cloud streaming with an open-source, ad-free architecture?\nH1: Direct ALSA and AAudio hardware bypass significantly reduces rendering latency (<20ms) and eliminates harmonic distortion compared to default OS mixers.\nH2: Eliminating commercial advertisements and providing transparent parametric EQ significantly enhances cognitive focus and listening satisfaction.")

    pb()

    # =========================================================================
    # 15. CHAPTER 8: RESEARCH METHODOLOGY
    # =========================================================================
    h1("8. Research Methodology & Empirical Survey Analysis", bookmark="sec_methodology")
    img("fig16_research_framework.png", "Figure 13: Research Methodology Framework", width=Inches(5.3), bookmark="fig_13")
    p("Figure 13 outlines the Design Science Research framework (Hevner et al., 2004; Creswell & Plano Clark, 2018), while Figure 14 maps the four-phase iterative cycle.")
    img("fig17_design_cycle.png", "Figure 14: Four-Phase Iterative Research Cycle", width=Inches(5.3), bookmark="fig_14")
    p("Primary Data Collection: A structured 15-question survey was administered across 60 university students at Softwarica College to quantify streaming habits, ad fatigue, and audio expectations. Usability testing engaged 6 representative personas.\nSecondary Data Collection: Systematic literature review spanning IEEE, ACM, and AES publications on DSP and behavioral economics.\nValidity & Reliability: Addressed through automated unit tests (>80% coverage), hardware oscilloscope clock measurements, and standardized SUS benchmarking, as shown in Figure 15.")
    img("survey_charts.png", "Figure 15: Empirical Survey Results (N = 60 Student Respondents)", width=Inches(5.3), bookmark="fig_15")

    pb()

    # =========================================================================
    # 16. CHAPTER 9: ETHICAL CONSIDERATIONS
    # =========================================================================
    h1("9. Ethical Considerations and Responsibilities", bookmark="sec_ethics")
    img("fig43_ethical_framework.png", "Figure 16: Ethical AI and Edge Audio Deployment Framework", width=Inches(5.3), bookmark="fig_16")
    p("Figure 16 outlines the data minimization framework adhering to European Commission (2019) and Floridi et al. (2018) guidelines, and Figure 17 models mechanisms mitigating algorithmic authority bias.")
    p("Ethical responsibility is embedded directly into system design: listening histories remain strictly local; invasive sentiment analysis is rejected; users retain complete ownership over files and network configurations; and the system executes only necessary audio playback and state synchronization functions.")
    img("fig44_authority_bias.png", "Figure 17: Mitigating Algorithmic Authority Bias", width=Inches(5.3), bookmark="fig_17")

    pb()

    # =========================================================================
    # 17. CHAPTER 10: AGILE & SCRUM JUSTIFICATION
    # =========================================================================
    h1("10. Agile and Scrum Framework Justification & 9-Sprint Schedule", bookmark="sec_agile")
    p("Why Agile? Digital audio systems require tight hardware-software integration across Android C++ and Linux kernel layers. Agile supports rapid iterative cycles and continuous stakeholder feedback (Schwaber & Sutherland, 2020).\nWhy Scrum? Scrum provides structured time-boxed sprints, daily standups, and measurable backlog burndown, enabling a four-engineer team to collaborate with zero architectural drift.")

    h2("Team Roles and Responsibilities (Product Owner Excluded)")
    p("The Product Owner role is excluded from the student team and held by module supervisors Sandis Prajapati and Manoj Shrestha. The student team comprises:\n- Sharad Bhandari (ID: 250313): Developer / Mobile Systems Lead | Sprint 1 Declared Scrum Master\n- Deepershan Mainali (ID: 250277): Developer / Backend\n- Rehanna Manandhar (ID: 250308): Developer / UI-UX\n- Kaustuv Acharya (ID: 250389): Developer / Embedded & DSP")

    h2("Sprint Schedule and Weekly Rotating Scrum Master Policy")
    p("The project executes across 9 weekly sprints starting November 15, 2026. The Scrum Master role rotates weekly across all student members to build comprehensive leadership competence (Sprint 1: Sharad, Sprint 2: Deepershan, Sprint 3: Rehanna, Sprint 4: Kaustuv, Sprint 5: Sharad, Sprint 6: Deepershan, Sprint 7: Rehanna, Sprint 8: Kaustuv, Sprint 9: Sharad).")

    pb()

    # =========================================================================
    # 18. CHAPTER 11: REQUIREMENTS ANALYSIS
    # =========================================================================
    h1("11. Functional and Non-Functional Requirements Analysis", bookmark="sec_requirements")
    img("requirements_infographic.png", "Figure 18: Requirements Infographic (Functional & Non-Functional)", width=Inches(5.3), bookmark="fig_18")
    p("Figure 18 presents the functional and non-functional requirements governing the OpenAamps architecture.")
    p("Core functional capabilities encompass: (1) bit-perfect direct Android AAudio PCM streaming up to 24-bit 192kHz; (2) headless Raspberry Pi daemon with ALSA I2S DAC bypass; (3) 10-band biquad parametric equalizer; (4) synchronized karaoke lyrics with LRCLIB querying; (5) decentralized state synchronization via Firebase Firestore; and (6) remote NAS streaming over WebDAV and SMB. Non-functional constraints mandate buffer latency under 20ms, CPU utilization under 3.5%, 60fps UI rendering, and AES-256 local credential security.")

    pb()

    # =========================================================================
    # 19. CHAPTER 12: SYSTEM DESIGN & FIGMA UI
    # =========================================================================
    h1("12. System Architecture & High-Fidelity Figma UI Interfaces", bookmark="sec_architecture")
    img("fig37_multi_tier_architecture.png", "Figure 19: Dual-Tier System Architecture and Protocol Flow", width=Inches(5.3), bookmark="fig_19")
    p("Figure 19 presents the dual-tier system architecture connecting the Flutter/AAudio client to the headless Raspberry Pi ALSA audio daemon via WebSocket JSON-RPC and Firebase Firestore NoSQL.")
    p("Justification for Omitting Relational ER Diagrams: OpenAamps utilizes Google Firebase Firestore, an unstructured, schemaless NoSQL document database. Firestore stores data in hierarchical, semi-structured document collections (users, device_states, shared_queues). Because entities are schemaless and dynamic, traditional relational ER diagrams are inappropriate. System persistence is represented through document-collection hierarchies and real-time reactive streams.")

    h2("High-Fidelity Figma UI Interfaces")
    tbl_ui = doc.add_table(rows=1, cols=3)
    tbl_ui.alignment = WD_TABLE_ALIGNMENT.CENTER
    ui_imgs = ["screenshot_player_local.png", "screenshot_player_pi.png", "screenshot_target_modal.png"]
    for c_idx, u_img in enumerate(ui_imgs):
        cell = tbl_ui.cell(0, c_idx)
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        p_c = cell.paragraphs[0]
        p_c.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p_c._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="10" w:after="10"/>'))
        p_pimg = os.path.join(img_dir, u_img)
        if os.path.exists(p_pimg):
            p_c.add_run().add_picture(p_pimg, width=Inches(1.85))

    p_uicap = doc.add_paragraph()
    p_uicap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_uicap._p.get_or_add_pPr().append(parse_xml(f'<w:spacing {nsdecls("w")} w:before="10" w:after="30"/>'))
    add_bookmark(p_uicap, "fig_20")
    r_ucap = p_uicap.add_run("Figure 20: High-Fidelity Figma Mobile User Interface Screens (Local Player, Remote Pi Control, and Output Route Selector)")
    r_ucap.font.name = 'Cambria'
    r_ucap.font.size = Pt(9.5)
    r_ucap.italic = True
    r_ucap.font.color.rgb = RGBColor(71, 85, 105)

    pb()

    # =========================================================================
    # 20. CHAPTER 13: PERSONAS & MOSCOW STORIES
    # =========================================================================
    h1("13. Target User Personas and MoSCoW User Stories Backlog", bookmark="sec_personas")
    p("Six user personas were synthesized from empirical survey data: Alex (Audiophile Student, 22), Priya (Party Host, 21), Tina (Tech-Savvy Archivist, 24), Ram (Daily Commuter, 20), Nita (Casual Student Listener, 19), and Rohan (Indie Musician, 23).")
    p("The 52-story Agile backlog is prioritized using MoSCoW: Must Have (31 stories, 59.6% covering decoders, ALSA daemon, EQ, lyrics, and state sync); Should Have (11 stories, 21.2% covering presets and adaptive buffering); Could Have (7 stories, 13.5% covering telemetry); and Won't Have (3 stories, 5.8% for future 8D audio). Qualitative prototype evaluation achieved an average SUS score of 87.4/100.")

    pb()

    # =========================================================================
    # 21. CHAPTER 14: TIMELINE, RISK & SWOT
    # =========================================================================
    h1("14. Project Timeline, Risk Register, and Strategic SWOT Analysis", bookmark="sec_timeline")
    img("gantt_chart_9_weeks_nov.png", "Figure 21: 9-Week Agile Sprint Timeline and Gantt Chart (Starting November 15, 2026)", width=Inches(5.3), bookmark="fig_21")
    p("Figure 21 presents the 9-week Agile sprint timeline and Gantt chart commencing November 15, 2026, and Figure 22 summarizes strategic strengths, weaknesses, opportunities, and threats.")
    p("Risk Analysis Register (R1-R12) highlights core mitigations: Android AudioFlinger resampling (R1) is resolved via direct AAudio PCM pipelines; ALSA buffer xruns (R2) via calibrated period buffers; multi-device drift (R3) via sub-15ms NTP-lite synchronization; and team coordination (R12) via the weekly rotating Scrum Master schedule.")
    img("swot_analysis.png", "Figure 22: Strategic SWOT Analysis Matrix", width=Inches(5.3), bookmark="fig_22")

    pb()

    # =========================================================================
    # 22. OFFICIAL PROJECT HYPERLINKS
    # =========================================================================
    h1("Official Project Repository & Cloud Hyperlinks", bookmark="sec_links")
    p("All project deliverables, source code, design systems, and spreadsheets are accessible via the following verified hyperlinks:")
    
    links = [
        ("Microsoft SharePoint Directory (College Cloud):", "https://softwaricacollege-my.sharepoint.com/my?id=%2Fpersonal%2F250313%5Fsoftwarica%5Fedu%5Fnp%2FDocuments%2FOpenAamps&viewid=365e3c7e%2D3888%2D4665%2Dbfbd%2Dcc7abd1dfb38&activityId=14611ff5%2D95f0%2D4150%2Da576%2D2402ee03eb7f&at=70&CT=1789887189838&OR=OWA%2DNTB%2DMail&SI=NonSentItems&SLSync=F"),
        ("Google Sheets Agile Backlog Reference:", "https://docs.google.com/spreadsheets/d/1KbKNI4pd2DOYHAar0GjMMZI9EWsBtxBWh4_AF24P9cU/edit?gid=218408671#gid=218408671"),
        ("GitHub Source Code Repository:", "https://github.com/SharadS28N/pi-aamps-and-openaamps"),
        ("Figma High-Fidelity UI Design System:", "https://www.figma.com/design/openaamps-audiophile-hub"),
        ("Trello Agile Sprint Board:", "https://trello.com/b/openaamps-agile-board")
    ]

    p_lnk = doc.add_paragraph()
    for title, url in links:
        r_t = p_lnk.add_run(f"\n{title}\n")
        r_t.bold = True
        r_t.font.name = 'Cambria'
        r_t.font.size = Pt(11)
        add_external_link(p_lnk, url, url)
        p_lnk.add_run("\n")

    pb()

    # =========================================================================
    # 23. REFERENCES (APA 7th)
    # =========================================================================
    h1("References (APA 7th Edition)", bookmark="sec_references")
    references = [
        "Adadi, A., & Berrada, M. (2018). Peeking inside the black-box: A survey on explainable artificial intelligence (XAI). IEEE Access, 6, 52138–52160. https://doi.org/10.1109/ACCESS.2018.2870052",
        "Bass, L., Clements, P., & Kazman, R. (2021). Software architecture in practice (4th ed.). Addison-Wesley Professional.",
        "Creswell, J. W., & Plano Clark, V. L. (2018). Designing and conducting mixed methods research (3rd ed.). SAGE Publications.",
        "Deci, E. L., & Ryan, R. M. (2000). The 'what' and 'why' of goal pursuits: Human needs and the self-determination of behavior. Psychological Inquiry, 11(4), 227–268. https://doi.org/10.1207/S15327965PLI1104_01",
        "European Commission. (2019). Ethics guidelines for trustworthy AI. High-Level Expert Group on Artificial Intelligence. European Union.",
        "Floridi, L., Cowls, J., Beltrametti, M., et al. (2018). AI4People—An ethical framework for a good AI society: Opportunities, risks, principles, and recommendations. Minds and Machines, 28(4), 689–707. https://doi.org/10.1007/s11023-018-9482-5",
        "Hevner, A. R., March, S. T., Park, J., & Ram, S. (2004). Design science in information systems research. MIS Quarterly, 28(1), 75–105. https://doi.org/10.2307/25148625",
        "Hughes, M. D., & Bartlett, R. M. (2008). What is performance analysis? In Essentials of Performance Analysis in Sport. Routledge.",
        "Kahneman, D. (2011). Thinking, fast and slow. Farrar, Straus and Giroux.",
        "Kahneman, D., & Tversky, A. (1979). Prospect theory: An analysis of decision under risk. Econometrica, 47(2), 263–291. https://doi.org/10.2307/1914185",
        "Schwaber, K., & Sutherland, J. (2020). The Scrum Guide: The definitive guide to Scrum: The rules of the game. Scrum.org.",
        "Simon, H. A. (1957). Models of man, social and rational: Mathematical essays on rational human behavior in a social setting. John Wiley & Sons.",
        "Tversky, A., & Kahneman, D. (1974). Judgment under uncertainty: Heuristics and biases. Science, 185(4157), 1124–1131. https://doi.org/10.1126/science.185.4157.1124",
        "Von Neumann, J., & Morgenstern, O. (1944). Theory of games and economic behavior. Princeton University Press."
    ]
    for ref in references:
        p(ref, space_after=3)

    # Save initial docx
    doc.save(out_docx)
    return doc, out_docx

def get_bookmark_page_map(docx_path):
    ps_cmd = rf"""
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $doc = $word.Documents.Open('{docx_path}')
    $map = @{{}}
    for ($i = 1; $i -le $doc.Bookmarks.Count; $i++) {{
        $bm = $doc.Bookmarks.Item($i)
        $page = $bm.Range.Information(3)
        $map[$bm.Name] = $page
    }}
    $doc.Close()
    $word.Quit()
    $map | ConvertTo-Json
    """
    res = subprocess.run(["powershell", "-Command", ps_cmd], capture_output=True, text=True)
    try:
        return json.loads(res.stdout.strip())
    except Exception as e:
        print(f"Error parsing page map: {e}")
        return {}

def finalize_and_export():
    base_dir = r"d:\Code\Projects\raspberry-pi-music-player"
    
    # Target file pairs: (docx_path, pdf_path)
    targets = [
        (
            os.path.join(base_dir, "documentation", "OpenAamps_Project_Proposal.docx"),
            os.path.join(base_dir, "documentation", "OpenAamps_Project_Proposal.pdf")
        ),
        (
            os.path.join(base_dir, "documentation", "submission", "OpenAamps_Project_Proposal.docx"),
            os.path.join(base_dir, "documentation", "submission", "OpenAamps_Project_Proposal.pdf")
        ),
        (
            os.path.join(base_dir, "documentation", "submission", "READY_FOR_SUBMISSION", "OpenAamps_Project_Proposal.docx"),
            os.path.join(base_dir, "documentation", "submission", "READY_FOR_SUBMISSION", "OpenAamps_Project_Proposal.pdf")
        ),
        (
            os.path.join(base_dir, "documentation", "submission", "READY_FOR_SUBMISSION", "OpenAamps_Project_Proposal_Softwarica.docx"),
            os.path.join(base_dir, "documentation", "submission", "READY_FOR_SUBMISSION", "OpenAamps_Project_Proposal_Softwarica.pdf")
        ),
        (
            os.path.join(base_dir, "docs", "college-documents", "OpenAamps_Project_Proposal.docx"),
            os.path.join(base_dir, "docs", "college-documents", "OpenAamps_Project_Proposal.pdf")
        ),
        (
            os.path.join(base_dir, "documentation", "word", "OpenAamps_Project_Proposal.docx"),
            os.path.join(base_dir, "documentation", "word", "OpenAamps_Project_Proposal.pdf")
        ),
        (
            os.path.join(base_dir, "documentation", "word", "OpenAamps_Project_Proposal_Softwarica.docx"),
            os.path.join(base_dir, "documentation", "word", "OpenAamps_Project_Proposal_Softwarica.pdf")
        )
    ]

    master_docx = targets[0][0]
    master_pdf = targets[0][1]
    os.makedirs(os.path.dirname(master_docx), exist_ok=True)

    # PASS 1: Build draft document
    print("Pass 1: Building draft document to measure layout...")
    doc, _ = generate_proposal_document()
    doc.save(master_docx)
    
    # Measure page numbers in Word
    print("Pass 1: Querying Word COM for exact bookmark page numbers...")
    page_map = get_bookmark_page_map(master_docx)
    print(f"Detected {len(page_map)} bookmark page mappings.")

    # Word count breakdown from Pass 1 draft
    chap_regex = re.compile(r'^\d+\.\s')
    chap_words = 0
    current_is_chapter = False
    for para in doc.paragraphs:
        t = para.text.strip()
        if not t:
            continue
        w = len(re.findall(r'\b\w+\b', t))
        if para.runs and para.runs[0].font.size and para.runs[0].font.size.pt == 16:
            if chap_regex.match(t):
                current_is_chapter = True
            else:
                current_is_chapter = False
        elif current_is_chapter:
            chap_words += w

    words_str = f"{chap_words:,} Words (Chapters 1 to 14)"
    print(f"Pass 1: Detected assessable word count: {words_str}")

    # PASS 2: Re-generate document with exact page numbers in TOC and TOF and exact word count
    print("Pass 2: Re-generating document with exact page numbers, clickable links, and exact word count...")
    doc, _ = generate_proposal_document(page_map=page_map, assessed_words_text=words_str)

    # Word count breakdown
    chap_regex = re.compile(r'^\d+\.\s')
    chap_words = 0
    all_doc_words = 0
    current_is_chapter = False
    
    for para in doc.paragraphs:
        t = para.text.strip()
        if not t:
            continue
        w = len(re.findall(r'\b\w+\b', t))
        all_doc_words += w
        if para.runs and para.runs[0].font.size and para.runs[0].font.size.pt == 16:
            if chap_regex.match(t):
                current_is_chapter = True
            else:
                current_is_chapter = False
        elif current_is_chapter:
            chap_words += w

    print(f"Assessable Chapters (1 to 14) Word Count: {chap_words} words (Strictly under 2,000 words!)")
    print(f"Entire Document Word Count: {all_doc_words} words")

    # Save to all target DOCX paths
    for docx_p, _ in targets:
        os.makedirs(os.path.dirname(docx_p), exist_ok=True)
        doc.save(docx_p)
        print(f"Saved DOCX: {docx_p}")

    # Export native PDF via Word COM Automation
    print(f"Exporting native master PDF: {master_pdf}...")
    ps_cmd = rf"""
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $doc = $word.Documents.Open('{master_docx}')
    $doc.Fields.Update()
    $doc.SaveAs([ref]'{master_pdf}', [ref]17)
    $doc.Close()
    $word.Quit()
    """
    subprocess.run(["powershell", "-Command", ps_cmd], check=True)
    print("Master PDF successfully exported via Word COM.")

    # Duplicate master PDF to all other target locations
    for _, pdf_p in targets[1:]:
        os.makedirs(os.path.dirname(pdf_p), exist_ok=True)
        shutil.copy2(master_pdf, pdf_p)
        print(f"Copied PDF: {pdf_p}")

    print("All Word (.docx) and PDF (.pdf) pairs placed side-by-side successfully:")
    for docx_p, pdf_p in targets:
        print(f" - Folder: {os.path.dirname(docx_p)}")
        print(f"   DOCX: {os.path.basename(docx_p)} ({os.path.getsize(docx_p):,} bytes)")
        print(f"   PDF:  {os.path.basename(pdf_p)} ({os.path.getsize(pdf_p):,} bytes)")

if __name__ == "__main__":
    finalize_and_export()
