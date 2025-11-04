# 🤖 RPA Web Scraping Template

A reusable **Robot Framework** template for building web scraping RPA bots with authentication, session management, and multi-phase data extraction.

## 📋 What's Included

This template provides a complete foundation for web scraping projects that require:
- ✅ Secure login with MFA (Multi-Factor Authentication)
- ✅ Session persistence (skip MFA on subsequent runs)
- ✅ Multi-phase data extraction (list → details)
- ✅ Pagination handling
- ✅ CSV data export
- ✅ Secure credential storage

## 🗂️ Project Structure

```
RPA_Web/
├── LoginResource.robot          # 🔐 Reusable login & session management
├── Phase1Scrape.robot           # 📋 Extract entity lists with pagination
├── Phase2Enrichment.robot       # 🔍 Enrich entities with detailed data
├── secure_credentials.py        # 🔒 Secure credential management
├── requirements_web.txt         # 📦 Python dependencies
└── output/                      # 📁 Generated CSV files (created at runtime)
    └── companies.csv            # Example output file
```

---

## 🚀 Quick Start

### 1. Clone This Template

```bash
# Create a new project from this template
git clone <your-template-repo-url> MyNewProject
cd MyNewProject
```

### 2. Install Dependencies

```bash
pip install -r requirements_web.txt
```

**Dependencies installed:**
- `robotframework>=6.0` - Core automation framework
- `robotframework-seleniumlibrary>=6.0` - Web automation
- `selenium>=4.0` - Browser driver
- `webdriver-manager>=4.0` - Automatic driver management
- `keyring>=24.0` - Secure credential storage

### 3. Configure Your Target Website

Edit **`LoginResource.robot`** with your site's details:

```robot
*** Variables ***
${URL}                   https://your-site.com/login
${USERNAME}              your_username
${PASSWORD}              your_password
${BROWSER}               Chrome
${USERNAME_FIELD}        id=username          # Update selector
${PASSWORD_FIELD}        id=password          # Update selector
```

### 4. (Optional) Use Secure Credentials

Instead of hardcoding credentials, use Windows Credential Manager:

```bash
# Store credentials securely
python secure_credentials.py --store

# Test retrieval
python secure_credentials.py --test

# Run bot with secure credentials
robot --variablefile secure_credentials.py Phase1Scrape.robot
```

### 5. Run Your First Scrape

```bash
# Phase 1 only: Extract list of entities
robot -t "Extract Company List Only" Phase1Scrape.robot

# Phase 1 + 2: Extract list and enrich with details
robot -t "Complete Company Extraction With Details" Phase1Scrape.robot

# Phase 2 only: Enrich existing CSV with details
robot Phase2Enrichment.robot
```

---

## 🎯 Customizing for Your Project

### Step 1: Update Login Flow

**File:** `LoginResource.robot`

1. **Update selectors** to match your login form:
   ```robot
   ${USERNAME_FIELD}        css:#email
   ${PASSWORD_FIELD}        css:#password
   ```

2. **Adjust MFA handling** if needed:
   - Current implementation: Manual MFA entry (60s timeout)
   - For email-based MFA automation, see comments in `requirements_web.txt`

3. **Customize session validation**:
   ```robot
   Verify Still Logged In
       [Documentation]    Check if session is still valid
       ${current_url}=    Get Location
       Should Not Contain    ${current_url}    /login
   ```

### Step 2: Customize Phase 1 (List Extraction)

**File:** `Phase1Scrape.robot`

1. **Update the list page URL**:
   ```robot
   ${COMPANIES_LIST_URL}   /search/firms    # Change to your list page
   ```

2. **Update the entity selector**:
   ```robot
   Extract Companies From Current Page
       # Change this selector to match your list items
       @{company_elements}=    Get WebElements    xpath=//*[contains(@class,'item-card')]
   ```

3. **Update field extraction logic**:
   ```robot
   Extract Single Company Data
       [Arguments]    ${element}
       
       # Customize these to extract your specific fields
       ${name}=    Execute JavaScript    
       ...    return arguments[0].querySelector('h2.title')?.textContent.trim();
       ...    ARGUMENTS    ${element}
       
       ${url}=    Execute JavaScript
       ...    return arguments[0].querySelector('a')?.getAttribute('href');
       ...    ARGUMENTS    ${element}
   ```

4. **Update CSV headers**:
   ```robot
   Create Initial CSV
       ${header}=    Set Variable    Name,URL,Status,Field1,Field2\n
   ```

### Step 3: Customize Phase 2 (Detail Enrichment)

**File:** `Phase2Enrichment.robot`

1. **Update detail extraction logic**:
   ```robot
   Extract Company Details
       [Arguments]    ${company}
       
       # Navigate to detail page
       Navigate To Page    ${company}[internal_url]
       
       # Extract your specific fields
       ${field1}=    Get Text    css:.field1-selector
       ${field2}=    Get Text    css:.field2-selector
       
       # Add to company dictionary
       Set To Dictionary    ${company}    field1=${field1}
       Set To Dictionary    ${company}    field2=${field2}
       
       RETURN    ${company}
   ```

2. **Update CSV output**:
   ```robot
   Write Enriched Companies To CSV
       ${header}=    Set Variable    Name,URL,Field1,Field2,Status\n
   ```

---

## 📚 Key Features Explained

### 🔐 Session Persistence

The template automatically saves browser cookies after successful MFA login:
- **First run:** Full login with MFA (manual entry)
- **Subsequent runs:** Reuses saved session (skips MFA)
- **Expired session:** Automatically detects and performs full login

**Session file:** `session_cookies.json` (auto-generated)

### 📄 Multi-Phase Architecture

**Phase 1: List Extraction**
- Scrapes entity lists with pagination
- Outputs basic info to CSV
- Fast, bulk data collection

**Phase 2: Detail Enrichment**
- Reads CSV from Phase 1
- Visits each entity's detail page
- Extracts comprehensive information
- Updates CSV with enriched data

**Why separate phases?**
- Resume from failures (don't re-scrape list)
- Test detail extraction on sample data
- Run Phase 1 daily, Phase 2 weekly
- Parallel processing options

### 🔄 Pagination Handling

Automatic pagination with safety limits:
```robot
${START_PAGE}           0
${MAX_PAGES}            999           # Safety limit
```

Loop detection prevents infinite pagination:
- Checks for "no results" messages
- Validates page has content

---

## 🛠️ Advanced Usage

### Running Specific Test Cases

```bash
# Run by test name
robot -t "Extract Company List Only" Phase1Scrape.robot

# Run by tag
robot -i phase1 Phase1Scrape.robot
robot -i phase2 Phase2Enrichment.robot
```

### Custom Output Directory

```bash
# Change output location
robot --variablefile custom_vars.py Phase1Scrape.robot
```

**custom_vars.py:**
```python
OUTPUT_DIR = 'C:/RPA/output'
```

### Debugging

```bash
# Run with detailed logs
robot --loglevel DEBUG Phase1Scrape.robot

# Slow down execution (see each step)
robot --variable SELENIUM_SPEED:1s Phase1Scrape.robot
```

### Different Browsers

```bash
# Use Firefox instead of Chrome
robot --variable BROWSER:Firefox Phase1Scrape.robot
```

---

## 🔒 Security Best Practices

### ✅ DO:
- Use `secure_credentials.py` for storing credentials
- Add `session_cookies.json` to `.gitignore`
- Add `*.csv` output files to `.gitignore`
- Review logs before sharing (may contain sensitive data)

### ❌ DON'T:
- Commit credentials to version control
- Share session cookie files
- Hardcode passwords in robot files
- Commit output CSV files with real data

### Recommended `.gitignore`

```gitignore
# Sensitive files
session_cookies.json
*.csv

# Output directories
output/
log.html
report.html
output.xml

# Python
__pycache__/
*.pyc
*.pyo
*.pyd
.Python

# Virtual environments
venv/
env/
.venv/

# IDE
.vscode/
.idea/
*.swp
*.swo
```

---

## 🐛 Troubleshooting

### Issue: "Session expired" every run
**Solution:** Check if your site uses additional auth mechanisms (tokens, headers). May need to save more than cookies.

### Issue: "Element not found"
**Solution:** 
1. Open browser manually and inspect the element
2. Try different selector strategies (id, css, xpath)
3. Add wait times: `Wait Until Page Contains Element    css:.selector    timeout=10s`

### Issue: "WebDriver not found"
**Solution:** `webdriver-manager` should handle this automatically. If issues persist:
```bash
pip install --upgrade webdriver-manager selenium
```

### Issue: MFA timeout too short
**Solution:** Increase timeout in `LoginResource.robot`:
```robot
${MFA_TIMEOUT}           120s    # Increase to 2 minutes
```

---

## 📝 Example Projects

### Use Case 1: Company Directory Scraper
- Phase 1: Extract all company names and URLs
- Phase 2: Visit each company page, extract contact info, employees, locations

### Use Case 2: Product Catalog Scraper
- Phase 1: Extract product listing with basic info (name, price, URL)
- Phase 2: Visit each product page, extract specs, images, reviews

### Use Case 3: Job Board Scraper
- Phase 1: Extract all job postings (title, company, location)
- Phase 2: Extract full job descriptions, requirements, benefits

---

## 🤝 Contributing

This is a template project. Feel free to:
- Fork and customize for your needs
- Submit improvements via pull requests
- Share your use cases and customizations

---

## 📄 License

This template is provided as-is for personal and commercial use. Modify freely!

---

## 🎓 Resources

- [Robot Framework Documentation](https://robotframework.org/robotframework/)
- [SeleniumLibrary Keyword Documentation](https://robotframework.org/SeleniumLibrary/SeleniumLibrary.html)
- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)

---

## 📧 Support

For questions about this template:
1. Check the troubleshooting section above
2. Review Robot Framework documentation
3. Inspect your target website's HTML structure
4. Test selectors in browser DevTools first

---

**Happy Automating! 🤖✨**

