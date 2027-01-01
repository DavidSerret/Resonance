"""Selection, invariant mass and histograms of muon pairs.

Same rules as the app, but on millions of collisions at once: every function
works with whole arrays, never with one collision at a time.
"""

import awkward as ak
import numpy as np

MUON_MASS = 0.10566  # GeV, the value used by the app

# Region of the detector, from the largest |eta| of the two muons.
REGIONS = ["barrel", "overlap", "endcap"]


def select_pairs(events):
    """Keeps the events with exactly two muons of opposite charge.

    Returns pt, eta and phi as tables with one row per event and two columns.
    """
    two = events[events["nMuon"] == 2]
    charge = ak.to_numpy(two["Muon_charge"])
    opposite = charge[:, 0] != charge[:, 1]
    # The file has 32 bit numbers. The mass needs 64 bits, because it
    # subtracts large numbers that are almost equal.
    return tuple(
        ak.to_numpy(two[name]).astype(np.float64)[opposite]
        for name in ("Muon_pt", "Muon_eta", "Muon_phi")
    )


def invariant_mass(pt, eta, phi):
    """M^2 = E^2 - p^2, with the sum of both muons."""
    px = pt * np.cos(phi)
    py = pt * np.sin(phi)
    pz = pt * np.sinh(eta)
    energy = np.sqrt(px**2 + py**2 + pz**2 + MUON_MASS**2)
    squared = (
        energy.sum(axis=1) ** 2
        - px.sum(axis=1) ** 2
        - py.sum(axis=1) ** 2
        - pz.sum(axis=1) ** 2
    )
    # Rounding could give a tiny negative value.
    return np.sqrt(np.maximum(squared, 0))


def region_index(eta):
    """0 = barrel (< 0.9), 1 = overlap (0.9 to 1.4), 2 = endcap (> 1.4)."""
    largest = np.abs(eta).max(axis=1)
    return (largest >= 0.9).astype(np.int64) + (largest > 1.4)


class Histogram:
    """Counts in equal bins, one row per region.

    With log=True the bins are equal in log(mass).
    """

    def __init__(self, low, high, bins, log=False):
        self.low = low
        self.high = high
        self.bins = bins
        self.log = log
        self.counts = np.zeros((len(REGIONS), bins), dtype=np.int64)

    @property
    def edges(self):
        if self.log:
            return np.geomspace(self.low, self.high, self.bins + 1)
        return np.linspace(self.low, self.high, self.bins + 1)

    def fill(self, mass, region):
        inside = (mass >= self.low) & (mass < self.high)
        mass, region = mass[inside], region[inside]
        if self.log:
            position = np.log(mass / self.low) / np.log(self.high / self.low)
            index = (position * self.bins).astype(np.int64)
        else:
            width = round((self.high - self.low) / self.bins, 9)
            index = ((mass - self.low) / width).astype(np.int64)
        index = np.minimum(index, self.bins - 1)
        # One single number for region and bin, so it counts in one step.
        cells = region * self.bins + index
        self.counts += np.bincount(cells, minlength=self.counts.size).reshape(
            self.counts.shape
        )

    def to_dict(self):
        # Low, high and the number of bins give every edge.
        counts = {"all": self.counts.sum(axis=0).tolist()}
        for name, row in zip(REGIONS, self.counts):
            counts[name] = row.tolist()
        return {
            "low": self.low,
            "high": self.high,
            "bins": self.bins,
            "scale": "log" if self.log else "linear",
            "counts": counts,
        }


class DimuonHistograms:
    """Everything the app needs, filled chunk by chunk."""

    def __init__(self):
        self.events_read = 0
        self.selected = np.zeros(len(REGIONS), dtype=np.int64)
        self.spectrum = Histogram(0.25, 150, 1000, log=True)
        # Each window covers the widest one of the app. The bins of the app,
        # also the halved ones, are made of a whole number of these.
        self.peaks = {
            "jpsi": Histogram(2.4, 3.6, 240),  # 5 MeV
            "upsilon": Histogram(8.0, 12.0, 320),  # 12.5 MeV
            "z": Histogram(60.0, 110.0, 200),  # 0.25 GeV
        }

    def add(self, events):
        pt, eta, phi = select_pairs(events)
        mass = invariant_mass(pt, eta, phi)
        region = region_index(eta)
        self.events_read += len(events)
        self.selected += np.bincount(region, minlength=len(REGIONS))
        for histogram in [self.spectrum, *self.peaks.values()]:
            histogram.fill(mass, region)

    def to_dict(self):
        selected = {"all": int(self.selected.sum())}
        for name, count in zip(REGIONS, self.selected):
            selected[name] = int(count)
        return {
            "events_read": self.events_read,
            "events_selected": selected,
            "spectrum": self.spectrum.to_dict(),
            "peaks": {k: h.to_dict() for k, h in self.peaks.items()},
        }
