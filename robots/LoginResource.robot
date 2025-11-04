*** Settings ***
Documentation     Reusable login keywords - Import this into other Robot files
Library           SeleniumLibrary
Library           OperatingSystem
Library           Collections

*** Variables ***
${URL}                   https://example.com/login
${USERNAME}              your_username
${PASSWORD}              your_password
${BROWSER}               Chrome
${USERNAME_FIELD}        id=edit-name
${PASSWORD_FIELD}        id=edit-pass
${SESSION_FILE}          ${CURDIR}${/}session_cookies.json
${MFA_TIMEOUT}           60s

*** Keywords ***
Login With Session Persistence
    [Documentation]    Main login keyword - handles session reuse or full login
    # Try to reuse existing session first
    ${session_exists}=    Run Keyword And Return Status    File Should Exist    ${SESSION_FILE}
    
    Run Keyword If    ${session_exists}
    ...    Reuse Existing Session
    ...    ELSE
    ...    Perform Full Login With MFA

Reuse Existing Session
    [Documentation]    Attempts to login using saved cookies (skips MFA)
    Log To Console    \n🔄 Found saved session, attempting to reuse...
    
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    
    # Load saved cookies
    ${cookie_content}=    Get File    ${SESSION_FILE}
    @{cookies}=    Evaluate    json.loads('''${cookie_content}''')    json
    
    # Add each cookie to the browser
    FOR    ${cookie}    IN    @{cookies}
        ${name}=    Get From Dictionary    ${cookie}    name
        ${value}=    Get From Dictionary    ${cookie}    value
        Add Cookie    ${name}    ${value}
    END
    
    # Navigate to main page (should be logged in)
    Go To    ${URL}
    Sleep    2s
    
    # Check if we're actually logged in
    ${still_on_login}=    Run Keyword And Return Status
    ...    Page Should Contain Element    ${USERNAME_FIELD}
    
    Run Keyword If    ${still_on_login}
    ...    Run Keywords
    ...    Log To Console    ⚠ Session expired, performing full login...
    ...    AND    Close Browser
    ...    AND    Perform Full Login With MFA
    ...    ELSE
    ...    Log To Console    ✓ Successfully logged in with saved session!

Perform Full Login With MFA
    [Documentation]    Does full login with MFA, then saves the session
    Log To Console    \n🔐 Performing full login with MFA...
    
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    Set Selenium Speed    0.5s
    
    # Login steps
    Wait Until Page Contains Element    ${USERNAME_FIELD}    timeout=10s
    Input Text    ${USERNAME_FIELD}    ${USERNAME}
    Input Password    ${PASSWORD_FIELD}    ${PASSWORD}
    Press Keys    ${PASSWORD_FIELD}    RETURN
    
    # Wait for redirect to MFA page
    Log To Console    \n⏳ Waiting for MFA page to load...
    Wait Until Location Contains    /tfa/    timeout=10s
    Log To Console    ✓ MFA page detected!
    
    # Handle MFA
    Log To Console    \n============================================================
    Log To Console    MFA CODE REQUIRED!
    Log To Console    ============================================================
    Log To Console    \n1. Check your email for the verification code
    Log To Console    2. Enter the code in the browser window
    Log To Console    3. Click the "Verify" button
    Log To Console    \nYou have ${MFA_TIMEOUT} to complete this...
    Log To Console    ============================================================\n
    
    # Wait for manual MFA entry
    Sleep    ${MFA_TIMEOUT}
    
    # Save the session cookies
    Save Session Cookies
    Log To Console    \n✓ Session saved! Next run will skip MFA.

Save Session Cookies
    [Documentation]    Saves current browser cookies to file
    ${sl}=    Get Library Instance    SeleniumLibrary
    ${cookie_list}=    Evaluate    $sl.driver.get_cookies()
    
    ${json_content}=    Evaluate    json.dumps($cookie_list, indent=2)    json
    Create File    ${SESSION_FILE}    ${json_content}
    Log To Console    💾 Session cookies saved to: ${SESSION_FILE}

Navigate To Page
    [Documentation]    Navigate to a page within the domain (assumes already logged in)
    [Arguments]    ${page_path}
    ${base_url}=    Get Base URL
    Go To    ${base_url}${page_path}
    Sleep    2s    # Wait for page to load

Get Base URL
    [Documentation]    Extracts base URL from current location
    ${current_url}=    Get Location
    ${base_url}=    Evaluate    '/'.join($current_url.split('/')[:3])
    RETURN    ${base_url}

Verify Still Logged In
    [Documentation]    Checks if still logged in (not redirected to login page)
    ${current_url}=    Get Location
    ${on_login_page}=    Run Keyword And Return Status
    ...    Location Should Contain    /login
    Run Keyword If    ${on_login_page}
    ...    Fail    Session expired - logged out
    RETURN    ${True}

