*** Settings ***
Documentation     Phase 2 ONLY: Enrich existing companies.csv with detailed data
Resource          LoginResource.robot
Library           SeleniumLibrary
Library           OperatingSystem
Library           String
Library           Collections

*** Variables ***
${OUTPUT_DIR}           ${CURDIR}${/}output
${COMPANIES_CSV}        ${OUTPUT_DIR}${/}companies.csv

*** Test Cases ***
Enrich Existing Companies
    [Documentation]    Read companies.csv and add location + staff data
    [Tags]    phase2    enrichment
    [Setup]    Login With Session Persistence
    
    # Phase 2: Iterate through CSV and get details for each company
    Enrich Companies With Details
    
    [Teardown]    Close Browser

*** Keywords ***
# =============================================================================
# PHASE 2: Enrich with Details
# =============================================================================

Enrich Companies With Details
    [Documentation]    Read CSV, visit each company, extract details
    Log To Console    \n🔍 PHASE 2: Extracting company details...
    
    # Read CSV file
    @{companies}=    Read Companies From CSV
    ${total}=    Get Length    ${companies}
    Log To Console    Found ${total} companies to process
    
    # Process each company
    ${processed}=    Set Variable    0
    @{updated_companies}=    Create List
    
    FOR    ${company}    IN    @{companies}
        ${processed}=    Evaluate    ${processed} + 1
        Log To Console    \n[${processed}/${total}] Processing: ${company}[name]
        
        # Extract details for this company
        ${enriched_company}=    Extract Company Details    ${company}
        Append To List    ${updated_companies}    ${enriched_company}
    END
    
    # Rewrite CSV with updated data
    Write Enriched Companies To CSV    ${updated_companies}
    
    Log To Console    \n✓ Phase 2 complete! Enriched data saved to: ${COMPANIES_CSV}

Read Companies From CSV
    [Documentation]    Read companies from CSV file using proper CSV parsing
    ${content}=    Get File    ${COMPANIES_CSV}
    @{lines}=    Split To Lines    ${content}
    
    # Remove header
    Remove From List    ${lines}    0
    
    @{companies}=    Create List
    FOR    ${line}    IN    @{lines}
        # Skip empty lines
        ${is_empty}=    Run Keyword And Return Status    Should Be Empty    ${line}
        Continue For Loop If    ${is_empty}
        
        ${company}=    Parse CSV Line To Dictionary    ${line}
        Append To List    ${companies}    ${company}
    END
    
    RETURN    @{companies}

Parse CSV Line To Dictionary
    [Documentation]    Convert CSV line to dictionary using Python's csv module (handles quoted fields)
    [Arguments]    ${line}
    
    # Use Python's csv.reader to properly parse CSV with quoted fields
    @{fields}=    Evaluate    
    ...    __import__('csv').reader([r'''${line}''']).__next__()
    ...    modules=csv
    
    ${name}=    Get From List    ${fields}    0
    ${internal_url}=    Get From List    ${fields}    1
    ${external_url}=    Get From List    ${fields}    2
    ${status}=    Get From List    ${fields}    3
    ${details}=    Get From List    ${fields}    4
    
    ${company}=    Create Dictionary
    ...    name=${name}
    ...    internal_url=${internal_url}
    ...    external_url=${external_url}
    ...    status=${status}
    ...    details_extracted=${details}
    
    RETURN    ${company}

Extract Company Details
    [Documentation]    Navigate to company page and extract all details
    [Arguments]    ${company}
    
    ${internal_url}=    Get From Dictionary    ${company}    internal_url
    Log To Console    Visiting: ${internal_url}
    
    Navigate To Page    ${internal_url}
    
    # Wait for page to load
    Sleep    2s
    
    TRY
        # Extract company type
        TRY
            ${type}=    Get Text    css:div.field--name-field-firm-type
            Log To Console    ✓ Type: ${type}
        EXCEPT
            ${type}=    Set Variable    N/A
            Log To Console    ⚠ Type not found
        END
        
        # Extract all locations for this company
        @{locations}=    Extract All Company Locations
        ${location_count}=    Get Length    ${locations}
        Log To Console    ✓ Found ${location_count} locations
        
        # Extract total staff count
        ${staff_count}=    Extract Total Staff Count
        Log To Console    ✓ Total staff: ${staff_count}
        
        # Convert locations list to string for CSV storage
        ${locations_json}=    Evaluate    json.dumps($locations)    json
        
        # Add new fields to company dictionary
        Set To Dictionary    ${company}    type=${type}
        Set To Dictionary    ${company}    location_count=${location_count}
        Set To Dictionary    ${company}    locations=${locations_json}
        Set To Dictionary    ${company}    staff_count=${staff_count}
        Set To Dictionary    ${company}    status=Complete
        Set To Dictionary    ${company}    details_extracted=Yes
        
        Log To Console    ✓ Extracted details successfully
        
    EXCEPT    AS    ${error}
        Log To Console    ⚠ Failed to extract details: ${error}
        Set To Dictionary    ${company}    type=N/A
        Set To Dictionary    ${company}    location_count=0
        Set To Dictionary    ${company}    locations=[]
        Set To Dictionary    ${company}    staff_count=0
        Set To Dictionary    ${company}    status=Error
        Set To Dictionary    ${company}    details_extracted=Error: ${error}
    END
    
    RETURN    ${company}

Extract All Company Locations
    [Documentation]    Extract all locations for the company from the current page
    Log To Console    Extracting locations...
    
    # Find all location group containers
    @{location_elements}=    Get WebElements    css:div.firm__about-locations > div.group--location
    ${count}=    Get Length    ${location_elements}
    
    @{locations}=    Create List
    
    FOR    ${location_element}    IN    @{location_elements}
        ${location}=    Extract Single Location    ${location_element}
        Append To List    ${locations}    ${location}
    END
    
    RETURN    @{locations}

Extract Single Location
    [Documentation]    Extract address details from a single location element using JavaScript
    [Arguments]    ${element}
    
    # Use JavaScript to extract all location data in one call (more efficient)
    ${location_data}=    Execute JavaScript
    ...    var el = arguments[0];
    ...    return {
    ...        street: el.querySelector('span.address-line1')?.textContent?.trim() || 'N/A',
    ...        city: el.querySelector('span.locality')?.textContent?.trim() || 'N/A',
    ...        state: el.querySelector('span.administrative-area')?.textContent?.trim() || 'N/A',
    ...        zip: el.querySelector('span.postal-code')?.textContent?.trim() || 'N/A'
    ...    };
    ...    ARGUMENTS    ${element}
    
    # Convert the JavaScript object to a Robot Framework dictionary
    ${location}=    Create Dictionary
    ...    street=${location_data}[street]
    ...    city=${location_data}[city]
    ...    state=${location_data}[state]
    ...    zip=${location_data}[zip]
    
    RETURN    ${location}

Extract Total Staff Count
    [Documentation]    Navigate to People page and count total staff across all pages
    Log To Console    Extracting staff count...
    
    # Get the People page URL
    ${people_url}=    Get People Page URL
    
    IF    '${people_url}' == 'N/A'
        Log To Console    ⚠ No People page found
        RETURN    0
    END
    
    # Navigate to People page
    Navigate To Page    ${people_url}
    Sleep    2s
    
    # Count staff across all paginated pages
    ${total_staff}=    Count Staff Across Pages    ${people_url}
    
    RETURN    ${total_staff}

Get People Page URL
    [Documentation]    Find the People link in the menu and return its URL
    
    # Strategy: Try multiple XPath selectors to find the "People" link
    # Priority: Match by href containing '/people', then by text content
    
    TRY
        # Tier 1: Match by href containing '/people' (most robust)
        ${people_link}=    Get WebElement    xpath=//li[contains(@class,'menu-item')]//a[contains(@href,'/people')]
        ${people_url}=    Get Element Attribute    ${people_link}    href
        ${people_path}=    Execute JavaScript    return new URL('${people_url}').pathname;
        RETURN    ${people_path}
    EXCEPT
        TRY
            # Tier 2: Match by text content "People"
            ${people_link}=    Get WebElement    xpath=//li[contains(@class,'menu-item')]//a[contains(@class,'menu-item--link') and contains(text(),'People')]
            ${people_url}=    Get Element Attribute    ${people_link}    href
            ${people_path}=    Execute JavaScript    return new URL('${people_url}').pathname;
            RETURN    ${people_path}
        EXCEPT
            TRY
                # Tier 3: Match by normalized text
                ${people_link}=    Get WebElement    xpath=//li[contains(@class,'menu-item')]//a[normalize-space(text())='People']
                ${people_url}=    Get Element Attribute    ${people_link}    href
                ${people_path}=    Execute JavaScript    return new URL('${people_url}').pathname;
                RETURN    ${people_path}
            EXCEPT
                Log To Console    ⚠ Could not find People link
                RETURN    N/A
            END
        END
    END

Count Staff Across Pages
    [Documentation]    Count staff by paginating through all pages with loop detection
    [Arguments]    ${base_url}
    
    ${page}=    Set Variable    0
    ${previous_first_name}=    Set Variable    ${EMPTY}
    ${total_staff}=    Set Variable    0
    
    WHILE    ${True}
        # Navigate to current page
        ${paginated_url}=    Set Variable    ${base_url}?page=${page}
        Navigate To Page    ${paginated_url}
        Sleep    2s
        
        # Get first staff name on this page
        ${current_first_name}=    Get First Staff Name On Page
        
        # If we got the same first person as previous page, we've looped back
        # Using $variable syntax to avoid quote escaping issues with names containing apostrophes
        IF    $current_first_name == $previous_first_name and $page > 0
            Log To Console    Loop detected at page ${page}. Previous page was the last.
            RETURN    ${total_staff}
        END
        
        # If no staff found, we're done
        IF    $current_first_name == 'N/A'
            Log To Console    No staff found on page ${page}
            RETURN    ${total_staff}
        END
        
        # Count staff on this page
        ${staff_on_page}=    Count Staff On Current Page
        ${total_staff}=    Evaluate    ${total_staff} + ${staff_on_page}
        Log To Console    Page ${page}: ${staff_on_page} staff (total: ${total_staff})
        
        # Prepare for next iteration
        ${previous_first_name}=    Set Variable    ${current_first_name}
        ${page}=    Evaluate    ${page} + 1
    END
    
    RETURN    ${total_staff}

Get First Staff Name On Page
    [Documentation]    Get the name of the first staff member on current page
    
    TRY
        ${first_name}=    Get Text    css:div.user-content--details > div.user-content__item--name
        RETURN    ${first_name}
    EXCEPT
        RETURN    N/A
    END

Count Staff On Current Page
    [Documentation]    Count number of staff on current page
    
    @{staff_elements}=    Get WebElements    css:div.user-content--details > div.user-content__item--name
    ${count}=    Get Length    ${staff_elements}
    
    RETURN    ${count}

Write Enriched Companies To CSV
    [Documentation]    Write updated company data to CSV
    [Arguments]    ${companies}
    
    # Create new CSV with enhanced headers
    ${header}=    Set Variable    Company Name,Internal URL,External URL,Status,Details Extracted,Type,Location Count,Locations JSON,Staff Count\n
    ${csv_content}=    Set Variable    ${header}
    
    FOR    ${company}    IN    @{companies}
        ${name}=    Get From Dictionary    ${company}    name
        ${internal_url}=    Get From Dictionary    ${company}    internal_url
        ${external_url}=    Get From Dictionary    ${company}    external_url
        ${status}=    Get From Dictionary    ${company}    status
        ${details}=    Get From Dictionary    ${company}    details_extracted
        ${type}=    Get From Dictionary    ${company}    type    default=N/A
        ${location_count}=    Get From Dictionary    ${company}    location_count    default=0
        ${locations}=    Get From Dictionary    ${company}    locations    default=[]
        ${staff_count}=    Get From Dictionary    ${company}    staff_count    default=0
        
        # Escape fields
        ${name}=    Escape CSV Field    ${name}
        ${type}=    Escape CSV Field    ${type}
        ${locations}=    Escape CSV Field    ${locations}
        ${details}=    Escape CSV Field    ${details}
        
        # Create row
        ${row}=    Set Variable    ${name},${internal_url},${external_url},${status},${details},${type},${location_count},${locations},${staff_count}\n
        ${csv_content}=    Catenate    SEPARATOR=    ${csv_content}    ${row}
    END
    
    # Overwrite file with enriched data
    Create File    ${COMPANIES_CSV}    ${csv_content}
    Log To Console    💾 Enriched CSV saved: ${COMPANIES_CSV}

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

