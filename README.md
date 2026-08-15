# GREAT Research Hub

<p align="center">
  <img src="docs/images/logo.png" alt="GREAT Research Hub logo" width="360">
</p>

<p align="center">
  A modern, responsive Flutter web platform for the GREAT Research Hub — advancing knowledge through collaborative research on climate, energy, waste, and sustainable development.
</p>

<p align="center">
  <strong>Live site:</strong> <a href="https://greatresearchhub.org">greatresearchhub.org</a>
</p>

---

## Overview

GREAT Research Hub is a public-facing research institute website built with **Flutter for Web**. It presents the organisation’s mission, research outputs, events, announcements, leadership team, and engagement tools in a clean, professional interface with light/dark theme support.

Content is backed by **Firebase** (Firestore + Auth). Administrators manage research, events, and announcements from a protected dashboard, while visitors can browse content, search, subscribe to the newsletter, and submit collaboration requests.

---

## Brand & Visual Design

The platform uses a slate-blue palette derived from the GREAT Research Hub brand, with gradient hero sections, Material 3 components, and Inter typography via Google Fonts.

<p align="center">
  <img src="docs/images/brand-mark.png" alt="GREAT Research Hub brand mark" width="280">
</p>

| Role | Color | Hex |
|------|-------|-----|
| Brand | Slate blue | `#88A3BA` |
| Primary | Deep slate | `#547591` |
| Primary dark | Hero gradient | `#435E74` → `#253441` |
| Accent | Red (CTAs) | `#DC2626` |
| Background (light) | Off-white | `#FAFAFA` |
| Background (dark) | Navy | `#0A0E1A` |

The navbar displays the transparent logo asset; favicons and PWA icons are generated from `web/logo.png` via `scripts/sync_web_icons.sh`.

<p align="center">
  <img src="docs/images/favicon.png" alt="Site favicon" width="48">
  &nbsp;&nbsp;
  <img src="docs/images/og-image.png" alt="Open Graph preview image" width="120">
</p>

---

## Site Map & Navigation

**Primary navbar (desktop):** Search · Logo (home) · Research · About · Our People · More (Partners, Events, Announcements) · Theme toggle

**Footer quick links:** Home · About · Research · Our People · Partners · Events · Announcements

**Contact** is available via the footer and `/contact` (not in the main navbar).

```mermaid
flowchart LR
  Home --> Research
  Home --> About
  Home --> OurPeople[Our People]
  Home --> Partners
  Home --> Events
  Home --> Announcements
  Home --> Contact
  Footer --> Newsletter
  Footer --> WorkWithUs[Work With Us]
```

| Route | Screen | Description |
|-------|--------|-------------|
| `/home` | Home | Hero, statistics, featured research, upcoming events |
| `/research` | Research & Knowledge | Unified research library with filters |
| `/about` | About | Mission, vision, values, and organisation story |
| `/our-people` | Our People | Leadership profiles with glass-overlay cards |
| `/partners` | Partners | Partner organisations (placeholder) |
| `/events` | Events | Conferences, workshops, and seminars |
| `/announcements` | Announcements | News and institute updates |
| `/contact` | Contact | Contact details and collaboration form |
| `/login` | Admin login | Firebase authentication |
| `/dashboard` | Admin dashboard | Content and engagement management |

Legacy routes (`/research-knowledge/*`, `/research-areas`) redirect to `/research`.

---

## Pages at a Glance

### Home

Full-width hero with slate gradient, institute tagline, statistics strip, featured research carousel, upcoming events, and site footer with newsletter signup and **Send Request** (Work With Us) modal.

### Research & Knowledge

Single research hub with dual filter chips:

- **Knowledge types:** Publications · Policy Briefs · Research Projects · Reports
- **Research areas:** Climate Smart Technology · Waste and Circular Economy · Energy Transition · Sustainable Development

Each output shows title, authors, year, journal/publisher, abstract, DOI metrics, and download/view links.

<p align="center">
  <img src="docs/images/research-card.jpg" alt="Research content imagery example" width="420">
</p>

### Our People

Two-tone layout with leadership headline and profile cards featuring photo, name, title, summary, social links (ORCID, Google Scholar), and expandable bio dialog — profiles moved out of About into a dedicated page.

<p align="center">
  <img src="docs/images/leadership-profile.jpg" alt="Leadership profile example" width="200">
  &nbsp;&nbsp;
  <img src="docs/images/leadership-profile-2.jpg" alt="Leadership profile example" width="200">
</p>

### Events & Announcements

Browse and filter institute events with registration support. Announcements surface featured and recent updates with publish dates and categories.

<p align="center">
  <img src="docs/images/events-card.jpg" alt="Events content imagery example" width="420">
</p>

### Contact & Footer Engagement

- **Address:** CX-077-2667, Kasoa, Central Region, Ghana
- **Email:** research@greatresearchhub.org
- **Newsletter:** Footer signup stored in Firestore (`newsletterSubscribers`)
- **Work With Us:** Modal form for collaboration inquiries (`collaborationInquiries`)

---

## Admin Dashboard

Authenticated admins access `/dashboard` with six tabs:

| Tab | Purpose |
|-----|---------|
| Overview | Stats, activity feed, content breakdown by knowledge type |
| Research & Knowledge | CRUD for research outputs with content-type and area filters |
| Events | Create and manage events |
| Announcements | Publish and edit announcements |
| Registrations | View event registration submissions |
| Engagement | Newsletter subscribers and Work With Us requests |

Research forms include **Knowledge Type**, **Research Area**, journal/publisher, year, DOI, and PDF/view URL fields aligned with the public research page.

---

## Technical Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.x (Web) |
| State | Provider |
| Backend | Firebase Auth, Cloud Firestore |
| UI | Material 3, Google Fonts (Inter), flutter_animate |
| Search | Client-side search service across content types |
| Deployment | `flutter build web --release` → static hosting (e.g. Bluehost) |

### Firestore collections

- `research` — research outputs with `contentType` and `category` (research area)
- `events` / event registrations
- `announcements`
- `newsletterSubscribers` — public create, admin list
- `collaborationInquiries` — public create, admin read

Security rules live in `firestore.rules` (project: **tefontai**).

---

## Project Structure

```
lib/
├── main.dart                      # Entry point, routing, Firebase init
├── firebase_options.dart
├── models/
│   ├── research.dart              # Research output model
│   ├── research_content_type.dart # Publication, policy brief, etc.
│   ├── research_area.dart         # Thematic focus areas
│   ├── person_profile.dart        # Leadership profiles
│   ├── event.dart
│   ├── announcement.dart
│   └── ...
├── providers/
│   ├── app_state.dart             # Content state + Firebase loading
│   ├── auth_provider.dart         # Admin authentication
│   └── theme_provider.dart        # Light / dark / system theme
├── screens/
│   ├── home_screen.dart
│   ├── research_screen.dart       # Unified Research & Knowledge
│   ├── our_people_screen.dart
│   ├── about_screen.dart
│   ├── contact_screen.dart
│   ├── events_screen.dart
│   ├── announcements_screen.dart
│   ├── partners_screen.dart
│   ├── admin_dashboard_screen.dart
│   └── login_screen.dart
├── services/                      # Firestore + API services
├── widgets/
│   ├── app_bar.dart               # Responsive navbar + logo
│   ├── footer.dart                # Quick links, newsletter, Work With Us
│   ├── people_profiles_section.dart
│   └── forms/                     # Admin CRUD forms
└── utils/
    ├── app_colors.dart
    ├── app_theme.dart
    ├── app_routes.dart
    └── app_constants.dart

web/
├── logo.png                       # Master logo for favicons
├── favicon*.png                   # Generated favicons
├── icons/                         # PWA icons
├── og-image.png                   # Social preview
└── index.html

docs/images/                       # README screenshots and brand assets
scripts/
├── sync_web_icons.sh              # Regenerate favicons from web/logo.png
└── make_logo_asset.py             # Transparent navbar logo for app bar
```

---

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Chrome (or another supported browser)
- Firebase project configured (`firebase_options.dart`)

### Install & run

```bash
git clone <repository-url>
cd Great
flutter pub get
flutter run -d chrome
```

### Build for production

```bash
flutter build web --release
```

Upload the contents of `build/web/` to your web host.

### Update logo & favicon

1. Replace `web/logo.png` with the new master image (512×512 or larger recommended).
2. Regenerate web icons:

```bash
./scripts/sync_web_icons.sh
python3 scripts/make_logo_asset.py
```

3. Rebuild and redeploy.

### Deploy Firestore rules

```bash
firebase deploy --only firestore:rules --project tefontai
```

---

## Responsive Behaviour

| Breakpoint | Layout |
|------------|--------|
| > 1200px | Full desktop navbar with text labels and search bar |
| 801–1200px | Compact navbar with icon buttons |
| ≤ 800px | Hamburger menu, logo in title, search dialog |

Light and dark themes follow system preference or manual toggle (persisted locally).

---

## Browser Support

- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+

---

## Contact

- **Email:** [research@greatresearchhub.org](mailto:research@greatresearchhub.org)
- **Website:** [https://greatresearchhub.org](https://greatresearchhub.org)
- **Address:** CX-077-2667, Kasoa, Central Region, Ghana

---

## License

This project is licensed under the MIT License — see the LICENSE file for details.
