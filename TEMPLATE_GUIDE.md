# 🎯 Template Customization Checklist

Use this checklist when creating a new project from this template.

## ✅ Initial Setup (5 minutes)

- [ ] Clone/copy this template to a new directory
- [ ] Rename the project folder to match your project name
- [ ] Install dependencies: `pip install -r requirements_web.txt`
- [ ] Initialize git repository: `git init` (if not already done)
- [ ] Verify `.gitignore` is in place

## 🔐 Authentication Setup (10 minutes)

### Option A: Hardcoded (Quick Testing)
Edit `LoginResource.robot`:
- [ ] Update `${URL}` with your login page URL
- [ ] Update `${USERNAME}` and `${PASSWORD}` with test credentials
- [ ] Update `${USERNAME_FIELD}` selector (inspect element in browser)
- [ ] Update `${PASSWORD_FIELD}` selector (inspect element in browser)

### Option B: Secure Storage (Recommended)
- [ ] Run: `python secure_credentials.py --store`
- [ ] Test: `python secure_credentials.py --test`
- [ ] Update `SecureCredentials.SERVICE_NAME` to match your project
- [ ] Update field selectors in `get_variables()` function

## 🔍 Phase 1 Customization (20 minutes)

Edit `Phase1Scrape.robot`:

### URLs and Pagination
- [ ] Update `${COMPANIES_LIST_URL}` to your list/search page path
- [ ] Update `${START_PAGE}` if pagination doesn't start at 0
- [ ] Test pagination by visiting: `your-site.com/list?page=0`, `?page=1`, etc.

### Element Selectors
- [ ] Open your target site and inspect the list items
- [ ] Update selector in `Extract Companies From Current Page`:
  ```robot
  @{company_elements}=    Get WebElements    xpath=YOUR_SELECTOR
  ```

### Field Extraction
- [ ] Update `Extract Single Company Data` to extract your fields:
  ```robot
  ${field1}=    Execute JavaScript
  ...    return arguments[0].querySelector('YOUR_SELECTOR')?.textContent.trim();
  ...    ARGUMENTS    ${element}
  ```
- [ ] Update the dictionary creation with your fields
- [ ] Update `Create Initial CSV` with your column headers
- [ ] Update `Append Companies To CSV` to include your fields

### Pagination Detection
- [ ] Update `Page Has Companies` selector to match your list items
- [ ] Update "no results" message text if your site uses one

## 🔬 Phase 2 Customization (30 minutes)

Edit `Phase2Enrichment.robot`:

### Detail Page Extraction
- [ ] Update `Extract Company Details` to navigate to your detail pages
- [ ] Add field extraction for each detail you need:
  ```robot
  ${detail1}=    Get Text    css:YOUR_SELECTOR
  ```
- [ ] Update dictionary to include new fields
- [ ] Handle any subpages (like "People" tab example in template)

### CSV Output
- [ ] Update `Write Enriched Companies To CSV` headers:
  ```robot
  ${header}=    Set Variable    Field1,Field2,Field3,...\n
  ```
- [ ] Update the row creation to include all your fields
- [ ] Update `Escape CSV Field` calls for fields that might contain commas/quotes

## 🧪 Testing (15 minutes)

### Test Login
- [ ] Run: `robot -t "Extract Company List Only" Phase1Scrape.robot`
- [ ] Verify login works (watch browser open)
- [ ] Complete MFA manually if required
- [ ] Verify `session_cookies.json` is created

### Test Session Reuse
- [ ] Run the same command again
- [ ] Verify it says "Successfully logged in with saved session!"
- [ ] Should skip MFA this time

### Test Phase 1
- [ ] Let Phase 1 run for 2-3 pages
- [ ] Stop execution (Ctrl+C)
- [ ] Check `output/companies.csv` for correct data
- [ ] Verify column headers are correct
- [ ] Verify data is properly escaped

### Test Phase 2
- [ ] Delete all but 2-3 rows from CSV (keep header)
- [ ] Run: `robot Phase2Enrichment.robot`
- [ ] Verify detail pages are visited
- [ ] Check CSV has enriched data

## 🎨 Optional Enhancements

- [ ] Add custom logging messages
- [ ] Add screenshots on failure:
  ```robot
  Run Keyword If Test Failed    Capture Page Screenshot
  ```
- [ ] Add retry logic for failed extractions
- [ ] Add email notifications on completion
- [ ] Add progress tracking dashboard
- [ ] Add data validation checks
- [ ] Add duplicate detection

## 📋 Naming Conventions

Consider renaming files to match your domain:

**Generic Template:**
- `Phase1Scrape.robot` → `Phase1ExtractProducts.robot`
- `Phase2Enrichment.robot` → `Phase2ProductDetails.robot`
- `companies.csv` → `products.csv`

**Example: Real Estate Scraper**
- `Phase1ExtractProperties.robot`
- `Phase2PropertyDetails.robot`
- `properties.csv`

**Example: Job Scraper**
- `Phase1ExtractJobs.robot`
- `Phase2JobDetails.robot`
- `jobs.csv`

## 🚀 Ready to Deploy?

Before running in production:

- [ ] Test on sample data (small page range)
- [ ] Verify all field extractions work
- [ ] Test error handling (block a URL manually, see what happens)
- [ ] Review logs for sensitive data before sharing
- [ ] Set appropriate `${MAX_PAGES}` limit
- [ ] Add rate limiting if needed (`Sleep    1s` between pages)
- [ ] Schedule with Task Scheduler (Windows) or cron (Linux)

## 📊 Production Checklist

- [ ] Test full run end-to-end
- [ ] Verify CSV output quality
- [ ] Check for duplicates
- [ ] Validate data accuracy (spot check 10-20 entries)
- [ ] Monitor first production run closely
- [ ] Set up alerts for failures
- [ ] Document any site-specific quirks

## 🎓 Next Steps

After successful customization:

1. **Document Your Changes**
   - Update README.md with project-specific instructions
   - Add screenshots of key pages/selectors
   - Document any site-specific timing issues

2. **Version Control**
   - Commit initial working version
   - Tag as v1.0
   - Create branches for experiments

3. **Maintenance Plan**
   - Schedule regular test runs
   - Monitor for site changes
   - Keep dependencies updated

---

**Time Estimate:** 1-2 hours for basic customization, 4-6 hours for complex sites

**Difficulty Level:** 
- Beginner: Follow checklist exactly, use provided selectors as examples
- Intermediate: Customize field extractions, add error handling
- Advanced: Add parallel processing, database storage, API integration

Good luck! 🚀

