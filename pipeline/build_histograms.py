"""Turns the 61 million events of 2012 into the small JSON read by the app."""

import json
import time
from pathlib import Path

import psutil
import uproot

from dimuon import DimuonHistograms
from download import DATA_FILE

OUTPUT = Path(__file__).parent.parent / "assets" / "data" / "dimuon_2012.json"
# Muon_mass is not read: it is the same constant for every muon.
BRANCHES = ["nMuon", "Muon_pt", "Muon_eta", "Muon_phi", "Muon_charge"]
CHUNK = "100 MB"

DATASET = {
    "title": "DoubleMuParked dataset from 2012 in NanoAOD format reduced on muons",
    "author": "Stefan Wunsch",
    "publisher": "CERN Open Data Portal",
    "record": 12341,
    "doi": "10.7483/OPENDATA.CMS.LVG5.QT81",
    "license": "CC0-1.0",
}


def peak_memory():
    """Largest amount of RAM used by this process so far, in bytes."""
    info = psutil.Process().memory_info()
    if hasattr(info, "peak_wset"):  # Windows
        return info.peak_wset
    import resource

    return resource.getrusage(resource.RUSAGE_SELF).ru_maxrss * 1024  # Linux


def main():
    with uproot.open(DATA_FILE) as file:
        total = file["Events"].num_entries

    histograms = DimuonHistograms()
    start = time.perf_counter()
    # Only one chunk is in memory at a time.
    for events in uproot.iterate(
        f"{DATA_FILE}:Events", BRANCHES, step_size=CHUNK, library="ak"
    ):
        histograms.add(events)
        print(f"\r{histograms.events_read / total:6.1%}", end="", flush=True)
    seconds = time.perf_counter() - start
    print()

    if histograms.events_read != total:
        raise RuntimeError("Some events were not read")

    result = {"dataset": DATASET, **histograms.to_dict()}
    OUTPUT.write_text(json.dumps(result, separators=(",", ":")), encoding="utf-8")

    selected = result["events_selected"]["all"]
    print(f"Events read      {total:,}")
    print(f"Events selected  {selected:,} ({selected / total:.1%})")
    print(f"Time             {seconds:.1f} s")
    print(f"Speed            {total / seconds:,.0f} events/s")
    print(f"Peak memory      {peak_memory() / 1e6:,.0f} MB")
    print(f"Output           {OUTPUT.name}, {OUTPUT.stat().st_size / 1e3:,.0f} kB")


if __name__ == "__main__":
    main()
