import awkward as ak
import numpy as np
import pytest

from dimuon import (
    MUON_MASS,
    DimuonHistograms,
    Histogram,
    invariant_mass,
    region_index,
    select_pairs,
)


def mass(pt, eta, phi):
    return invariant_mass(np.array([pt]), np.array([eta]), np.array([phi]))[0]


def test_mass_of_opposite_muons():
    # Same pt in opposite directions: the momentum adds up to 0, so the mass is
    # twice the energy of one muon.
    expected = 2 * np.sqrt(45**2 + MUON_MASS**2)
    assert mass([45.0, 45.0], [0.0, 0.0], [0.0, np.pi]) == pytest.approx(expected)


def test_mass_of_perpendicular_muons():
    # Momenta (3, 0, 0) and (0, 4, 0): M^2 = (E1 + E2)^2 - 25.
    e1 = np.sqrt(9 + MUON_MASS**2)
    e2 = np.sqrt(16 + MUON_MASS**2)
    expected = np.sqrt((e1 + e2) ** 2 - 25)
    assert mass([3.0, 4.0], [0.0, 0.0], [0.0, np.pi / 2]) == pytest.approx(expected)


def test_mass_with_eta():
    # Without the muon mass, M^2 = 2 pt1 pt2 (cosh(d_eta) - cos(d_phi)). For
    # fast muons the difference is tiny.
    expected = np.sqrt(2 * 30 * 40 * (np.cosh(2.0) - np.cos(1.0)))
    assert mass([30.0, 40.0], [1.5, -0.5], [0.2, 1.2]) == pytest.approx(
        expected, rel=1e-5
    )


def test_mass_of_parallel_muons():
    # Two equal muons: the smallest mass possible, and never NaN.
    assert mass([20.0, 20.0], [2.0, 2.0], [1.0, 1.0]) == pytest.approx(
        2 * MUON_MASS, rel=1e-3
    )


def test_selection():
    events = ak.Array(
        {
            "nMuon": [2, 2, 1, 3, 0, 2],
            "Muon_pt": [[1, 2], [3, 4], [5], [6, 7, 8], [], [9, 10]],
            "Muon_eta": [[0, 0], [0, 0], [0], [0, 0, 0], [], [1, 1]],
            "Muon_phi": [[0, 0], [0, 0], [0], [0, 0, 0], [], [0, 0]],
            "Muon_charge": [[1, -1], [1, 1], [1], [1, -1, 1], [], [-1, 1]],
        }
    )
    pt, eta, phi = select_pairs(events)
    # Only the first and the last one have two muons of opposite charge.
    assert pt.tolist() == [[1, 2], [9, 10]]
    assert eta.tolist() == [[0, 0], [1, 1]]
    assert pt.dtype == np.float64


@pytest.mark.parametrize(
    "eta, region",
    [
        ([0.1, -0.89], 0),
        ([0.1, -0.9], 1),
        ([1.4, 0.0], 1),
        ([-1.41, 0.2], 2),
    ],
)
def test_region(eta, region):
    assert region_index(np.array([eta]))[0] == region


def test_histogram_bins():
    histogram = Histogram(0, 10, 5)
    masses = np.array([0.0, 1.9, 2.0, 9.99, 10.0, -1.0])  # the last two are out
    histogram.fill(masses, np.array([0, 0, 1, 2, 0, 0]))
    assert histogram.counts.tolist() == [
        [2, 0, 0, 0, 0],
        [0, 1, 0, 0, 0],
        [0, 0, 0, 0, 1],
    ]


def test_log_histogram_agrees_with_its_edges():
    histogram = Histogram(0.25, 150, 1000, log=True)
    edges = histogram.edges
    centers = np.sqrt(edges[:-1] * edges[1:])
    histogram.fill(centers, np.zeros(1000, dtype=np.int64))
    assert histogram.counts[0].tolist() == [1] * 1000


def test_app_bins_are_made_of_whole_fine_bins():
    # Windows and bins of the app, with the halved and doubled ones.
    app = {
        "jpsi": ([(2.6, 3.6), (2.8, 3.4), (2.4, 3.6)], 0.02),
        "upsilon": ([(8.5, 11.5), (8.75, 11.25), (8, 12)], 0.05),
        "z": ([(70, 110), (75, 105), (60, 110)], 0.5),
    }
    peaks = DimuonHistograms().peaks
    for name, (windows, width) in app.items():
        fine = peaks[name]
        fine_width = (fine.high - fine.low) / fine.bins
        for low, high in windows:
            assert fine.low <= low and high <= fine.high
            offset = (low - fine.low) / fine_width
            assert offset == pytest.approx(round(offset))
        for factor in (0.5, 1, 2):
            ratio = width * factor / fine_width
            assert ratio == pytest.approx(round(ratio))
