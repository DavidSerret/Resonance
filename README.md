# Resonance

**Rediscover the J/ψ, the Υ and the Z boson on your phone, using real collision data from the CMS experiment at CERN.**

Resonance is an Android app built with Flutter. It loads 50,000 proton–proton collisions recorded by CMS in 2010, each one with exactly two muons, and lets you explore them one by one or all together in a mass histogram. Tap "Add collisions" a few times and you watch particles appear out of noise: the same method physicists use to find new particles.

<p>
  <img src="docs/screenshots/04_home.png" width="230">
  <img src="docs/screenshots/07_detail.png" width="230">
  <img src="docs/screenshots/09_histogram_50000.png" width="230">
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

The app shows the value of M stored in the dataset. The code can also compute M from energy and momentum (`calculatedMass`), and a test compares both values. They agree for almost every collision. The few exceptions are muons with very high energy, where the file keeps only six significant figures and the subtraction of two huge, nearly equal numbers amplifies the rounding.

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

Look closely near 10 GeV and you may see the Υ peak is not a single spike. There are three states, Υ(1S), Υ(2S) and Υ(3S), at 9.46, 10.02 and 10.36 GeV, close enough to blur together in 0.5 GeV bins.

### Watching the peaks appear

The histogram starts with 500 collisions and each tap doubles the number, up to 50,000:

<p>
  <img src="docs/screenshots/08_histogram_500.png" width="230">
  <img src="docs/screenshots/09_histogram_50000.png" width="230">
</p>

With 500 collisions only the J/ψ region clearly stands out and the Z region (89–93 GeV) is empty. By 50,000, 86 opposite-charge collisions sit in the Z region and the peak near 91 GeV is clear. Statistics, not a single event, is what turns noise into a discovery.

---

## The app

| Screen | What it does |
|---|---|
| Register / Login | Accounts stored in SQLite, passwords as salted SHA-256 hashes |
| Home | Greeting, a guide to the three particles, shortcuts |
| Collisions | 50,000 events with a mass range slider and a charge filter |
| Collision detail | Transverse view of the detector with both muon tracks (direction = φ, colour = charge) and the energy, p_T, η, φ and charge of each muon |
| Mass histogram | Log-scale spectrum that grows as you add collisions, with the peaks labelled |
| Notebook | Save collisions with a note and a tag; edit and delete them |
| Profile | Edit profile, light / dark / system theme, logout |

<p>
  <img src="docs/screenshots/06_collisions_filtered.png" width="230">
  <img src="docs/screenshots/11_notebook.png" width="230">
  <img src="docs/screenshots/17_detail_dark.png" width="230">
</p>

<img src="docs/screenshots/20_histogram_landscape.png" width="700">

The detector view is a schematic. Real muon tracks curve in the 3.8 T magnetic field of CMS, in opposite directions for opposite charges; the app draws them as straight lines.

### Technical notes

- **Flutter + Dart**, one screen per file, `part` / `part of` for stateful screens.
- **Data loading:** the five CSV files are parsed in a background isolate with `compute()`, so 50,000 rows load without freezing the interface.
- **SQLite** (`sqflite`) for users, the notebook and settings. Queries use `?` placeholders.
- **Custom drawing:** the detector and the histogram are `CustomPainter`s, no chart library.
- **Theme:** one palette for light mode and one for dark mode, defined in `lib/theme/app_theme.dart`.
- The CSV header contains a typo (`"px1 "` with a trailing space), so columns are read by position.

---

## Run it

```bash
flutter pub get
flutter run
```

Use an Android emulator or device. SQLite (`sqflite`) does not run in the browser.

---

## Data

McCauley, T. (2014). *Dimuon event information derived from the Run2010B public Mu dataset.* CERN Open Data Portal. DOI: [10.7483/OPENDATA.CMS.CB8H.MFFA](https://doi.org/10.7483/OPENDATA.CMS.CB8H.MFFA). Licence: CC0.

The events were selected for exactly two muons with an invariant mass between 2 and 110 GeV. They are released for education and are not suitable for a full physics analysis. Neither CMS nor CERN endorses this app.

Particle masses and widths: Particle Data Group, *Review of Particle Physics* (2024).

---

Built by David Mateos-Cañero Serret as the final project for Mobile and Ubiquitous Computing at UniKL MIIT, Kuala Lumpur (2026).
