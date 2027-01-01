"""Runs the pipeline on the 50,000 collisions of 2010 that the app has.

The result goes to test/data, where a test of the app compares it bin by bin
with the histograms made in Dart.
"""

import json
from pathlib import Path

import awkward as ak
import numpy as np

from dimuon import DimuonHistograms, Histogram, invariant_mass, region_index, select_pairs

ROOT = Path(__file__).parent.parent
OUTPUT = ROOT / "test" / "data" / "python_2010.json"


def read_csv(path):
    """Gives the CSV the same shape as the events of the ROOT file."""
    # Columns: 0 run, 1 event, 2-10 muon 1, 11-19 muon 2, 20 mass.
    def pair(first, second):
        return np.loadtxt(path, delimiter=",", skiprows=1, usecols=(first, second))

    pt = pair(7, 16)
    return ak.Array(
        {
            "nMuon": np.full(len(pt), 2),
            "Muon_pt": pt,
            "Muon_eta": pair(8, 17),
            "Muon_phi": pair(9, 18),
            "Muon_charge": pair(10, 19).astype(int),
        }
    )


def main():
    histograms = DimuonHistograms()
    screen = Histogram(2, 110, 216)  # the one of the Histogram screen
    for path in sorted((ROOT / "assets" / "data").glob("MuRun2010B_*.csv")):
        events = read_csv(path)
        histograms.add(events)
        pt, eta, phi = select_pairs(events)
        screen.fill(invariant_mass(pt, eta, phi), region_index(eta))

    result = {**histograms.to_dict(), "screen": screen.to_dict()}
    OUTPUT.parent.mkdir(exist_ok=True)
    OUTPUT.write_text(json.dumps(result, separators=(",", ":")), encoding="utf-8")
    print(
        f"{histograms.events_read:,} events read, "
        f"{histograms.selected.sum():,} selected -> {OUTPUT.name}"
    )


if __name__ == "__main__":
    main()
