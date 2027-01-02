# Resonance

**Rediscover the J/ψ, the Υ and the Z boson on your phone, using real collision data from the CMS experiment at CERN.**

Resonance is an Android app built with Flutter. It loads 50,000 proton–proton collisions recorded by CMS in 2010, each one with exactly two muons, and lets you explore them one by one or all together in a mass histogram. Tap "Add collisions" a few times and you watch particles appear out of noise: the same method physicists use to find new particles.

Then it measures them. The app fits each peak, gives the mass of the particle with its statistical and systematic uncertainties, and compares it with the accepted value. A second dataset, 61.5 million collisions from 2012 reduced by a Python pipeline, shows what changes with a thousand times more data.

<p>
  <img src="docs/screenshots/04_home.png" width="230">
  <img src="docs/screenshots/07_detail.png" width="230">
  <img src="docs/screenshots/09_histogram_50000.png" width="230">
  <img src="docs/screenshots/22_measurement_2010_jpsi.png" width="230">
</p>

---

## The physics

### What the detector sees

When two protons collide at the Large Hadron Collider, most of the energy turns into new particles. Many of them live far too short a time to reach any detector. A Z boson, for example, decays after about 3 × 10⁻²⁵ s. What CMS records are the stable or long-lived products of those decays.

Muons are especially clean to measure. A muon is like an electron but about 207 times heavier (105.7 MeV). It passes through the calorimeters and the iron of the magnet, so it is often the only particle that reaches the outer muon chambers. That makes a pair of muons one of the clearest signals in particle physics.

For every muon the dataset gives:

| Quantity | Meaning |
|---|---|
| E | Energy (GeV) |
| pₓ, p_y, p_z | Momentum components (GeV) |
| p_T | Transverse momentum, the part of the momentum perpendicular to the beam |
| η | Pseudorapidity, η = −ln tan(θ/2), where θ is the angle to the beam. η = 0 is perpendicular to the beam; large \|η\| is close to it |
| φ | Azimuthal angle around the beam (rad) |
| Q | Electric charge, +1 or −1 |

### Invariant mass

If a particle X decays into two muons, energy and momentum are conserved, so the two muons together carry the energy and momentum X had. From them we can recover the mass of X, whatever speed or direction X had in the lab:

$$
M^2 = (E_1 + E_2)^2 - \lVert \vec p_1 + \vec p_2 \rVert^2
$$

(in natural units, c = 1). This is the **invariant mass**: every observer measures the same value, which is why it identifies the parent particle. Neglecting the muon mass, the same quantity can be written with the variables a detector measures directly:

$$
M^2 \approx 2\,p_{T1}\,p_{T2}\left[\cosh(\eta_1 - \eta_2) - \cos(\phi_1 - \phi_2)\right]
$$

The app calculates M itself, from p_T, η, φ and the muon mass. It does not start from the energies in the file, because they only keep six significant figures: for very fast muons, M² is the subtraction of two huge, nearly equal numbers, and the rounding would be amplified. The dataset also includes its own value of M, and a test checks that both agree for all 50,000 collisions.

### Why opposite charge

J/ψ, Υ and Z are all electrically neutral. Charge is conserved, so when one of them decays into two muons, one muon is positive and the other negative. Pairs with the same charge cannot come from these particles and are pure background. The histogram uses only opposite-charge pairs, and the charge filter in the collision list can show all pairs, only opposite or only same charge.

### One collision proves nothing

A single pair with a mass of 91 GeV could be a Z boson, or it could be two unrelated muons that happen to add up to that value. Most pairs come from continuum processes such as Drell–Yan production (a quark and an antiquark annihilating into a virtual photon) or from muons in hadron decays. These produce a smooth spectrum that falls steeply with mass.

A real particle always has the same mass. So when thousands of collisions are counted in a histogram, the background stays smooth while the decays of a real particle pile up in the same few bins and form a **peak**, or *resonance*. That is where the app's name comes from.

The histogram uses a logarithmic y axis because the counts cover almost four orders of magnitude, from thousands of events per bin at low mass to a handful near the Z.

### The three peaks

| Particle | Mass | Made of | Discovered |
|---|---|---|---|
| **J/ψ** | 3.097 GeV | charm quark + anti-charm | 1974, at SLAC and Brookhaven at the same time (the "November Revolution"). Nobel Prize 1976 |
| **Υ (Upsilon)** | 9.460 GeV | bottom quark + anti-bottom | 1977, at Fermilab |
| **Z boson** | 91.19 GeV | carrier of the weak force | 1983, by UA1 and UA2 at CERN. Nobel Prize 1984 |

The width of each peak tells you something too. The J/ψ and Υ are extremely narrow particles (natural widths of 93 keV and 54 keV), so the width you see in the app comes from the detector resolution and the 0.5 GeV bins. The Z decays much faster and has a natural width of about 2.5 GeV, so its peak is visibly broader.

Look closely near 10 GeV and you may see the Υ peak is not a single spike. There are three states, Υ(1S), Υ(2S) and Υ(3S), at 9.46, 10.02 and 10.36 GeV, close enough to blur together in 0.5 GeV bins. The measurement below uses finer bins and fits the three at once.

### Watching the peaks appear

The histogram starts with 500 collisions and each tap doubles the number, up to 50,000:

<p>
  <img src="docs/screenshots/08_histogram_500.png" width="230">
  <img src="docs/screenshots/09_histogram_50000.png" width="230">
</p>

With 500 collisions only the J/ψ region clearly stands out and the Z region (89–93 GeV) is empty. By 50,000, 86 opposite-charge collisions sit in the Z region and the peak near 91 GeV is clear. Statistics, not a single event, is what turns noise into a discovery.

---

## Measuring the peaks

Seeing a peak is not the same as measuring it. "Measure the peaks" fits a curve to each one and reads the mass of the particle from it.

<p>
  <img src="docs/screenshots/22_measurement_2010_jpsi.png" width="230">
  <img src="docs/screenshots/23_measurement_2010_upsilon.png" width="230">
  <img src="docs/screenshots/24_measurement_2010_z.png" width="230">
</p>

### The fit

Each bin of a histogram is a count, and counts fluctuate following a Poisson distribution. With few events per bin, as in the Z, the usual least-squares fit is biased, because it assumes Gaussian errors. So the app uses a **binned Poisson maximum likelihood** fit: it looks for the curve that makes the observed counts most probable. The minimum is found with the Nelder–Mead algorithm, and the uncertainties come from how sharply the likelihood curves around it. All of it is written in Dart and runs on the phone.

| Peak | Window | Signal | Why |
|---|---|---|---|
| J/ψ | 2.6–3.6 GeV | Crystal Ball | The natural width is negligible, so the peak has the Gaussian shape of the detector resolution. Muons that emit a photon lose energy and add a tail on the low-mass side |
| Υ | 8.5–11.5 GeV | Three Crystal Balls | Υ(1S), Υ(2S) and Υ(3S) share the resolution and the tail. Only the first mass is free; the distances between them are fixed to the accepted ones |
| Z | 70–110 GeV | Voigtian | A Breit–Wigner with the natural width of the Z (2.4955 GeV) smeared by the resolution |

The background is a falling exponential in the three cases.

In the Crystal Ball, α says how many σ below the peak the tail starts, and n how fast it falls. The data cannot tell them apart, so n is fixed to 4. α is free when the data can determine it: the fit starts from two different values and must reach the same answer with a small enough error. If not, α is fixed to the value that describes the data best, and the app says so. In 2010 that happens with the Υ.

### Systematic uncertainty

The statistical error says how much the result would change with another set of collisions. But it also depends on choices made by hand, so the app repeats the fit with other reasonable ones and takes the largest change of each kind:

- **Window:** one narrower and one wider.
- **Binning:** bins of half and double width.
- **Background:** a straight line instead of the exponential.
- **Shape of the signal:** a Gaussian, and for the J/ψ and the Υ also tails with n = 2 and n = 10.

The four are added in quadrature. In MeV, for 2010:

| | Window | Binning | Background | Shape | Total |
|---|---|---|---|---|---|
| J/ψ | 0.11 | 0.28 | 0.07 | 1.33 | **1.37** |
| Υ(1S) | 0.47 | 1.79 | 0.02 | 3.43 | **3.90** |
| Z | 41.3 | 16.7 | 16.6 | 0.6 | **47.5** |

For the J/ψ and the Υ, what matters most is not knowing the exact shape of the peak.

### Checking the method with toy data

How do we know the fit and its errors are right? By using it where the answer is known. The tests generate 200 fake experiments per peak, with masses different from the real ones, and fit them all. The distance between the fitted and the true value, divided by the uncertainty, must average 0 with a spread of 1. For the mass of the J/ψ it gives −0.02 and 0.99; for the Υ(1S), with α fixed as in the app, −0.06 and 1.04.

### Results for 2010

All 50,000 collisions, without cuts. Uncertainties are ± statistical ± systematic.

| Particle | Measured mass (GeV) | Accepted (GeV) | Difference | Events |
|---|---|---|---|---|
| **J/ψ** | 3.0940 ± 0.0007 ± 0.0014 | 3.0969 | −0.09% (−1.9 σ) | 3,843 ± 74 |
| **Υ(1S)** | 9.450 ± 0.006 ± 0.004 | 9.4604 | −0.11% (−1.5 σ) | 733 ± 46 |
| **Z** | 90.97 ± 0.30 ± 0.05 | 91.188 | −0.24% (−0.7 σ) | 134 ± 15 |

| Particle | Resolution σ | Tail α | Fit quality (deviance / d.o.f.) |
|---|---|---|---|
| J/ψ | 31.6 ± 0.7 MeV | 1.413 ± 0.087 | 61 / 44, p = 0.046 |
| Υ | 92 ± 7 MeV | 1.25 (fixed) | 36 / 53, p = 0.963 |
| Z | 1.64 ± 0.34 GeV | – | 100 / 75, p = 0.030 |

The three masses agree with the accepted ones within two uncertainties. Still, the J/ψ and the Υ come out low by about the same proportion, 0.1%, and the same happens in 2012. That points to the momentum scale of the muons, which is not calibrated here. It is a hint, not a proof.

---

## Event selection and detector resolution

Not every muon is measured equally well. The Selection dialog applies cuts to both the histogram and the measurement:

- **Minimum p_T** of each muon.
- **Detector region**, from the largest |η| of the two muons, because the worse measured one decides the quality of the mass: barrel (below 0.9), overlap (0.9 to 1.4) or endcap (above 1.4).
- **Muon type:** any, or both *global* (reconstructed with the inner tracker and the muon chambers together).

With the barrel and p_T ≥ 5 GeV, for example, 2,859 of the 50,000 collisions pass.

<p>
  <img src="docs/screenshots/21_selection.png" width="230">
  <img src="docs/screenshots/25_measurement_2010_resolution.png" width="230">
</p>

The Measurement screen also fits the J/ψ and the Υ separately in each region. Their natural widths are tiny, so the σ of the peak is the resolution of the detector. The percentage is σ divided by the mass.

| Region | J/ψ 2010 | Υ(1S) 2010 | J/ψ 2012 | Υ(1S) 2012 |
|---|---|---|---|---|
| Barrel | 20.65 ± 0.83 MeV (0.67%) | 56.4 ± 9.2 MeV (0.60%) | 25.970 ± 0.032 MeV (0.84%) | 73.09 ± 0.32 MeV (0.77%) |
| Overlap | 32.7 ± 1.1 MeV (1.06%) | 97 ± 11 MeV (1.02%) | 38.330 ± 0.063 MeV (1.24%) | 106.29 ± 0.57 MeV (1.12%) |
| Endcap | 40.0 ± 1.5 MeV (1.29%) | 134 ± 13 MeV (1.42%) | 48.699 ± 0.087 MeV (1.58%) | 141.35 ± 0.69 MeV (1.50%) |

The barrel measures about twice as well as the endcap. There, muons cross the magnetic field more squarely and go through less material. The errors of 2012 are statistical only and too small, for the reason explained below.

---

## 61 million collisions: the 2012 pipeline

The 2010 file is a small educational sample. The second dataset is a 2.1 GB ROOT file with 61,540,413 collisions recorded by CMS in 2012 at 8 TeV ([record 12341](https://opendata.cern.ch/record/12341), DOI [10.7483/OPENDATA.CMS.LVG5.QT81](https://doi.org/10.7483/OPENDATA.CMS.LVG5.QT81)). It is too big for a phone app, so a Python pipeline (uproot, awkward and NumPy) turns it into a 37 kB file of histograms, which is what the app reads.

![Dimuon spectrum of 2012](docs/dimuon_spectrum_2012.png)

From the η at 0.55 GeV to the Z at 91 GeV, every sharp peak is a particle. The bump near 30 GeV is not a particle: it comes from the trigger, the system that decides which collisions are saved.

The pipeline keeps the events with exactly two muons of opposite charge, calculates the mass with the same formula as the app, and fills the histograms by detector region.

| | |
|---|---|
| Collisions read | 61,540,413 |
| Collisions selected | 24,067,843 (39%) |
| Time | 30.1 s on a PC with 8 GB of RAM |
| Speed | about 2 million collisions per second |
| Peak memory | 587 MB, because the file is read in chunks |

### Same answer in Python and Dart

The analysis exists twice, in two languages, so each one can check the other. The pipeline also runs on the 50,000 collisions of 2010, and a test of the app compares the result with the histograms made in Dart. They match **bin by bin**, in total and in each region.

### Results for 2012, and why they carry a warning

<p>
  <img src="docs/screenshots/26_spectrum_2012.png" width="230">
  <img src="docs/screenshots/27_measurement_2012_jpsi.png" width="230">
  <img src="docs/screenshots/28_measurement_2012_upsilon.png" width="230">
</p>

| Particle | Measured mass (GeV) | Difference | Events | Deviance / d.o.f. |
|---|---|---|---|---|
| **J/ψ** | 3.09396 ± 0.00003 ± 0.00161 | −0.09% | 2,004,986 | 19,567 / 44 |
| **Υ(1S)** | 9.4480 ± 0.0003 ± 0.0016 | −0.13% | 234,592 | 1,346 / 52 |
| **Z** | 90.705 ± 0.001 ± 0.035 | −0.53% | 4,702,288 | 53,897 / 75 |

The three Υ states are now clearly separated, and the data is enough to find the tail of the Υ (α = 1.253 ± 0.012) instead of fixing it.

But the deviance should be close to the number of degrees of freedom, and it is far above. When the p-value of a fit is below 0.001, the app shows a warning: *"This model is too simple for this much data, so the uncertainties are underestimated."* It appears in the three peaks of 2012 and in none of 2010.

It does not mean the data is worse. With 50,000 collisions, the randomness of counting hides the small defects of the model. With millions it no longer does, and the details left out become visible: muons that emit photons, a mix of different resolutions, the simulation of the detector. That is why the app compares these masses with the accepted ones only in %, and not in σ. More data does not only give smaller errors; it also asks for better models.

---

## The app

| Screen | What it does |
|---|---|
| Register / Login | Accounts stored in SQLite, passwords as salted SHA-256 hashes |
| Home | Greeting, a guide to the three particles, shortcuts |
| Collisions | The 50,000 events of 2010 with a mass range slider and a charge filter |
| Collision detail | Transverse view of the detector with both muon tracks (direction = φ, colour = charge) and the energy, p_T, η, φ and charge of each muon |
| Mass histogram | Spectrum of 2010 that grows as you add collisions, or the full spectrum of 2012, with the peaks labelled |
| Selection | Dialog with the cuts on p_T, detector region and muon type. In 2012 only the region can change, because the app has histograms and not single collisions |
| Measurement | Fit of each peak with its mass, uncertainties, resolution, tail and quality, and the resolution by detector region |
| Notebook | Save collisions with a note and a tag; edit and delete them |
| Profile | Edit profile, light / dark / system theme, logout |

<p>
  <img src="docs/screenshots/06_collisions_filtered.png" width="230">
  <img src="docs/screenshots/11_notebook.png" width="230">
  <img src="docs/screenshots/17_detail_dark.png" width="230">
</p>

<p>
  <img src="docs/screenshots/14_profile.png" width="230">
  <img src="docs/screenshots/18_histogram_dark.png" width="230">
  <img src="docs/screenshots/30_spectrum_2012_dark.png" width="230">
</p>

The collision detail, the histogram and the measurement also have a landscape layout:

<img src="docs/screenshots/20_histogram_landscape.png" width="700">

<img src="docs/screenshots/29_measurement_2012_landscape.png" width="700">

The detector view is a schematic. Real muon tracks curve in the 3.8 T magnetic field of CMS, in opposite directions for opposite charges; the app draws them as straight lines.

### Technical notes

- **Flutter + Dart**, one screen per file, `part` / `part of` for stateful screens.
- **Data loading:** the five CSV files are parsed in a background isolate with `compute()`, so 50,000 rows load without freezing the interface. The fits run in another one.
- **Fits:** the likelihood, the minimiser, the error matrix and the p-value are written in Dart in `lib/analysis/`, without a statistics library.
- **SQLite** (`sqflite`) for users, the notebook and settings. Queries use `?` placeholders.
- **Custom drawing:** the detector, the histograms and the fits are `CustomPainter`s, no chart library.
- **Theme:** one palette for light mode and one for dark mode, defined in `lib/theme/app_theme.dart`.
- The CSV header contains a typo (`"px1 "` with a trailing space), so columns are read by position.
- **Tests:** 41 in Flutter (data, fits with toy data, comparison with Python, accounts, notebook and screens) and 12 in Python.

---

## Run it

```bash
flutter pub get
flutter run
```

Use an Android emulator or device. SQLite (`sqflite`) does not run in the browser.

The tests run with `flutter test`.

### Run the pipeline

This is optional: its result, `assets/data/dimuon_2012.json`, is already in the repository. It needs Python and about 2.1 GB of free disk for the dataset, or twice that while the downloaded pieces are joined.

```bash
cd pipeline
python -m venv .venv
.venv\Scripts\activate          # Linux and macOS: source .venv/bin/activate
pip install -r requirements.txt

python download.py              # 2.1 GB from CERN Open Data, can be resumed
python build_histograms.py      # writes assets/data/dimuon_2012.json
python validate_2010.py         # writes test/data/python_2010.json
python plot_spectrum.py         # writes docs/dimuon_spectrum_2012.png
pytest                          # tests of the pipeline
```

---

## Data

**2010.** McCauley, T. (2014). *Dimuon event information derived from the Run2010B public Mu dataset.* CERN Open Data Portal. DOI: [10.7483/OPENDATA.CMS.CB8H.MFFA](https://doi.org/10.7483/OPENDATA.CMS.CB8H.MFFA). Licence: CC0.

The events were selected for exactly two muons with an invariant mass between 2 and 110 GeV. They are released for education and are not suitable for a full physics analysis.

**2012.** Wunsch, S. *DoubleMuParked dataset from 2012 in NanoAOD format reduced on muons.* CERN Open Data Portal. DOI: [10.7483/OPENDATA.CMS.LVG5.QT81](https://doi.org/10.7483/OPENDATA.CMS.LVG5.QT81). Licence: CC0.

Neither CMS nor CERN endorses this app.

Particle masses and widths: Particle Data Group, *Review of Particle Physics* (2024).

---

Built by David Mateos-Cañero Serret as the final project for Mobile and Ubiquitous Computing at UniKL MIIT, Kuala Lumpur (2026).
