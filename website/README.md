# Jyotish Aura Website

A responsive, static website and dashboard preview for Jyotish Aura.

## Features
- Responsive desktop, tablet and mobile layouts.
- English, Hindi, Kannada and Telugu interface translations.
- Royal-purple and warm-gold visual system with optional light theme.
- Interactive language selector, mobile navigation and theme switch with saved preferences.\n- Journey overview, free/premium roadmap, FAQ and GitHub project links.\n- Keyboard skip link, focus indicators, reduced-motion support and social metadata.\n- Translated content for the added sections in all four supported website languages.
- No backend, account, payment or AI service is connected.
- Sample Panchang content is clearly marked as illustrative.

## Preview locally
Open `index.html` in a browser, or run a local static server from this folder:

```bash
python3 -m http.server 8000
```

Then visit `http://localhost:8000`.

## Deploy
The repository's GitHub Pages workflow publishes this folder when changes are pushed to the default branch. In GitHub, enable Pages with **GitHub Actions** as the build and deployment source if it is not already enabled.

The website is a companion presentation layer. The existing Flutter application remains the source for live chart calculations and saved birth profiles.
