"""Draws the dimuon spectrum of 2012 from the JSON of the app."""

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")  # only saves the image, without a window
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).parent.parent
INPUT = ROOT / "assets" / "data" / "dimuon_2012.json"
OUTPUT = ROOT / "docs" / "dimuon_spectrum_2012.png"

INK = "#1B1930"
MUTED = "#5F5A74"
LINE = "#5835D9"
FILL = "#EEE9FF"

# Name, mass in GeV, position of the label (mass and height above the peak).
PEAKS = [
    ("η", 0.548, 0.50, 1.7),
    ("ρ/ω", 0.780, 0.76, 2.6),
    ("φ", 1.019, 1.10, 1.7),
    ("J/ψ", 3.097, 2.85, 1.6),
    ("ψ(2S)", 3.686, 4.45, 2.6),
    ("Υ(1S)", 9.460, 7.6, 1.5),
    ("Υ(2S)", 10.023, 11.3, 5.6),
    ("Υ(3S)", 10.355, 14.3, 2.9),
    ("Z", 91.19, 91.19, 1.6),
]


def main():
    data = json.loads(INPUT.read_text(encoding="utf-8"))
    spectrum = data["spectrum"]
    counts = np.array(spectrum["counts"]["all"])
    edges = np.geomspace(spectrum["low"], spectrum["high"], spectrum["bins"] + 1)

    plt.rcParams.update({"font.family": "DejaVu Sans", "text.color": INK})
    figure, axes = plt.subplots(figsize=(12, 7), dpi=160)
    axes.stairs(counts, edges, fill=True, color=FILL)
    axes.stairs(counts, edges, color=LINE, linewidth=1.3)
    axes.set_xscale("log")
    axes.set_yscale("log")
    axes.set_xlim(spectrum["low"], spectrum["high"])
    axes.set_ylim(counts[counts > 0].min() * 0.6, counts.max() * 5)

    def height(mass):
        position = np.searchsorted(edges, mass) - 1
        return counts[position - 3 : position + 4].max()

    for name, mass, label_mass, factor in PEAKS:
        top = height(mass)
        axes.annotate(
            name,
            xy=(mass, top * 1.06),
            xytext=(label_mass, top * factor),
            ha="center",
            va="bottom",
            fontsize=13,
            fontweight="bold",
            color=LINE,
            arrowprops={"arrowstyle": "-", "color": LINE, "linewidth": 0.8},
        )
    axes.annotate(
        "Not a particle:\neffect of the trigger",
        xy=(30, height(30) * 1.1),
        xytext=(30, height(30) * 2.6),
        ha="center",
        va="bottom",
        fontsize=9.5,
        color=MUTED,
        arrowprops={"arrowstyle": "-", "color": MUTED, "linewidth": 0.8},
    )

    ticks = [0.5, 1, 2, 5, 10, 20, 50, 100]
    axes.set_xticks(ticks, [f"{tick:g}" for tick in ticks])
    axes.minorticks_off()
    axes.grid(color="#E5E1EF", linewidth=0.7)
    axes.set_axisbelow(True)
    for side in ("top", "right"):
        axes.spines[side].set_visible(False)
    for side in ("left", "bottom"):
        axes.spines[side].set_color("#C7BFE5")
    axes.tick_params(colors=MUTED, labelsize=11, length=0)
    axes.set_xlabel("Invariant mass of the two muons (GeV)", fontsize=12, color=INK)
    axes.set_ylabel("Collisions per bin", fontsize=12, color=INK)

    selected = data["events_selected"]["all"] / 1e6
    read = data["events_read"] / 1e6
    figure.suptitle(
        "Particles that decay into two muons",
        x=0.065, y=0.975, ha="left", fontsize=19, fontweight="bold",
    )
    figure.text(
        0.065, 0.895,
        f"{selected:.1f} million pairs of opposite charge, from {read:.1f} million "
        "collisions recorded by CMS in 2012 at 8 TeV",
        fontsize=12, color=MUTED,
    )
    figure.text(
        0.065, 0.015,
        "1,000 bins, equally wide in log(mass). "
        f"Data: CERN Open Data, record {data['dataset']['record']}, "
        f"DOI {data['dataset']['doi']} (CC0)",
        fontsize=9, color=MUTED,
    )
    figure.subplots_adjust(left=0.065, right=0.985, top=0.87, bottom=0.115)
    OUTPUT.parent.mkdir(exist_ok=True)
    figure.savefig(OUTPUT)
    print(f"Saved {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
