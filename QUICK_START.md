# ⚡ Quick Start Guide

**1-minute setup** for experienced Robot Framework users.

## Install

```bash
pip install -r requirements_web.txt
```

## Configure

Edit `LoginResource.robot`:
```robot
${URL}                   https://your-site.com/login
${USERNAME_FIELD}        id=your-username-field
${PASSWORD_FIELD}        id=your-password-field
```

## Run

```bash
# Phase 1: Extract list
robot -t "Extract Company List Only" Phase1Scrape.robot

# Phase 1 + 2: Extract and enrich
robot -t "Complete Company Extraction With Details" Phase1Scrape.robot

# Phase 2 only: Enrich existing CSV
robot Phase2Enrichment.robot
```

## Secure Credentials (Optional)

```bash
python secure_credentials.py --store
robot --variablefile secure_credentials.py Phase1Scrape.robot
```

## Common Commands

```bash
# Run with debug logs
robot --loglevel DEBUG Phase1Scrape.robot

# Slow down for debugging
robot --variable SELENIUM_SPEED:1s Phase1Scrape.robot

# Use different browser
robot --variable BROWSER:Firefox Phase1Scrape.robot

# Run specific test by tag
robot -i phase1 Phase1Scrape.robot
```

## Output

- **CSV Data:** `output/companies.csv`
- **Logs:** `log.html`, `report.html`
- **Session:** `session_cookies.json`

## What to Customize

1. **LoginResource.robot** - Login URL and field selectors
2. **Phase1Scrape.robot** - List page URL and item selectors
3. **Phase2Enrichment.robot** - Detail page selectors

See `TEMPLATE_GUIDE.md` for detailed customization checklist.

---

**Need help?** See `README.md` for full documentation and troubleshooting.

