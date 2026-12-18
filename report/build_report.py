#!/usr/bin/env python3
"""
Build Course_Report_Library_Management_System.docx

The report follows the course template: Times New Roman, 1.25 line spacing,
a cover page, an abstract of about 190 words, five keywords, a manual
outline, five main sections, tables, two figures and references.

Run from the project root:  python report/build_report.py
"""

from __future__ import annotations

import json
import re
from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

BASE = Path(__file__).resolve().parent.parent
RESULTS = json.loads((BASE / "performance" / "results.json").read_text(encoding="utf-8"))
ER_FIGURE = BASE / "docs" / "er_diagram.png"
PERF_FIGURE = BASE / "docs" / "figure2_performance.png"
OUTPUT = BASE / "report" / "Course_Report_Library_Management_System.docx"

FONT = "Times New Roman"


# ---------------------------------------------------------------------
# Formatting helpers
# ---------------------------------------------------------------------
def set_run(run, size=12, bold=False, italic=False, color=None):
    run.font.name = FONT
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    if color is not None:
        run.font.color.rgb = RGBColor.from_string(color)
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.find(qn("w:rFonts"))
    if rfonts is None:
        rfonts = OxmlElement("w:rFonts")
        rpr.append(rfonts)
    for attr in ("w:ascii", "w:hAnsi", "w:cs", "w:eastAsia"):
        rfonts.set(qn(attr), FONT)


def para(doc="", text="", size=12, bold=False, italic=False, align=None,
         space_before=0, space_after=6, line=1.25, style=None):
    p = doc.add_paragraph(style=style) if style else doc.add_paragraph()
    pf = p.paragraph_format
    pf.line_spacing = line
    pf.space_before = Pt(space_before)
    pf.space_after = Pt(space_after)
    if align is not None:
        p.alignment = align
    if text:
        run = p.add_run(text)
        set_run(run, size=size, bold=bold, italic=italic)
    return p


def rich(doc, parts, size=12, align=None, space_before=0, space_after=6, line=1.25):
    """parts: list of (text, bold, italic) tuples."""
    p = doc.add_paragraph()
    p.paragraph_format.line_spacing = line
    p.paragraph_format.space_before = Pt(space_before)
    p.paragraph_format.space_after = Pt(space_after)
    if align is not None:
        p.alignment = align
    for text, bold, italic in parts:
        run = p.add_run(text)
        set_run(run, size=size, bold=bold, italic=italic)
    return p


def h1(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(18)
    p.paragraph_format.space_after = Pt(10)
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.keep_with_next = True
    run = p.add_run(text)
    set_run(run, size=16, bold=True)
    return p


def h2(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(14)
    p.paragraph_format.space_after = Pt(8)
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.keep_with_next = True
    run = p.add_run(text)
    set_run(run, size=14, bold=True)
    return p


def h3(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.keep_with_next = True
    run = p.add_run(text)
    set_run(run, size=12, bold=True)
    return p


def bullet(doc, text, size=12):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.space_after = Pt(3)
    run = p.add_run(text)
    set_run(run, size=size)
    return p


def numbered(doc, text, size=12):
    p = doc.add_paragraph(style="List Number")
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.space_after = Pt(3)
    run = p.add_run(text)
    set_run(run, size=size)
    return p


def caption(doc, text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(12)
    p.paragraph_format.line_spacing = 1.0
    run = p.add_run(text)
    set_run(run, size=10, italic=True)
    return p


def make_table(doc, headers, rows, widths=None, font_size=9.5):
    table = doc.add_table(rows=1, cols=len(headers))
    table.style = "Table Grid"
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = table.rows[0].cells
    for i, text in enumerate(headers):
        hdr[i].text = ""
        p = hdr[i].paragraphs[0]
        p.paragraph_format.line_spacing = 1.0
        p.paragraph_format.space_after = Pt(0)
        run = p.add_run(text)
        set_run(run, size=font_size, bold=True)
        shd = OxmlElement("w:shd")
        shd.set(qn("w:val"), "clear")
        shd.set(qn("w:fill"), "DCE6F1")
        hdr[i]._tc.get_or_add_tcPr().append(shd)

    for row in rows:
        cells = table.add_row().cells
        for i, text in enumerate(row):
            cells[i].text = ""
            p = cells[i].paragraphs[0]
            p.paragraph_format.line_spacing = 1.0
            p.paragraph_format.space_after = Pt(0)
            run = p.add_run(str(text))
            set_run(run, size=font_size)

    if widths:
        for row in table.rows:
            for i, width in enumerate(widths):
                row.cells[i].width = Inches(width)
    return table


def figure(doc, path, width=6.2, cap=""):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(2)
    p.add_run().add_picture(str(path), width=Inches(width))
    if cap:
        caption(doc, cap)


def page_break(doc):
    doc.add_page_break()


def add_page_number(paragraph):
    run = paragraph.add_run()
    fld1 = OxmlElement("w:fldChar")
    fld1.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = " PAGE "
    fld2 = OxmlElement("w:fldChar")
    fld2.set(qn("w:fldCharType"), "end")
    run._r.append(fld1)
    run._r.append(instr)
    run._r.append(fld2)
    set_run(run, size=9)


# ---------------------------------------------------------------------
# Document setup
# ---------------------------------------------------------------------
doc = Document()

# Base style
normal = doc.styles["Normal"]
normal.font.name = FONT
normal.font.size = Pt(12)
normal.element.rPr.rFonts.set(qn("w:eastAsia"), FONT)
normal.paragraph_format.line_spacing = 1.25
normal.paragraph_format.space_after = Pt(6)

# Page size and margins (A4)
section = doc.sections[0]
section.page_width = Inches(8.27)
section.page_height = Inches(11.69)
section.top_margin = Inches(0.9)
section.bottom_margin = Inches(0.9)
section.left_margin = Inches(1.0)
section.right_margin = Inches(1.0)

# Footer with page number
footer_p = section.footer.paragraphs[0]
footer_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = footer_p.add_run("Library Management System — Course Report   |   Page ")
set_run(run, size=9)
add_page_number(footer_p)

# =====================================================================
# COVER PAGE
# =====================================================================
for _ in range(5):
    para(doc, "", space_after=0)

para(doc, "Nanjing University of Information Science & Technology", size=14, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para(doc, "School of Computer Science", size=13,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=24)
para(doc, "Database Fundamentals & Systems", size=16, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=4)
para(doc, "Course Report", size=20, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=18)
para(doc, "Library Management System", size=24, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=6)
para(doc, "Design, Implementation and Performance Analysis", size=14, italic=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=36)

cover_rows = [
    ["Field", "Details"],
    ["Project title", "Library Management System: relational design, SQL implementation and performance analysis"],
    ["Team", "MOURAD LILI (202453080020) and HAMSATE MOHAMED AMINE (202453080006)"],
    ["Major", "Computer Science and Technology"],
    ["Submission date", "19 December 2026"],
    ["Submission mode", "Electronic .docx by email to 202512491206@nuist.edu.cn; printed copy to the class monitor"],
    ["GitHub repository", "https://github.com/YOUR-USERNAME/library-management-db"],
]
table = doc.add_table(rows=0, cols=2)
table.style = "Table Grid"
table.alignment = WD_TABLE_ALIGNMENT.CENTER
for label, value in cover_rows:
    cells = table.add_row().cells
    cells[0].text = ""
    p = cells[0].paragraphs[0]
    p.paragraph_format.line_spacing = 1.0
    r = p.add_run(label)
    set_run(r, size=10, bold=True)
    cells[1].text = ""
    p = cells[1].paragraphs[0]
    p.paragraph_format.line_spacing = 1.0
    r = p.add_run(value)
    set_run(r, size=10)
    cells[0].width = Inches(1.9)
    cells[1].width = Inches(4.6)

para(doc, "", space_after=12)
para(doc, "Submitted to: Tutor 谈玲 (Ling Tan)", size=12,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para(doc, "Academic Year 2026–2027, Final Semester", size=11, italic=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=0)

page_break(doc)

# =====================================================================
# PAPER TITLE PAGE
# =====================================================================
for _ in range(6):
    para(doc, "", space_after=0)
para(doc, "Database Fundamentals & Systems", size=14, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=6)
para(doc, "Course Report", size=18, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=18)
para(doc, "Library Management System", size=22, bold=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=4)
para(doc, "Design, Implementation and Performance Analysis", size=13, italic=True,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=30)
para(doc, "MOURAD LILI — 202453080020", size=13,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para(doc, "HAMSATE MOHAMED AMINE — 202453080006", size=13,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=18)
para(doc, "School of Computer Science", size=12,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para(doc, "Nanjing University of Information Science & Technology", size=12,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para(doc, "Nanjing, Jiangsu, China", size=12,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=30)
para(doc, "19 December 2026", size=12,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=0)

page_break(doc)

# =====================================================================
# ABSTRACT AND KEYWORDS
# =====================================================================
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(12)
p.paragraph_format.space_after = Pt(10)
run = p.add_run("Abstract")
set_run(run, size=16, bold=True)

abstract = (
    "This report describes the design, implementation and performance evaluation of a Library "
    "Management System (LMS) built as a relational database project. The system models books, "
    "physical copies, authors, publishers, categories, members, loans, reservations and library "
    "staff. Ten tables are created with primary keys, foreign keys, check constraints and "
    "supporting indexes. Three views combine catalogue, loan and popularity data; three triggers "
    "keep copy status consistent when a book is issued or returned and prevent a reservation from "
    "being marked ready without an available copy; and two stored procedures implement the issue "
    "and return operations, including membership and loan-limit checks and a late fee. Twenty-two "
    "books and thirty-two copies are loaded as sample data, and nine demonstration queries show "
    "how the database supports day-to-day library work. A scaled benchmark with 800 books, 2,400 "
    "copies, 500 members and 40,000 loans was used to measure query performance on MySQL 8.0.44. "
    "The top-borrowed-titles query takes 23.74 ms with its index but 51,464.91 ms without it, a "
    "difference of about 2,168 times. The report explains why that query regresses as data grows, "
    "how the index removes the regression, and what the results mean for database design and "
    "maintenance. The project shows how normalization, integrity constraints and careful indexing "
    "work together in a practical application."
)
para(doc, abstract, size=12, align=WD_ALIGN_PARAGRAPH.JUSTIFY, space_after=10)

para(doc, "Keywords: database systems; library management; relational schema; SQL; performance optimization",
     size=12, bold=False, space_after=6)

page_break(doc)

# =====================================================================
# OUTLINE
# =====================================================================
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(12)
p.paragraph_format.space_after = Pt(12)
run = p.add_run("Outline")
set_run(run, size=16, bold=True)

outline = [
    ("1", "Introduction", "5"),
    ("1.1", "Database development", "5"),
    ("1.2", "Database system development", "6"),
    ("1.3", "Frontier research of databases", "6"),
    ("2", "Database applications", "6"),
    ("2.1", "Library management as a database application", "6"),
    ("2.2", "Other application domains", "7"),
    ("2.3", "Why a relational database for this project", "7"),
    ("3", "Specific application case: the Library Management System", "8"),
    ("3.1", "Requirements and scope", "8"),
    ("3.2", "ER diagram and design decisions", "9"),
    ("3.3", "Relational schema", "10"),
    ("3.4", "Views, triggers and stored procedures", "11"),
    ("3.5", "Demonstration queries", "12"),
    ("3.6", "Integrity, security and maintenance", "13"),
    ("4", "Performance analysis of the database", "14"),
    ("4.1", "Environment and methodology", "14"),
    ("4.2", "Benchmark results", "15"),
    ("4.3", "Why Q4 got slower", "16"),
    ("4.4", "Indexing and optimization", "17"),
    ("4.5", "Limitations and further work", "18"),
    ("5", "Conclusions", "18"),
    ("5.1", "Summary", "18"),
    ("5.2", "Contributions", "19"),
    ("5.3", "Future work", "19"),
    ("5.4", "Team", "19"),
    ("", "References", "19"),
]
for num, title, page in outline:
    p = doc.add_paragraph()
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.space_after = Pt(2)
    if num and "." not in num:
        p.paragraph_format.space_before = Pt(6)
    run = p.add_run(f"{num}  {title}" if num else title)
    set_run(run, size=12, bold=bool(num and "." not in num))
    tab_run = p.add_run(f"  {page}")
    set_run(tab_run, size=12)

para(doc, "", space_after=6)
para(doc, "Note: page numbers are provided for the printed copy. The electronic .docx can be "
          "refreshed with References → Table of Contents if an automatic field is preferred.",
     size=10, italic=True, space_after=0)

page_break(doc)

# =====================================================================
# 1. INTRODUCTION
# =====================================================================
h1(doc, "1. Introduction")

para(doc, "A database is an organised collection of data that is stored and managed so that "
          "many applications can read and update it efficiently and safely. Almost every "
          "organisation today depends on some form of database: a bank uses one to track "
          "accounts and transfers, a hospital uses one to manage patient records, a university "
          "uses one to organize students, courses and results, and a public library uses one to "
          "keep track of books, members and loans. The database management system (DBMS) is the "
          "software that sits between the applications and the data. It provides data definition, "
          "querying, constraint checking, concurrency control, recovery and security. Understanding "
          "both the data model and the DBMS is therefore essential for anyone who wants to build a "
          "reliable information system.", align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "1.1 Database development")

para(doc, "Database technology has moved from flat files and tape archives to centralized "
          "relational systems, then to object-oriented, object-relational, NoSQL and cloud "
          "databases. Early file-based systems stored each application in its own file, which "
          "led to data redundancy, inconsistency and difficult maintenance. The relational model, "
          "introduced by E. F. Codd in 1970, described data as relations (tables) with values "
          "drawn from domains and operations expressed in a declarative language. This idea made "
          "it possible to separate logical data structures from physical storage and to ask "
          "questions in a high-level language such as SQL rather than writing procedural loops.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "In the 1980s and 1990s, relational DBMSs became commercial products and SQL became a "
          "standard. Integrity constraints, transactions with atomicity and durability, and "
          "concurrency control moved from ad-hoc application code into the DBMS. The 2000s saw "
          "the growth of web applications and the need to handle very large and varied datasets, "
          "which motivated non-relational systems for some workloads. More recently, cloud "
          "databases, distributed SQL, in-memory stores and HTAP systems have blurred the line "
          "between transactional and analytical processing. At the same time, the relational model "
          "remains the default for business data because its semantics, constraints and tooling "
          "are well understood. The project reported here sits in this tradition: it uses a "
          "relational schema, SQL and a mature DBMS, while treating performance and design as "
          "first-class concerns.", align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "1.2 Database system development")

para(doc, "A database system is more than a set of tables. It includes the data, the schema, the "
          "DBMS software, the operating system, the hardware and the people and procedures that "
          "operate them. A typical DBMS architecture has a query processor that parses and "
          "optimises SQL, a storage manager that reads and writes pages, a transaction manager "
          "that enforces atomicity and isolation, a lock or concurrency manager, a buffer pool, "
          "and a recovery manager. The physical design—indexes, file organization, partitioning "
          "and storage—has a large effect on performance, while the logical design—entities, "
          "relationships, norms and constraints—has a large effect on correctness.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "Developing a database system follows a lifecycle. Requirements analysis identifies the "
          "facts that must be stored and the rules that must always hold. Conceptual design builds "
          "an entity-relationship model or a similar high-level representation. Logical design "
          "turns the model into tables, keys, data types and constraints, often using normal forms "
          "to reduce redundancy. Physical design chooses indexes, data types and storage options. "
          "Implementation loads the schema and data, then applications and scripts use the database. "
          "Testing checks correctness, constraints and performance, and operations cover backup, "
          "recovery, monitoring and change management. The project in this report follows this "
          "lifecycle on a small scale: a requirements list, an ER diagram, a ten-table schema, "
          "sample data, views, triggers, procedures, nine queries and a benchmark.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "1.3 Frontier research of databases")

para(doc, "Several research directions are relevant to the project. First, distributed and "
          "cloud databases aim to scale out while providing familiar SQL semantics; replication, "
          "sharding and consensus protocols are central. Second, automatic database management "
          "uses machine learning to recommend indexes, rewrite queries, tune parameters and detect "
          "anomalies. Third, HTAP systems combine transactional and analytical workloads in one "
          "platform, often by keeping an operational store and a snapshot for analytics. Fourth, "
          "vector databases support similarity search over embeddings, which is important for "
          "semantic search and AI applications, although they are not a replacement for relational "
          "constraint-heavy data. Fifth, data governance and privacy research addresses how to "
          "keep sensitive data reliable and compliant while still making it usable.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "For a small library system, these frontiers are mostly future directions rather than "
          "current requirements. The practical lessons are nonetheless relevant: a clear schema "
          "and constraints make later automation safer; indexes must be chosen from measured "
          "workloads rather than guessed; and a system should be designed so that storage, "
          "processing and backup can grow without rewriting the whole application.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

# =====================================================================
# 2. DATABASE APPLICATIONS
# =====================================================================
h1(doc, "2. Database applications")

h2(doc, "2.1 Library management as a database application")

para(doc, "A library manages a catalogue of titles, a collection of physical items, a population "
          "of members, and a history of loans and reservations. The catalogue answers questions "
          "such as which books are available, who wrote them, which publisher produced them and "
          "which category they belong to. The item-level data answers questions such as which "
          "copy is currently on loan and when it is due. The member data records identity, contact "
          "details, membership type and status. The loan and reservation data record transactions "
          "and holds. A library database must support registration, search, issue, return, "
          "reservation, renewal, fine calculation and reporting, and it must preserve history even "
          "when a book is returned or a member leaves.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The domain has several well-known design tensions. A title and a physical copy are "
          "different entities: many people may search for the same book, but only one person can "
          "borrow a particular copy at a time. An author may write several books, and a book may "
          "have several authors, so a many-to-many relationship is needed. A member may borrow "
          "several books but not an unlimited number, which is a business rule that can be "
          "enforced by a procedure or trigger. A reservation must eventually become ready, "
          "fulfilled, cancelled or expired, so its state must be explicit. These tensions explain "
          "the schema presented in Section 3.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "2.2 Other application domains")

para(doc, "The same patterns appear in other domains. An online store has products, inventory, "
          "customers, orders and order lines; a bank has accounts, customers, transactions and "
          "limits; a hospital has patients, appointments, providers and clinical records; a "
          "university has students, courses, teachers and grades; a transport company has "
          "vehicles, drivers, routes and trips. In each case, the database must represent entities "
          "and relationships, enforce business rules, support concurrency and provide an audit "
          "trail. The specific entities and rules differ, but the engineering workflow—requirements, "
          "conceptual model, logical and physical design, implementation, testing and operations—is "
          "broadly the same.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "NoSQL and other non-relational systems are useful when the data is naturally "
          "document-oriented, when the workload is extremely write-heavy and schema-flexible, or "
          "when the system must scale across many nodes with looser consistency. They are not a "
          "universal replacement for relational databases. A library loan system, for example, "
          "needs strong guarantees that a copy is not lent twice and that a loan is either fully "
          "recorded or not recorded at all; those requirements fit a transactional relational "
          "model well.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "2.3 Why a relational database for this project")

para(doc, "The relational model was chosen for four reasons. First, it provides a precise semantic "
          "foundation: tables, keys and relationships make the meaning of the data explicit. "
          "Second, it supports declarative queries, so the developer states what is wanted and "
          "the DBMS chooses an execution plan. Third, it offers mature support for constraints, "
          "transactions and concurrency, which are essential for a shared library. Fourth, SQL is "
          "a standard language with a large ecosystem of tools, drivers and educational material. "
          "The project therefore uses MySQL 8.0, a relational DBMS, and demonstrates the design "
          "with SQL scripts and a benchmark.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The choice does not mean that relational databases are always best. A system with "
          "unstructured documents, extreme scale or highly variable access patterns may be better "
          "served by another model. The point is to match the model to the requirements. For the "
          "library domain, where data is structured, relationships are meaningful and integrity "
          "matters, the relational model is a strong fit.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

# =====================================================================
# 3. SPECIFIC APPLICATION CASE
# =====================================================================
h1(doc, "3. Specific application case: the Library Management System")

para(doc, "This section describes the concrete application case: a library management system for "
          "a small campus library. The design documents, SQL scripts, sample data, benchmark code "
          "and this report are stored in the project's GitHub repository. The repository URL used "
          "in the submitted report should be the public address of the team's repository, for "
          "example https://github.com/YOUR-USERNAME/library-management-db. The repository is meant "
          "to let the instructor and other readers download the schema, inspect the data, run the "
          "benchmark and verify the claims in this report without asking the team for files.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "3.1 Requirements and scope")

para(doc, "The functional requirements were derived from the everyday work of a library. The system "
          "must maintain a catalogue of books and their authors, categories and publishers; it must "
          "track the physical copies of each title and their condition and location status; it must "
          "register members and record their membership type and status; it must issue copies to "
          "members, record due dates, process returns and calculate late fees; it must accept and "
          "fulfil reservations; and it must provide reports such as the current catalogue, overdue "
          "loans, most-borrowed titles and category summaries. The system must also keep the copy "
          "status consistent with the loan state and prevent obvious mistakes such as issuing an "
          "already-loaned copy or returning an already-returned loan.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The non-functional requirements include correctness (constraints and transactions), "
          "concurrency (two librarians must not be able to issue the last copy at the same time), "
          "performance (common catalogue and loan queries should respond quickly), usability "
          "(clear views and procedures for staff), maintainability (modular SQL files and a "
          "reproducible schema) and portability (the core DDL is standard SQL and runs on MySQL "
          "8.0; the benchmark can be re-run). The scope is a single library with a small sample "
          "collection. The sample data contain 22 titles, 32 copies, 15 members, 60 loans and 12 "
          "reservations. The performance benchmark is separate and larger: 800 books, 2,400 copies, "
          "500 members and 40,000 loans. The benchmark is not the daily-use collection; it is a "
          "controlled dataset for measuring how queries behave as data grows.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

make_table(
    doc,
    ["ID", "Requirement", "Where it is implemented"],
    [
        ["FR1", "Maintain books, ISBNs, titles, years, categories, publishers and languages.", "books, categories, publishers; Q1"],
        ["FR2", "Maintain authors and the many-to-many relationship with books.", "authors, authors_books; Q1"],
        ["FR3", "Maintain physical copies with unique codes, condition and status.", "book_copies; Q1, Q3"],
        ["FR4", "Register members with contact details, type and status.", "members; Q2, Q7"],
        ["FR5", "Issue a copy to a member, with a due date and a maximum of five active loans.", "sp_issue_book; trg_loan_copy_status"],
        ["FR6", "Return a copy, close the loan, calculate a late fee and free the copy.", "sp_return_book; trg_loan_return_copy"],
        ["FR7", "Accept reservations and mark them ready only when a copy is available.", "reservations; trg_reservation_ready_check; Q6"],
        ["FR8", "Produce catalogue, overdue, popularity and category reports.", "Q1-Q9 and the three views"],
        ["NFR1", "Enforce entity and referential integrity through keys and foreign keys.", "schema constraints"],
        ["NFR2", "Keep copy status consistent with loan state.", "triggers"],
        ["NFR3", "Run common queries efficiently as data grows.", "indexes; Section 4"],
        ["NFR4", "Be reproducible from SQL scripts and easy to inspect.", "01-04 SQL files, README, dump"],
    ],
    widths=[0.6, 3.6, 2.9],
    font_size=9,
)
caption(doc, "Table 1 — Functional and non-functional requirements for the Library Management System.")

para(doc, "The system is deliberately small enough to explain in a course report and large enough "
          "to show relationships, integrity rules and a measurable performance effect. It is not a "
          "full library automation system: it does not include acquisitions, publishers' orders, "
          "member fines payments, inter-library loans or a graphical user interface. Those are "
          "natural extensions, discussed in Section 5.3.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "3.2 ER diagram and design decisions")

para(doc, "The ER diagram (Figure 1) shows the main entities and their relationships. Categories, "
          "publishers and authors are reference entities. A category contains many books; a publisher "
          "publishes many books; an author writes many books, and a book may have several authors, "
          "which is represented by the associative table authors_books. A book has many physical "
          "copies, and each copy belongs to exactly one book. A member may have many loans and many "
          "reservations, while each loan concerns one copy and one member. A reservation concerns one "
          "member and one book. Librarians are staff members who perform issues and returns; they are "
          "kept as a separate table in this design so that staff roles can be extended without "
          "changing the member data.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

figure(doc, ER_FIGURE, width=6.2,
       cap="Figure 1 — ER diagram of the Library Management System (ten entities and their main relationships).")

para(doc, "The most important design decision is the separation of books and book_copies. A book "
          "record is a bibliographic entity: it has an ISBN, a title, a year, a category and a "
          "publisher. A copy record is an item: it has a unique code, an acquisition date, a condition "
          "and a status. If copy-level data were stored directly in the books table, a title with "
          "several copies would require repeated rows or a separate list, and queries about titles "
          "would become tangled with item-level status. Separating the entities lets the database "
          "say, for example, that a title has three copies, one of which is on loan and one of which "
          "is reserved, without duplicating the bibliographic description. The same logic explains "
          "why authors and books are many-to-many: a book can have several authors, and an author "
          "can write several books.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The loan table is the transaction table. It stores one row per loan, with the copy, the "
          "member, the loan date, the due date, the optional return date, the status and any fine. "
          "Keeping the return date in the same row preserves a complete history: a returned loan can "
          "still be counted in popularity and reports. The reservations table is separate because a "
          "reservation is a hold on a title, not a loan of a specific copy; a reservation may wait "
          "until a copy is available, then become ready, fulfilled or cancelled. This avoids "
          "assuming that a reservation has already assigned a physical copy.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The design also uses constraints to express rules that must always hold. Primary keys "
          "uniquely identify rows; foreign keys prevent orphaned references; unique constraints "
          "prevent duplicate ISBNs, member emails and copy codes; check constraints prevent negative "
          "copy counts, impossible dates and negative fines; and the trigger/procedure layer adds "
          "the business rules that are naturally procedural, such as the five-loan limit and the "
          "requirement that a ready reservation have an available copy.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "3.3 Relational schema")

para(doc, "The schema contains ten base tables: categories, publishers, authors, books, book_copies, "
          "authors_books, members, loans, reservations and librarians. The table below summarizes "
          "the primary key, the main foreign keys and the purpose of each table. The full definitions "
          "are in sql/01_schema.sql.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

make_table(
    doc,
    ["Table", "Primary key", "Main foreign keys", "Purpose"],
    [
        ["categories", "category_id", "—", "Classification of titles."],
        ["publishers", "publisher_id", "—", "Publishing house details."],
        ["authors", "author_id", "—", "Author profiles."],
        ["books", "book_id", "category_id → categories; publisher_id → publishers", "Bibliographic title and metadata."],
        ["book_copies", "copy_id", "book_id → books", "One row per physical copy and its status."],
        ["authors_books", "author_id, book_id", "author_id → authors; book_id → books", "Resolves many-to-many authors and books."],
        ["members", "member_id", "—", "Registered borrowers."],
        ["loans", "loan_id", "copy_id → book_copies; member_id → members", "Issue, return, due date and fine history."],
        ["reservations", "reservation_id", "member_id → members; book_id → books", "Holds on a title."],
        ["librarians", "librarian_id", "—", "Library staff and roles."],
    ],
    widths=[1.15, 1.25, 2.35, 2.75],
    font_size=9,
)
caption(doc, "Table 2 — Relational schema overview (ten base tables).")

para(doc, "The books table includes a total_copies column, which is a denormalized convenience value "
          "used for display and sanity checks. The authoritative copy count is the number of rows in "
          "book_copies. In a production system, total_copies could be maintained by a trigger or a "
          "view to avoid divergence; the project keeps it as descriptive data and uses the copy rows "
          "for availability. The loans table indexes member_id, copy_id and due_date because the most "
          "common queries filter by member, join by copy and look for overdue due dates. The "
          "book_copies table has an index on status and book_id to support availability checks. The "
          "books table has an index on title for catalogue search.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "Data types are chosen to be simple and portable: INT for surrogate keys, VARCHAR for "
          "short text, DATE for calendar dates, DECIMAL(6,2) for money, and ENUM for a small, stable "
          "set of statuses. The schema uses InnoDB, which supports transactions, foreign keys and "
          "row-level locking. The character set is utf8mb4, which can store multilingual text. These "
          "choices keep the example practical while illustrating real database design decisions.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "3.4 Views, triggers and stored procedures")

para(doc, "The database adds three views, three triggers and two stored procedures. Views provide "
          "read-only, easier-to-read projections of the normalized data. Triggers react to data "
          "changes and enforce rules that belong to the database. Stored procedures encapsulate "
          "multi-step business operations and can validate inputs before any change is made.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

make_table(
    doc,
    ["Name", "Type", "Purpose"],
    [
        ["v_available_books", "View", "Titles with authors, category, publisher and the number of available copies."],
        ["v_member_loans", "View", "Loans with member, book, copy, dates, status, fine and days overdue."],
        ["v_most_borrowed", "View", "Book titles with loan counts and available copies."],
        ["trg_loan_copy_status", "Trigger (AFTER INSERT)", "Set the copy to on_loan when a loan is inserted."],
        ["trg_loan_return_copy", "Trigger (AFTER UPDATE)", "Set the copy to available when a return date is first recorded."],
        ["trg_reservation_ready_check", "Trigger (BEFORE UPDATE)", "Reject a ready reservation without an available copy; set a three-day expiry."],
        ["sp_issue_book", "Procedure", "Validate member, copy and loan limit; insert a loan for N days."],
        ["sp_return_book", "Procedure", "Close a loan, compute a 0.50-per-day late fee, and let the trigger free the copy."],
    ],
    widths=[1.85, 1.35, 4.1],
    font_size=9,
)
caption(doc, "Table 3 — Views, triggers and stored procedures.")

para(doc, "The views are useful for presentation and for the demonstration queries. v_available_books "
          "combines a title with its authors, category, publisher and a count of available copies; "
          "the copy count is a correlated subquery so that the author join does not multiply the "
          "copies. v_member_loans adds a days_overdue column using GREATEST(DATEDIFF(CURDATE(), "
          "due_date), 0). v_most_borrowed aggregates loans per title. The views do not replace base "
          "tables; they make common questions easier to read and can hide complexity from staff.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The first trigger updates the copy to on_loan after a new loan row is inserted. The second "
          "updates the copy to available when a loan's return date changes from NULL to a date. The "
          "third runs before a reservation is updated to ready, checks that at least one copy is "
          "available, and fills an expiry date three days in the future if one is not supplied. "
          "These triggers demonstrate the principle that integrity rules can live in the database, "
          "where they apply to every client, not only to one application. They also show a trade-off: "
          "triggers add hidden work to writes and can be harder to debug, so they should be used "
          "for rules that are truly invariant, not for every business rule.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "sp_issue_book checks the loan period, the member's status, the copy's status and the "
          "member's active-loan count before inserting a loan. It raises a clear error with "
          "SQLSTATE '45000' when a check fails. The copy status change is handled by the trigger, "
          "which illustrates how a procedure and a trigger can cooperate. sp_return_book checks that "
          "the loan is still open, calculates the number of days past the due date, computes a fine "
          "of 0.50 per day, updates the loan and relies on the return trigger to make the copy "
          "available. Both procedures return useful result sets so that a client application can "
          "display the new loan or the fine.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The procedures and triggers are not the only layer of protection. The schema constraints "
          "still apply, and the application or a database administrator can inspect the definitions. "
          "Together they provide defense in depth: constraints guarantee structural integrity, "
          "triggers enforce state transitions, and procedures enforce operational rules.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "3.5 Demonstration queries")

para(doc, "The file sql/04_queries.sql contains nine read-only queries. Q1 lists the catalogue with "
          "authors, category, publisher and availability. Q2 lists current loans with member and "
          "book details. Q3 finds titles that have never been borrowed. Q4 ranks the top ten most "
          "borrowed titles using a correlated subquery. Q5 lists overdue loans and estimated fines. "
          "Q6 lists reservations that are ready for pickup and not expired. Q7 lists members with "
          "more than two loans. Q8 summarizes publishers and their titles/copies. Q9 gives a "
          "category summary with titles, copies, available copies and loans.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

make_table(
    doc,
    ["Query", "Purpose", "Main tables/views", "What the result shows"],
    [
        ["Q1", "Full catalogue with authors and availability", "v_available_books", "Titles, authors, category, publisher, total and available copies."],
        ["Q2", "Current loans", "v_member_loans", "Active loans, due dates, days overdue and status."],
        ["Q3", "Never-borrowed titles", "books, book_copies, loans", "Titles with no loan history."],
        ["Q4", "Top ten most borrowed", "books, book_copies, loans", "Ranking of titles by loan count."],
        ["Q5", "Overdue loans and fines", "loans, members, book_copies, books", "Days overdue and estimated 0.50-per-day fines."],
        ["Q6", "Reservations ready for pickup", "reservations, members, books", "Ready holds with expiry dates."],
        ["Q7", "Members with more than two loans", "members, loans", "Frequent borrowers and loan counts."],
        ["Q8", "Publisher summary", "publishers, books", "Titles and copies per publisher."],
        ["Q9", "Category summary", "categories, books, book_copies, loans", "Titles, copies, availability and loans per category."],
    ],
    widths=[0.55, 2.15, 2.25, 2.55],
    font_size=9,
)
caption(doc, "Table 4 — The nine demonstration queries.")

para(doc, "In the sample data, Q3 returns titles that have no loan history, including several "
          "literature and science titles. Q4 shows that a small number of titles account for many "
          "loans, which is typical of a library: a few popular books are borrowed repeatedly. Q5 "
          "shows that overdue loans can accumulate large estimated fines when the due date is far "
          "in the past; the procedure used for a real return would calculate the actual fine at "
          "return time. Q7 shows that most active members have a small number of loans, while a few "
          "have more. These results are deliberately simple but representative of the questions a "
          "library staff member asks.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The queries are read-only. They can be run repeatedly without changing the database, "
          "which makes them suitable for teaching and for verification. The performance section "
          "uses the same logical queries on a larger, synthetic dataset.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "3.6 Integrity, security and maintenance")

para(doc, "Integrity is enforced at several levels. The schema declares primary keys, foreign keys, "
          "unique constraints and check constraints. The triggers enforce copy-status transitions "
          "and the reservation-ready rule. The procedures enforce operational rules such as the "
          "five-loan limit and the open-loan check. The sql/04_queries.sql file includes commented "
          "integrity tests that show the expected errors: a duplicate ISBN, a negative copy count, "
          "a due date before the loan date, issuing an already-loaned copy, returning an already-"
          "returned loan, and marking a reservation ready when no copy is available.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The commented tests produce the following results when they are enabled one at a time:",
     space_after=3)
bullet(doc, "Test 1: inserting a book with an existing ISBN raises error 1062 (duplicate entry for uq_books_isbn).")
bullet(doc, "Test 2: inserting a book with total_copies = -1 raises error 3819 (check constraint chk_books_copies).")
bullet(doc, "Test 3: inserting a loan with due_date before loan_date raises error 3819 (check constraint chk_loans_dates).")
bullet(doc, "Test 4: calling sp_issue_book on an on-loan copy raises error 1644 (Copy is not available).")
bullet(doc, "Test 5: calling sp_return_book on an already-returned loan raises error 1644 (Loan not found or already returned).")
bullet(doc, "Test 6: setting a reservation to ready when the book has no available copy raises error 1644 from trg_reservation_ready_check.")

para(doc, "These tests show that the database rejects invalid data rather than silently storing an "
          "inconsistent state. The exact error numbers can vary slightly between MySQL versions, "
          "but the constraint or trigger that fires is the important part.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "Security and maintenance are also part of the design. The database user should have only "
          "the privileges needed by the application, secrets should be stored outside source code, "
          "and connections should use TLS where the network is not trusted. The project uses a local "
          "MySQL instance for development and assessment; a production deployment would need "
          "authentication, authorization, auditing, encrypted backups and a recovery plan. Regular "
          "mysqldump or physical backups, tested restores, monitoring and schema version control are "
          "standard maintenance tasks. The GitHub repository keeps the SQL scripts and the report in "
          "version control, which makes it possible to see what changed and to reproduce the "
          "environment.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The benchmark uses a separate library_perf schema so that the sample data in library_db "
          "are not disturbed. The performance test loads synthetic data, creates the benchmark views, "
          "times Q4 with and without the index, and writes performance/results.json. The report uses "
          "those measured values rather than estimates.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

# =====================================================================
# 4. PERFORMANCE ANALYSIS
# =====================================================================
h1(doc, "4. Performance analysis of the database")

h2(doc, "4.1 Environment and methodology")

para(doc, "The benchmark was run on MySQL 8.0.44 on the local Windows machine used for the project. "
          "The sample database library_db contains the small collection described in Section 3.1: "
          "22 books, 32 copies, 15 members, 60 loans and 12 reservations. To measure how queries "
          "behave as data grows, the performance test creates a separate schema named library_perf "
          "with 800 books, 2,400 copies (three per book), 500 members and 40,000 loans, plus 2,000 "
          "reservations. The benchmark schema uses the same table definitions and indexes as the "
          "main schema, but it does not load the triggers or procedures during the large data load; "
          "the reads that are benchmarked do not need them.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The test loads the data deterministically with a fixed random seed, creates the three "
          "benchmark views, warms up the cache, and times each query with the MySQL server clock. "
          "Q4 is the correlated top-ten query: for every book, it counts the loans of that book's "
          "copies and returns the ten highest counts. With the index on loans(copy_id), the count "
          "can be answered by index lookups. Without the index, the same correlated subquery must "
          "scan the loans table for each book's copies. The test drops the index (and, because the "
          "index also supports the foreign key on loans.copy_id, temporarily drops and recreates "
          "that foreign key), times Q4 once, recreates the index and foreign key, and times Q4 "
          "again. The other queries are timed with the index restored, using the best of three runs. "
          "Timings are in milliseconds; the best run is reported to reduce the effect of occasional "
          "scheduling noise.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "This is a read-heavy, single-client benchmark. It does not measure concurrent users, "
          "insert/update throughput, lock waits, recovery or network latency. It is intended to "
          "explain one important design decision—the value of an index on the foreign-key column "
          "used by the hot query—rather than to provide a production capacity benchmark.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "4.2 Benchmark results")

para(doc, f"The benchmark loaded {RESULTS['row_counts']['books']:,} books, "
          f"{RESULTS['row_counts']['book_copies']:,} copies, {RESULTS['row_counts']['members']:,} "
          f"members, {RESULTS['row_counts']['loans']:,} loans and "
          f"{RESULTS['row_counts']['reservations']:,} reservations. The server was "
          f"{RESULTS['server_version']}. Table 5 reports the timings. Q4 with the index took "
          f"{RESULTS['q4']['with_index_ms']:,.2f} ms; without the index it took "
          f"{RESULTS['q4']['without_index_ms']:,.2f} ms, a difference of about "
          f"{RESULTS['q4']['speedup']:,.0f} times.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

make_table(
    doc,
    ["Query", "Description", "With index (ms)", "Without index (ms)", "Notes"],
    [
        ["Q1", "Catalogue with authors and availability", f"{RESULTS['queries'][0]['median_ms']:,.2f}", "—", "View with correlated subqueries."],
        ["Q2", "Current loans", f"{RESULTS['queries'][1]['median_ms']:,.2f}", "—", "View over loans and members."],
        ["Q3", "Never-borrowed titles", f"{RESULTS['queries'][2]['median_ms']:,.2f}", "—", "NOT EXISTS with indexes."],
        ["Q4", "Top ten most borrowed", f"{RESULTS['queries'][3]['median_ms']:,.2f}", f"{RESULTS['q4']['without_index_ms']:,.2f}", f"About {RESULTS['q4']['speedup']:,.0f}× slower without the index."],
        ["Q5", "Overdue loans and fines", f"{RESULTS['queries'][4]['median_ms']:,.2f}", "—", "Date comparison and joins."],
        ["Q6", "Reservations ready for pickup", f"{RESULTS['queries'][5]['median_ms']:,.2f}", "—", "Filtered by status and expiry."],
        ["Q7", "Members with more than two loans", f"{RESULTS['queries'][6]['median_ms']:,.2f}", "—", "Grouping and HAVING over 40,000 loans."],
        ["Q8", "Publisher summary", f"{RESULTS['queries'][7]['median_ms']:,.2f}", "—", "Small dimension tables."],
        ["Q9", "Category summary", f"{RESULTS['queries'][8]['median_ms']:,.2f}", "—", "Correlated subqueries by category."],
    ],
    widths=[0.55, 2.15, 1.25, 1.55, 2.5],
    font_size=8.5,
)
caption(doc, "Table 5 — Benchmark results on MySQL 8.0.44 (milliseconds; Q4-with-index is the best of three runs, Q4-without-index is a single run).")

figure(doc, PERF_FIGURE, width=6.3,
       cap="Figure 2 — Q4 with and without the index on loans(copy_id), and the timings of Q1–Q9 on the scaled benchmark.")

para(doc, "The results show a clear separation between the queries that use indexes well and Q4 "
          "without its index. Q8 is the fastest at about 2.34 ms because it aggregates only the "
          "small publishers and books tables. Q3 and Q6 are also fast. Q7 is the slowest of the "
          "ordinary queries at about 54.01 ms because it groups all 40,000 loan rows by member and "
          "applies HAVING; it is still practical. Q4 with the index is 23.74 ms, comparable to Q1 "
          "and Q9. Without the index, Q4 jumps to 51,464.91 ms, which is not a modest slowdown but "
          "a change from a lookup-dominated query to a scan-dominated one.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The 51-second runtime is a single run and may vary with machine load, but the direction "
          "and scale of the effect are robust: the query touches many more rows when the index is "
          "absent. The benchmark writes the measured values to performance/results.json, so the "
          "numbers can be reproduced and re-run on another machine.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "4.3 Why Q4 got slower")

para(doc, "Q4 is a correlated subquery. Conceptually, the database processes the outer query one "
          "book at a time. For each book, it finds that book's copies and then counts the loans "
          "for those copies. With an index on loans(copy_id), each copy's loans can be found by an "
          "index range lookup; the cost grows roughly with the number of books, copies and index "
          "entries. Without the index, there is no quick way to find the loans for a given copy, "
          "so the engine may scan the loans table for each copy. If there are B books, C copies "
          "per book and L loans, the worst-case work is on the order of B × C × L row examinations. "
          "With 800 books, three copies and 40,000 loans, that is about 96 million candidate rows "
          "before any filtering. This is why Q4, which is milliseconds on the small sample, becomes "
          "extremely slow on the scaled data.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The regression is not caused by the Q4 text itself but by the interaction between the "
          "query shape and the available indexes. The optimizer chose a plan that used the "
          "book_copies(book_id) index to find copies and then had to access loans without a usable "
          "copy_id index. Adding idx_loans_copy changes the access path to an index lookup and "
          "removes the repeated full scans. The query is still logically the same; the physical "
          "plan is what changes. This is a general lesson: a query can be perfectly reasonable "
          "and still be slow if the index supporting its join key is missing, and the problem can "
          "appear only after the data grows.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "There is also a foreign-key dependency in this particular schema. The index on "
          "loans(copy_id) supports the foreign key from loans to book_copies, so the benchmark "
          "could not simply drop the index while the foreign key was present. It dropped the foreign "
          "key, dropped the index, ran the test, and then recreated both. This is a test-only "
          "operation on the separate benchmark schema; the main schema keeps its constraint and "
          "index. It also illustrates that indexes can serve double duty as support for constraints "
          "and for query performance.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The practical conclusion is that Q4 should not be evaluated only on a tiny sample. A "
          "query that looks instant with 60 loans can become unusable with 40,000 loans if the "
          "relevant index is missing. The benchmark makes that cost visible and gives a concrete "
          "reason to include the index in the physical design.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "4.4 Indexing and optimization")

para(doc, "The schema includes several indexes. The most important for this benchmark is "
          "idx_loans_copy on loans(copy_id), which supports the Q4 join and the foreign key. The "
          "schema also has idx_loans_member on loans(member_id), idx_loans_due on loans(due_date), "
          "idx_copies_status on book_copies(status, book_id) and idx_books_title on books(title). "
          "These indexes support common access paths: member loan history, overdue searches, "
          "availability counts and catalogue title searches.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

make_table(
    doc,
    ["Index", "Table/columns", "Purpose", "Observation"],
    [
        ["idx_loans_copy", "loans(copy_id)", "Join loans to copies; Q4; foreign key support", "Largest single effect: Q4 drops from 51,464.91 ms to 23.74 ms."],
        ["idx_loans_member", "loans(member_id)", "Member loan history and Q7", "Supports the member side of the loan table."],
        ["idx_loans_due", "loans(due_date)", "Overdue and due-date reports", "Helps range scans on due dates."],
        ["idx_copies_status", "book_copies(status, book_id)", "Availability counts and reservation checks", "Supports status-filtered copy lookups."],
        ["idx_books_title", "books(title)", "Catalogue title search", "Supports prefix/equality title searches."],
    ],
    widths=[1.45, 1.85, 2.25, 2.45],
    font_size=9,
)
caption(doc, "Table 6 — Indexes used in the library schema and their observed roles.")

para(doc, "Indexing is not free. Every index adds storage and can slow inserts, updates and deletes "
          "because the index structures must be maintained. The library workload is read-heavy, so "
          "the benefit usually outweighs the cost, but a designer should not index every column. "
          "Selective, frequently used access paths are good candidates; low-selectivity columns may "
          "not help much unless they are part of a composite index. Composite indexes can be more "
          "efficient than several single-column indexes when queries always use the same column "
          "order. Covering indexes can avoid table lookups when all needed columns are in the index, "
          "at the cost of a wider index. Statistics and the optimizer's cost model matter: an index "
          "is only useful if the optimizer chooses it, and stale or inaccurate statistics can lead "
          "to a poor plan.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "Further optimization would include using EXPLAIN and EXPLAIN ANALYZE to inspect plans, "
          "keeping statistics up to date, partitioning very large tables if needed, adding summary "
          "or materialized views for expensive reports, and benchmarking realistic concurrency. "
          "Schema design also matters: normalization reduces redundancy, but over-normalization can "
          "add joins; the project balances normalization with a few denormalized convenience values "
          "and indexes. The procedures and triggers add a small amount of write overhead, which is "
          "acceptable for the integrity they provide.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "4.5 Limitations and further work")

para(doc, "The benchmark has several limitations. The data is synthetic and generated with a fixed "
          "seed, so it does not represent the skew, query mix and access patterns of a real library. "
          "The test is single-client and read-only for the timing runs; it does not measure "
          "concurrency, locking, commit cost or recovery. The 51-second Q4 run is one run and may "
          "vary with the machine. The hardware and software configuration are not described in "
          "detail here, and results should be re-run on the target system. The benchmark schema "
          "omits triggers and procedures during the large load to keep the load fast, so the write "
          "path is not benchmarked. Finally, the comparison is with and without one index; a full "
          "optimizer study would compare multiple plans, indexes and schema designs.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "Future work could add concurrent users, a realistic workload of reads and writes, a "
          "larger and skew-distributed dataset, a user interface, authentication and role-based "
          "access, fine payment, acquisitions, renewal rules, automated backup and recovery tests, "
          "and a Docker Compose setup for reproducible deployment. It could also compare MySQL with "
          "MariaDB or a distributed SQL system, and explore automatic indexing recommendations. "
          "These extensions would make the project more complete without changing its core design.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

# =====================================================================
# 5. CONCLUSIONS
# =====================================================================
h1(doc, "5. Conclusions")

h2(doc, "5.1 Summary")

para(doc, "This project designed and implemented a Library Management System as a relational "
          "database. The requirements covered a catalogue, physical copies, members, loans, "
          "reservations and staff. The schema contains ten tables with keys, foreign keys, checks "
          "and indexes. Three views, three triggers and two stored procedures implement common "
          "read models, state transitions and operational operations. Nine queries demonstrate the "
          "day-to-day reporting needs. A scaled benchmark measured the queries on MySQL 8.0.44 and "
          "showed that the top-borrowed-titles query is dramatically faster with an index on "
          "loans(copy_id) than without one.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The main technical lesson is that correct design and fast design are related but not "
          "identical. Normalization and constraints make the data trustworthy; indexes and physical "
          "design make it usable; and testing with realistic scale reveals problems that small "
          "examples hide. The Q4 regression is a clear example: the same query is fine on a small "
          "sample and becomes a 51-second operation when the index is absent and the data grows.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "5.2 Contributions")

para(doc, "The team produced a reproducible SQL implementation (schema, sample data, views, triggers, "
          "procedures and queries), a synthetic benchmark and a report that ties the results to the "
          "design decisions. The project demonstrates the separation of books and copies, the use "
          "of a many-to-many author relationship, transactional loan history, trigger-based status "
          "consistency, procedure-based validation and index-driven performance tuning. The design "
          "documents and code are stored in the GitHub repository "
          "https://github.com/YOUR-USERNAME/library-management-db, which also contains the final "
          "report and the database dump.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

para(doc, "The repository is intended to be public so that the instructor can inspect the design, "
          "run the scripts and verify the benchmark. The dump library_db_dump.sql provides an "
          "electronic copy of the database produced by MySQL, and the report explains how to recreate "
          "and re-run everything.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "5.3 Future work")

para(doc, "Future work could expand the sample data and benchmark, add concurrent testing, implement "
          "a staff interface, add authentication and roles, support renewals and fine payments, and "
          "add acquisitions and inventory management. The team could also explore alternative "
          "storage engines, distributed deployment, automated index tuning and a comparison with "
          "other database systems. A formal test suite and a containerized setup would make the "
          "project easier to reproduce. Each of these extensions would need its own requirements and "
          "measurement plan.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

h2(doc, "5.4 Team")

para(doc, "The project was completed by MOURAD LILI (202453080020) and HAMSATE MOHAMED AMINE "
          "(202453080006), students in the Computer Science and Technology program. The two team "
          "members worked together on the requirements, schema, implementation, testing, benchmark "
          "and report. The final electronic report was prepared for submission to the instructor and "
          "the printed copy was prepared for the class monitor.",
     align=WD_ALIGN_PARAGRAPH.JUSTIFY)

# =====================================================================
# REFERENCES
# =====================================================================
h1(doc, "References")

references = [
    "Elmasri, R., & Navathe, S. B. (2017). Fundamentals of Database Systems (7th ed.). Pearson.",
    "Silberschatz, A., Korth, H. F., & Sudarshan, S. (2019). Database System Concepts (7th ed.). McGraw-Hill.",
    "Date, C. J. (2004). An Introduction to Database Systems (5th ed.). Addison-Wesley.",
    "Coronel, C., & Morris, S. (2019). Database Systems: Design, Implementation, & Management (13th ed.). Cengage.",
    "Connolly, T., & Begg, C. (2015). Database Systems: A Practical Approach to Design, Implementation, and Management (6th ed.). Pearson.",
    "Karwin, B. (2010). SQL Antipatterns: Avoiding the Pitfalls of Programming with SQL. Pragmatic Bookshelf.",
    "Oracle Corporation. (2024). MySQL 8.0 Reference Manual. https://dev.mysql.com/doc/refman/8.0/en/",
    "MySQL Community Team. (2024). MySQL 8.0 User Manual. https://dev.mysql.com/doc/",
    "Codd, E. F. (1970). A Relational Model of Data for Large Shared Data Banks. Communications of the ACM, 13(6), 377–387.",
    "Power, R. (2013). SQL Performance Query Tuning. Packt Publishing.",
]
for ref in references:
    p = doc.add_paragraph()
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.left_indent = Inches(0.35)
    p.paragraph_format.first_line_indent = Inches(-0.35)
    run = p.add_run(ref)
    set_run(run, size=11)

# =====================================================================
# Save and report word count
# =====================================================================
OUTPUT.parent.mkdir(parents=True, exist_ok=True)
doc.save(OUTPUT)

body_words = sum(len(p.text.split()) for p in doc.paragraphs)
table_words = 0
for table in doc.tables:
    for row in table.rows:
        for cell in row.cells:
            table_words += len(cell.text.split())
print(f"Saved {OUTPUT}")
print(f"Paragraph words: {body_words}")
print(f"Table words: {table_words}")
print(f"Total words: {body_words + table_words}")
