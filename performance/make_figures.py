#!/usr/bin/env python3
"""
Create the two figures used in the course report:

  docs/er_diagram.png          - Figure 1, ER diagram
  docs/figure2_performance.png - Figure 2, benchmark results (Q4 with/without
                                the index and Q1-Q9 timings)

Run from the project root:  python performance/make_figures.py
"""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

BASE = Path(__file__).resolve().parent.parent
DOCS = BASE / "docs"
DOCS.mkdir(exist_ok=True)

# ---------------------------------------------------------------------
# Figure 1 - ER diagram
# ---------------------------------------------------------------------
def entity(ax, x, y, w, h, title, attributes, colour="#e8f1fb"):
    box = FancyBboxPatch(
        (x, y), w, h,
        boxstyle="round,pad=0.6,rounding_size=1.2",
        linewidth=1.4, edgecolor="#2b4c7e", facecolor=colour,
    )
    ax.add_patch(box)
    ax.text(x + w / 2, y + h - 2.2, title, ha="center", va="top",
            fontsize=10.5, fontweight="bold", color="#1b2f4b")
    for i, attr in enumerate(attributes):
        ax.text(x + 1.6, y + h - 6.0 - i * 2.55, attr, ha="left", va="top",
                fontsize=7.6, family="monospace", color="#22313f")


def arrow(ax, p1, p2, label=None, rad=0.0):
    ax.annotate(
        "", xy=p2, xytext=p1,
        arrowprops=dict(arrowstyle="<|-|>", color="#4a5b6b", lw=1.1,
                        connectionstyle=f"arc3,rad={rad}"),
    )
    if label:
        ax.text((p1[0] + p2[0]) / 2, (p1[1] + p2[1]) / 2 + 1.2, label,
                ha="center", fontsize=7.5, color="#33475b")


def make_er_diagram():
    fig, ax = plt.subplots(figsize=(16, 10))
    ax.set_xlim(0, 100)
    ax.set_ylim(0, 100)
    ax.axis("off")

    ax.text(50, 97.5, "Figure 1 — ER diagram: Library Management System",
            ha="center", fontsize=17, fontweight="bold", color="#1b2f4b")

    # Row 1: reference / dimension entities
    entity(ax, 2, 80, 18, 14, "categories",
           ["category_id PK", "name UNIQUE", "description"], "#e8f1fb")
    entity(ax, 24, 80, 18, 14, "publishers",
           ["publisher_id PK", "name", "email UNIQUE", "phone"], "#e8f1fb")
    entity(ax, 46, 80, 18, 14, "authors",
           ["author_id PK", "first_name", "last_name", "nationality"], "#e8f1fb")
    entity(ax, 70, 80, 20, 14, "librarians",
           ["librarian_id PK", "email UNIQUE", "role", "shift"], "#eef7ee")

    # Row 2: core catalogue
    entity(ax, 24, 52, 22, 18, "books",
           ["book_id PK", "isbn UNIQUE", "title", "publication_year",
            "category_id FK", "publisher_id FK", "total_copies"], "#fdf1e3")
    entity(ax, 2, 52, 18, 14, "authors_books",
           ["author_id PK/FK", "book_id PK/FK"], "#f3ecf7")
    entity(ax, 60, 52, 22, 18, "book_copies",
           ["copy_id PK", "book_id FK", "copy_code UNIQUE", "condition",
            "status"], "#e6f4ea")

    # Row 3: transaction entities
    entity(ax, 2, 24, 18, 16, "members",
           ["member_id PK", "email UNIQUE", "membership_type", "status"], "#fdf1e3")
    entity(ax, 28, 24, 22, 18, "loans",
           ["loan_id PK", "copy_id FK", "member_id FK", "loan_date",
            "due_date", "return_date", "status", "fine_amount"], "#fdeaea")
    entity(ax, 62, 24, 24, 18, "reservations",
           ["reservation_id PK", "member_id FK", "book_id FK",
            "reservation_date", "expiry_date", "status"], "#fff4d6")

    # Relationships
    arrow(ax, (11, 80), (30, 70), "1 \n many")
    arrow(ax, (33, 80), (40, 70), "1 \n many")
    arrow(ax, (55, 80), (20, 66), "1 \n many", rad=-0.15)
    arrow(ax, (35, 52), (20, 54), "1 \n many", rad=-0.2)
    arrow(ax, (46, 60), (60, 60), "1 \n many")
    arrow(ax, (11, 24), (34, 42), "1 \n many", rad=-0.1)
    arrow(ax, (82, 52), (48, 42), "1 \n many", rad=0.25)
    arrow(ax, (11, 24), (70, 36), "1 \n many", rad=-0.2)
    arrow(ax, (52, 52), (70, 42), "1 \n many", rad=0.15)

    ax.text(50, 12,
            "books 1────* book_copies;  members 1────* loans;  book_copies 1────* loans\n"
            "authors M────N books through authors_books;  members/books 1────* reservations",
            ha="center", fontsize=9.5, color="#33475b",
            bbox=dict(boxstyle="round,pad=0.5", facecolor="white", edgecolor="#b9c6d2"))

    ax.text(99, 92, "librarians are staff\nwho perform issues/\nreturns; the core\nschema keeps them\nseparate from loans",
            ha="right", va="top", fontsize=8, color="#5b6b7b",
            bbox=dict(boxstyle="round,pad=0.4", facecolor="#f7f7f7", edgecolor="#cccccc"))

    fig.tight_layout()
    out = DOCS / "er_diagram.png"
    fig.savefig(out, dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    return out


# ---------------------------------------------------------------------
# Figure 2 - benchmark results
# ---------------------------------------------------------------------
def make_performance_figure():
    data = json.loads((BASE / "performance" / "results.json").read_text(encoding="utf-8"))
    q4 = data["q4"]
    queries = data["queries"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 5.4))

    labels = ["Q4 with\nindex", "Q4 without\nindex"]
    values = [q4["with_index_ms"], q4["without_index_ms"]]
    bars = ax1.bar(labels, values, color=["#2e7d32", "#c62828"], width=0.55)
    ax1.set_yscale("log")
    ax1.set_ylabel("Execution time (ms, log scale)")
    ax1.set_title("Q4: top-10 borrowed titles", fontsize=12, fontweight="bold")
    ax1.grid(axis="y", alpha=0.3, which="both")
    for bar, value in zip(bars, values):
        ax1.text(bar.get_x() + bar.get_width() / 2, value * 1.25,
                 f"{value:,.2f} ms", ha="center", fontsize=9)
    ax1.text(0.5, 0.04,
             f"without index: {q4['speedup']:,.0f}× slower",
             transform=ax1.transAxes, ha="center", fontsize=10,
             bbox=dict(boxstyle="round,pad=0.4", facecolor="#fff3f3", edgecolor="#c62828"))

    ids = [q["id"] for q in queries]
    times = [q["median_ms"] for q in queries]
    colors = ["#1565c0" if qid != "Q4" else "#ef6c00" for qid in ids]
    ax2.bar(ids, times, color=colors, width=0.65)
    ax2.set_ylabel("Median execution time (ms)")
    ax2.set_title("Q1–Q9 on the scaled benchmark", fontsize=12, fontweight="bold")
    ax2.grid(axis="y", alpha=0.3)
    ax2.tick_params(axis="x", rotation=0)
    for i, value in enumerate(times):
        ax2.text(i, value + max(times) * 0.015, f"{value:.1f}", ha="center", fontsize=7.5)

    fig.suptitle("Figure 2 — MySQL 8.0.44 benchmark (800 books, 2,400 copies, 500 members, 40,000 loans)",
                 fontsize=13, fontweight="bold")
    fig.tight_layout(rect=(0, 0, 1, 0.94))
    out = DOCS / "figure2_performance.png"
    fig.savefig(out, dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    return out


if __name__ == "__main__":
    print(make_er_diagram())
    print(make_performance_figure())
