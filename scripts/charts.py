#!/usr/bin/env python3
"""
Draw the two README charts as SVG (standard library only):

  analysis/chart_outcomes.svg  outcome of the 60 tests per model and prompt (RQ1, RQ2)
  analysis/chart_mutants.svg   planted bugs caught by the correct tests (RQ4)

Reads results/results.csv, analysis/labels.csv and results/mutation_results.csv.

  python scripts/charts.py
"""

import csv
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GROUPS = [("gemini-3.5-flash", "A"), ("gemini-3.5-flash", "B"),
          ("gpt-oss-120b", "A"), ("gpt-oss-120b", "B")]
NAMES = {"gemini-3.5-flash": "Gemini 3.5 Flash", "gpt-oss-120b": "gpt-oss-120b"}
PROMPT = {"A": "A: test case only", "B": "B: + source code"}

# Reference palette (validated light and dark), categorical slots 1-4 in fixed order.
STYLE = """<style>
  .surface { fill: #ffffff; } .ink { fill: #191919; } .ink2 { fill: #666666; }
  .axis { stroke: #c2c2c2; } .grid { stroke: #e7e7e7; }
  .s1 { fill: #257de0; } .s2 { fill: #f47230; } .s3 { fill: #00b894; } .s4 { fill: #f2a600; }
  .on { fill: #ffffff; } .on4 { fill: #0b0b0b; }
  text { font-family: system-ui, -apple-system, "Segoe UI", sans-serif; }
  @media (prefers-color-scheme: dark) {
    .surface { fill: #191919; } .ink { fill: #efefef; } .ink2 { fill: #9c9c9c; }
    .axis { stroke: #474747; } .grid { stroke: #303030; }
    .s1 { fill: #338ced; } .s2 { fill: #e76624; } .s3 { fill: #00a888; } .s4 { fill: #d28e05; }
  }
</style>"""


def read(path):
    with (ROOT / path).open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def text(x, y, s, cls="ink", size=13, anchor="start", weight="normal"):
    return (f'<text x="{x}" y="{y}" class="{cls}" font-size="{size}" text-anchor="{anchor}" '
            f'font-weight="{weight}">{esc(s)}</text>')


def row_label(x, y, model, variant):
    return (text(x, y - 3, NAMES[model], "ink", 13, "end", "600")
            + text(x, y + 13, PROMPT[variant], "ink2", 11, "end"))


def outcomes_chart():
    results, labels = read("results/results.csv"), read("analysis/labels.csv")
    segs = [("correct", "Passed, labelled correct", "s1", "on"),
            ("weakwrong", "Passed, labelled weak or wrong", "s2", "on"),
            ("failed", "Ran but failed", "s3", "on"),
            ("compile_error", "Did not compile", "s4", "on4")]
    W, left, bar_w, bar_h, gap_y, top = 780, 170, 560, 30, 26, 92
    unit = bar_w / 60
    H = top + len(GROUPS) * (bar_h + gap_y) + 30
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" '
           f'role="img" aria-labelledby="t1 d1">',
           '<title id="t1">Outcome of 60 generated tests per model and prompt</title>',
           '<desc id="d1">Stacked bars. ' + "; ".join(
               f"{NAMES[m]} prompt {v}: " + ", ".join(f"{n} {s}" for s, n in counts.items())
               for (m, v), counts in [((m, v), _counts(results, labels, m, v)) for m, v in GROUPS])
           + '</desc>', STYLE, f'<rect class="surface" width="{W}" height="{H}"/>',
           text(20, 28, "What happened to the 60 generated tests", "ink", 16, weight="600"),
           text(20, 48, "Each bar is 60 tests (one per test case). Numbers are counts.", "ink2", 12)]
    # legend, one row above the plot
    lx = 20
    for _, name, cls, _ in segs:
        out.append(f'<rect x="{lx}" y="62" width="12" height="12" rx="2" class="{cls}"/>')
        out.append(text(lx + 18, 72, name, "ink2", 12))
        lx += 18 + len(name) * 6.6 + 22
    # gridlines at 0, 15, 30, 45, 60
    plot_bottom = top + len(GROUPS) * (bar_h + gap_y) - gap_y + 6
    for t in range(0, 61, 15):
        x = left + t * unit
        out.append(f'<line x1="{x}" y1="{top - 6}" x2="{x}" y2="{plot_bottom}" class="grid" stroke-width="1"/>')
        out.append(text(x, plot_bottom + 16, str(t), "ink2", 11, "middle"))
    for i, (m, v) in enumerate(GROUPS):
        y = top + i * (bar_h + gap_y)
        out.append(row_label(left - 12, y + bar_h / 2, m, v))
        counts = _counts(results, labels, m, v)
        x = left
        for key, name, cls, on in segs:
            n = counts[key]
            if not n:
                continue
            w = n * unit
            out.append(f'<rect x="{x:.1f}" y="{y}" width="{max(w - 2, 1):.1f}" height="{bar_h}" rx="3" '
                       f'class="{cls}"><title>{esc(NAMES[m])} {v}: {n} {esc(name.lower())}</title></rect>')
            if w >= 20:
                out.append(text(round(x + (w - 2) / 2, 1), y + bar_h / 2 + 4.5, str(n), on, 12,
                                "middle", "600"))
            x += w
    out.append("</svg>")
    (ROOT / "analysis" / "chart_outcomes.svg").write_text("\n".join(out) + "\n", encoding="utf-8")


def _counts(results, labels, model, variant):
    rs = [r for r in results if r["model"] == model and r["variant"] == variant]
    ls = Counter(r["label"] for r in labels if r["model"] == model and r["variant"] == variant)
    oc = Counter(r["outcome"] for r in rs)
    return {"correct": ls["correct"], "weakwrong": ls["weak"] + ls["wrong"],
            "failed": oc["failed"], "compile_error": oc["compile_error"]}


def mutants_chart():
    rows = read("results/mutation_results.csv")
    total = len({r["mutant"] for r in rows})
    caught = {g: len({r["mutant"] for r in rows if (r["model"], r["variant"]) == g and r["caught"] == "yes"})
              for g in GROUPS}
    W, left, bar_w, bar_h, gap_y, top = 780, 170, 500, 26, 28, 70
    unit = bar_w / total
    H = top + len(GROUPS) * (bar_h + gap_y) + 30
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" '
           f'role="img" aria-labelledby="t2 d2">',
           '<title id="t2">Planted bugs caught by the correct tests</title>',
           '<desc id="d2">Bars. ' + "; ".join(f"{NAMES[m]} prompt {v}: {caught[(m, v)]} of {total}"
                                              for m, v in GROUPS) + '</desc>',
           STYLE, f'<rect class="surface" width="{W}" height="{H}"/>',
           text(20, 28, f"Planted bugs caught (out of {total})", "ink", 16, weight="600"),
           text(20, 48, "Using only the generated tests labelled correct. A bug counts as caught "
                        "if at least one of them fails on it.", "ink2", 12)]
    plot_bottom = top + len(GROUPS) * (bar_h + gap_y) - gap_y + 6
    for t in range(0, total + 1, 2):
        x = left + t * unit
        out.append(f'<line x1="{x}" y1="{top - 6}" x2="{x}" y2="{plot_bottom}" class="grid" stroke-width="1"/>')
        out.append(text(x, plot_bottom + 16, str(t), "ink2", 11, "middle"))
    for i, g in enumerate(GROUPS):
        y = top + i * (bar_h + gap_y)
        out.append(row_label(left - 12, y + bar_h / 2, *g))
        n = caught[g]
        w = n * unit
        if n:
            out.append(f'<rect x="{left}" y="{y}" width="{w:.1f}" height="{bar_h}" rx="3" class="s1">'
                       f'<title>{esc(NAMES[g[0]])} {g[1]}: {n} of {total}</title></rect>')
        out.append(text(round(left + w + 8, 1), y + bar_h / 2 + 4.5, f"{n}/{total}", "ink", 13,
                        weight="600"))
    out.append("</svg>")
    (ROOT / "analysis" / "chart_mutants.svg").write_text("\n".join(out) + "\n", encoding="utf-8")


if __name__ == "__main__":
    outcomes_chart()
    mutants_chart()
    print("Wrote analysis/chart_outcomes.svg and analysis/chart_mutants.svg")
