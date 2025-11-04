*** Settings ***
Documentation     Phase 1: Extract company list to CSV (optionally runs Phase 2)
Resource          LoginResource.robot
Resource          Phase2Enrichment.robot
Library           SeleniumLibrary
Library           OperatingSystem
Library           String
Library           Collections

*** Variables ***
${OUTPUT_DIR}           ${CURDIR}${/}output
${COMPANIES_CSV}        ${OUTPUT_DIR}${/}companies.csv
${COMPANIES_LIST_URL}   /search/firms    # Adjust to your actual URL
${START_PAGE}           0
${MAX_PAGES}            999           # Safety limit

*** Test Cases ***
Extract Company List Only
    [Documentation]    Phase 1 only: Extract company list to CSV
    [Tags]    phase1    list
    [Setup]    Run Keywords
    ...    Create Directory    ${OUTPUT_DIR}
    ...    AND    Login With Session Persistence
    
    # Phase 1: Extract list of all companies (with pagination)
    Extract All Companies To CSV
    
    [Teardown]    Close Browser

Complete Company Extraction With Details
    [Documentation]    Phase 1 + Phase 2: Extract list then enrich with details
    [Tags]    phase1    phase2    complete
    [Setup]    Run Keywords
    ...    Create Directory    ${OUTPUT_DIR}
    ...    AND    Login With Session Persistence
    
    # Phase 1: Extract list of all companies (with pagination)
    Extract All Companies To CSV
    
    # Phase 2: Enrich with details (from Phase2Enrichment.robot)
    Enrich Companies With Details
    
    [Teardown]    Close Browser

*** Keywords ***
# =============================================================================
# PHASE 1: Extract Company List (with pagination)
# =============================================================================

Extract All Companies To CSV
    [Documentation]    Loop through pages, extract companies, append to CSV
    Log To Console    \n📋 PHASE 1: Extracting company list...
    
    # Create CSV with headers
    Create Initial CSV
    
    # Loop through pages until no results
    ${page_num}=    Set Variable    ${START_PAGE}
    ${has_results}=    Set Variable    ${True}
    
    WHILE    ${has_results} and ${page_num} <= ${MAX_PAGES}
        Log To Console    \n📄 Processing page ${page_num}...
        
        # Navigate to page
        Navigate To Page    ${COMPANIES_LIST_URL}?keyword=&page=${page_num}
        
        # Check if there are results on this page
        ${has_results}=    Page Has Companies
        
        IF    ${has_results}
            # Extract companies from current page
            ${companies}=    Extract Companies From Current Page
            ${count}=    Get Length    ${companies}
            Log To Console    Found ${count} companies on page ${page_num}
            
            # Append to CSV
            Append Companies To CSV    ${companies}
            
            # Move to next page
            ${page_num}=    Evaluate    ${page_num} + 1
        ELSE
            Log To Console    No more results found. Stopping.
        END
    END
    
    Log To Console    \n✓ Phase 1 complete! Companies saved to: ${COMPANIES_CSV}

Create Initial CSV
    [Documentation]    Create CSV file with headers
    ${header}=    Set Variable    Company Name,Internal URL,External URL,Status,Details Extracted\n
    Create File    ${COMPANIES_CSV}    ${header}
    Log To Console    ✓ Created CSV with headers

Page Has Companies
    [Documentation]    Check if current page has company results
    # Option 1: Check for specific element (using the same class as extraction)
    ${has_companies}=    Run Keyword And Return Status
    ...    Page Should Contain Element    xpath=//*[contains(@class,'group--firm')]
    
    # Option 2: Check for "no results" message
    ${has_no_results_msg}=    Run Keyword And Return Status
    ...    Page Should Contain    No companies found
    
    ${has_results}=    Evaluate    ${has_companies} and not ${has_no_results_msg}
    
    RETURN    ${has_results}

Extract Companies From Current Page
    [Documentation]    Extract all companies from the current page
    @{companies}=    Create List
    
    # Get all company elements (adjust selector to your site!)
    @{company_elements}=    Get WebElements    xpath=//*[contains(@class,'group--firm')]
    
    FOR    ${element}    IN    @{company_elements}
        ${company_data}=    Extract Single Company Data    ${element}
        Append To List    ${companies}    ${company_data}
    END
    
    RETURN    @{companies}

Extract Single Company Data
    [Documentation]    Extract data from a single company element using JavaScript
    [Arguments]    ${element}
    
    # SeleniumLibrary's relative selectors don't work with WebElement objects
    # So we use JavaScript to extract data directly from the element
    
    # Extract company name from h3 inside a.firm-title
    TRY
        ${name}=    Execute JavaScript
        ...    var el = arguments[0].querySelector('a.firm-title h3'); return el ? el.textContent.trim() : null;
        ...    ARGUMENTS    ${element}
        ${name}=    Set Variable If    '${name}' == 'None' or '${name}' == ''    Name Not Found    ${name}
    EXCEPT
        ${name}=    Set Variable    Name Not Found
    END
    
    # Extract internal URL from a.firm-title href
    TRY
        ${internal_url}=    Execute JavaScript
        ...    var el = arguments[0].querySelector('a.firm-title'); return el ? el.getAttribute('href') : null;
        ...    ARGUMENTS    ${element}
        ${internal_url}=    Set Variable If    '${internal_url}' == 'None' or '${internal_url}' == ''    /unknown    ${internal_url}
        ${internal_url}=    Extract Path From URL    ${internal_url}
    EXCEPT
        ${internal_url}=    Set Variable    /unknown
    END
    
    # Extract external URL from a.firm-url href
    TRY
        ${external_url}=    Execute JavaScript
        ...    var el = arguments[0].querySelector('a.firm-url'); return el ? el.getAttribute('href') : null;
        ...    ARGUMENTS    ${element}
        ${external_url}=    Set Variable If    '${external_url}' == 'None' or '${external_url}' == ''    N/A    ${external_url}
    EXCEPT
        ${external_url}=    Set Variable    N/A
    END
    
    # Create dictionary with company data
    ${company}=    Create Dictionary
    ...    name=${name}
    ...    internal_url=${internal_url}
    ...    external_url=${external_url}
    ...    status=Pending
    ...    details_extracted=No
    
    RETURN    ${company}

Extract Path From URL
    [Documentation]    Extract just the path from a full URL
    [Arguments]    ${url}
    
    # If URL is already a path, return it
    ${is_path}=    Run Keyword And Return Status
    ...    Should Start With    ${url}    /
    Return From Keyword If    ${is_path}    ${url}
    
    # Otherwise, extract path from full URL
    ${parts}=    Split String    ${url}    /
    ${path_parts}=    Get Slice From List    ${parts}    3
    ${path}=    Catenate    SEPARATOR=/    /    @{path_parts}
    
    RETURN    ${path}

Run Keyword And Return Status Then Value
    [Documentation]    Helper to get element attribute with default value
    [Arguments]    ${keyword}    @{args}    ${default}=${EMPTY}
    ${status}    ${value}=    Run Keyword And Ignore Error    ${keyword}    @{args}
    ${result}=    Set Variable If    '${status}' == 'PASS'    ${value}    ${default}
    RETURN    ${result}

Append Companies To CSV
    [Documentation]    Append company data to CSV file
    [Arguments]    ${companies}
    
    ${csv_content}=    Set Variable    ${EMPTY}
    
    FOR    ${company}    IN    @{companies}
        ${name}=    Get From Dictionary    ${company}    name
        ${internal_url}=    Get From Dictionary    ${company}    internal_url
        ${external_url}=    Get From Dictionary    ${company}    external_url
        ${status}=    Get From Dictionary    ${company}    status    default=Pending
        ${details}=    Get From Dictionary    ${company}    details_extracted    default=No
        
        # Escape quotes in CSV data
        ${name}=    Escape CSV Field    ${name}
        ${internal_url}=    Escape CSV Field    ${internal_url}
        ${external_url}=    Escape CSV Field    ${external_url}
        
        # Create CSV row
        ${row}=    Set Variable    ${name},${internal_url},${external_url},${status},${details}\n
        ${csv_content}=    Catenate    SEPARATOR=    ${csv_content}    ${row}
    END
    
    # Append to file
    Append To File    ${COMPANIES_CSV}    ${csv_content}

Escape CSV Field
    [Documentation]    Escape special characters for CSV (RFC 4180 compliant)
    [Arguments]    ${field}
    
    # Convert to string if not already
    ${field}=    Convert To String    ${field}
    
    # Remove line breaks
    ${field}=    Replace String    ${field}    \n    ${SPACE}
    ${field}=    Replace String    ${field}    \r    ${EMPTY}
    
    # Check if field needs quoting (contains comma, quote, or newline)
    ${needs_quotes}=    Run Keyword And Return Status
    ...    Should Match Regexp    ${field}    [",\\n\\r]
    
    IF    ${needs_quotes}
        # Escape existing quotes by doubling them (RFC 4180)
        ${field}=    Replace String    ${field}    "    ""
        # Wrap in quotes
        ${field}=    Set Variable    "${field}"
    END
    
    RETURN    ${field}

# =============================================================================
# NOTE: All Phase 2 keywords are imported from Phase2Enrichment.robot
# =============================================================================

