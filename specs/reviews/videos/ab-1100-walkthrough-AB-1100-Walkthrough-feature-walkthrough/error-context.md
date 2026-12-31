# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: ab-1100-walkthrough.spec.ts >> AB-1100 Walkthrough
- Location: e2e\ab-1100-walkthrough.spec.ts:4:1

# Error details

```
Error: expect(locator).toBeVisible() failed

Locator: getByText(/Estimate successfully repriced/i)
Expected: visible
Timeout: 10000ms
Error: element(s) not found

Call log:
  - Expect "toBeVisible" getByText(/Estimate successfully repriced/i) with timeout 10000ms
  - waiting for getByText(/Estimate successfully repriced/i)

```

```yaml
- banner:
  - heading "GovTech Pricing Estimator" [level=1]
  - text: Active User Role
  - combobox "Active User Role":
    - option "Bid Reviewer"
    - option "Commercial Director" [selected]
    - option "Delivery Manager"
  - text: Select Language
  - combobox "Select Language":
    - option "English (en-GB)" [selected]
    - option "Cymraeg (cy-GB)"
    - option "Gàidhlig (gd-GB)"
- region "BETA":
  - strong: BETA
  - text: This is a new service – your feedback will help us to improve it.
- region "Active User Role": NOTICE Bid Reviewer role does not have permission to re-price estimates.
- navigation "GovTech Pricing Estimator":
  - list:
    - listitem:
      - link "Estimate Builder":
        - /url: /builder
    - listitem:
      - link "Saved Estimates":
        - /url: /estimates
    - listitem:
      - link "SFIA Rate Card":
        - /url: /rate-card
- main:
  - alert "Error":
    - heading "Error" [level=2]
    - paragraph: Bid Reviewer role does not have permission to re-price estimates.
    - button "Dismiss"
  - heading "Saved Estimates" [level=2]
  - button "Save Estimate"
  - textbox "Search saved estimates..."
  - table:
    - rowgroup:
      - row "Estimate Title Creation Date Gross Total Actions":
        - columnheader "Estimate Title"
        - columnheader "Creation Date"
        - columnheader "Gross Total"
        - columnheader "Actions"
    - rowgroup:
      - row "v1.0 Estimate E1 Dec 31, 2026 £0.00 Audit Re-price Estimate E1 Load into Builder Estimate E1 Delete Estimate E1":
        - cell "v1.0 Estimate E1"
        - cell "Dec 31, 2026"
        - cell "£0.00"
        - cell "Audit Re-price Estimate E1 Load into Builder Estimate E1 Delete Estimate E1":
          - button "Audit"
          - button "Re-price Estimate E1": Clone & Re-price
          - button "Load into Builder Estimate E1": Load into Builder
          - button "Delete Estimate E1": Delete
      - row "v1.0 Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640 Load into Builder Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640 Delete Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640":
        - cell "v1.0 Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640 Load into Builder Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640 Delete Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640":
          - button "Audit"
          - button "Re-price Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640": Clone & Re-price
          - button "Load into Builder Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640": Load into Builder
          - button "Delete Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640": Delete
      - row "v1.0 Post Test abf86a85-35d3-43de-a185-c02db278eb04 Dec 31, 2026 £3,105.00 Audit Re-price Post Test abf86a85-35d3-43de-a185-c02db278eb04 Load into Builder Post Test abf86a85-35d3-43de-a185-c02db278eb04 Delete Post Test abf86a85-35d3-43de-a185-c02db278eb04":
        - cell "v1.0 Post Test abf86a85-35d3-43de-a185-c02db278eb04"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test abf86a85-35d3-43de-a185-c02db278eb04 Load into Builder Post Test abf86a85-35d3-43de-a185-c02db278eb04 Delete Post Test abf86a85-35d3-43de-a185-c02db278eb04":
          - button "Audit"
          - button "Re-price Post Test abf86a85-35d3-43de-a185-c02db278eb04": Clone & Re-price
          - button "Load into Builder Post Test abf86a85-35d3-43de-a185-c02db278eb04": Load into Builder
          - button "Delete Post Test abf86a85-35d3-43de-a185-c02db278eb04": Delete
      - row "v1.0 Post Test a40a0113-e649-41db-88ad-cfbc16eda020 Dec 31, 2026 £3,105.00 Audit Re-price Post Test a40a0113-e649-41db-88ad-cfbc16eda020 Load into Builder Post Test a40a0113-e649-41db-88ad-cfbc16eda020 Delete Post Test a40a0113-e649-41db-88ad-cfbc16eda020":
        - cell "v1.0 Post Test a40a0113-e649-41db-88ad-cfbc16eda020"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test a40a0113-e649-41db-88ad-cfbc16eda020 Load into Builder Post Test a40a0113-e649-41db-88ad-cfbc16eda020 Delete Post Test a40a0113-e649-41db-88ad-cfbc16eda020":
          - button "Audit"
          - button "Re-price Post Test a40a0113-e649-41db-88ad-cfbc16eda020": Clone & Re-price
          - button "Load into Builder Post Test a40a0113-e649-41db-88ad-cfbc16eda020": Load into Builder
          - button "Delete Post Test a40a0113-e649-41db-88ad-cfbc16eda020": Delete
      - row "v1.0 Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73 Load into Builder Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73 Delete Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73":
        - cell "v1.0 Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73 Load into Builder Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73 Delete Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73":
          - button "Audit"
          - button "Re-price Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73": Clone & Re-price
          - button "Load into Builder Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73": Load into Builder
          - button "Delete Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73": Delete
      - row "v1.0 Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2 Dec 31, 2026 £3,105.00 Audit Re-price Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2 Load into Builder Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2 Delete Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2":
        - cell "v1.0 Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2 Load into Builder Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2 Delete Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2":
          - button "Audit"
          - button "Re-price Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2": Clone & Re-price
          - button "Load into Builder Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2": Load into Builder
          - button "Delete Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2": Delete
      - row "v1.0 Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface Dec 31, 2026 £3,105.00 Audit Re-price Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface Load into Builder Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface Delete Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface":
        - cell "v1.0 Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface Load into Builder Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface Delete Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface":
          - button "Audit"
          - button "Re-price Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface": Clone & Re-price
          - button "Load into Builder Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface": Load into Builder
          - button "Delete Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface": Delete
      - row "v1.0 Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba Dec 31, 2026 £3,105.00 Audit Re-price Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba Load into Builder Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba Delete Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba":
        - cell "v1.0 Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba Load into Builder Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba Delete Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba":
          - button "Audit"
          - button "Re-price Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba": Clone & Re-price
          - button "Load into Builder Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba": Load into Builder
          - button "Delete Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba": Delete
      - row "v1.0 Post Test 47680997-64d1-43aa-897a-8f2c3f58febd Dec 31, 2026 £3,105.00 Audit Re-price Post Test 47680997-64d1-43aa-897a-8f2c3f58febd Load into Builder Post Test 47680997-64d1-43aa-897a-8f2c3f58febd Delete Post Test 47680997-64d1-43aa-897a-8f2c3f58febd":
        - cell "v1.0 Post Test 47680997-64d1-43aa-897a-8f2c3f58febd"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 47680997-64d1-43aa-897a-8f2c3f58febd Load into Builder Post Test 47680997-64d1-43aa-897a-8f2c3f58febd Delete Post Test 47680997-64d1-43aa-897a-8f2c3f58febd":
          - button "Audit"
          - button "Re-price Post Test 47680997-64d1-43aa-897a-8f2c3f58febd": Clone & Re-price
          - button "Load into Builder Post Test 47680997-64d1-43aa-897a-8f2c3f58febd": Load into Builder
          - button "Delete Post Test 47680997-64d1-43aa-897a-8f2c3f58febd": Delete
      - row "v1.0 Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842 Load into Builder Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842 Delete Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842":
        - cell "v1.0 Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842 Load into Builder Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842 Delete Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842":
          - button "Audit"
          - button "Re-price Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842": Clone & Re-price
          - button "Load into Builder Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842": Load into Builder
          - button "Delete Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842": Delete
      - row "v1.0 Post Test 19375c35-8be0-489b-9e20-44f56a153f64 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 19375c35-8be0-489b-9e20-44f56a153f64 Load into Builder Post Test 19375c35-8be0-489b-9e20-44f56a153f64 Delete Post Test 19375c35-8be0-489b-9e20-44f56a153f64":
        - cell "v1.0 Post Test 19375c35-8be0-489b-9e20-44f56a153f64"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 19375c35-8be0-489b-9e20-44f56a153f64 Load into Builder Post Test 19375c35-8be0-489b-9e20-44f56a153f64 Delete Post Test 19375c35-8be0-489b-9e20-44f56a153f64":
          - button "Audit"
          - button "Re-price Post Test 19375c35-8be0-489b-9e20-44f56a153f64": Clone & Re-price
          - button "Load into Builder Post Test 19375c35-8be0-489b-9e20-44f56a153f64": Load into Builder
          - button "Delete Post Test 19375c35-8be0-489b-9e20-44f56a153f64": Delete
      - row "v1.0 Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa Dec 31, 2026 £3,105.00 Audit Re-price Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa Load into Builder Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa Delete Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa":
        - cell "v1.0 Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa Load into Builder Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa Delete Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa":
          - button "Audit"
          - button "Re-price Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa": Clone & Re-price
          - button "Load into Builder Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa": Load into Builder
          - button "Delete Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa": Delete
      - row "v1.0 Post Test 78c66511-64e7-46cb-a9c5-474427ac8361 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 78c66511-64e7-46cb-a9c5-474427ac8361 Load into Builder Post Test 78c66511-64e7-46cb-a9c5-474427ac8361 Delete Post Test 78c66511-64e7-46cb-a9c5-474427ac8361":
        - cell "v1.0 Post Test 78c66511-64e7-46cb-a9c5-474427ac8361"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 78c66511-64e7-46cb-a9c5-474427ac8361 Load into Builder Post Test 78c66511-64e7-46cb-a9c5-474427ac8361 Delete Post Test 78c66511-64e7-46cb-a9c5-474427ac8361":
          - button "Audit"
          - button "Re-price Post Test 78c66511-64e7-46cb-a9c5-474427ac8361": Clone & Re-price
          - button "Load into Builder Post Test 78c66511-64e7-46cb-a9c5-474427ac8361": Load into Builder
          - button "Delete Post Test 78c66511-64e7-46cb-a9c5-474427ac8361": Delete
      - row "v1.0 Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b Dec 31, 2026 £3,105.00 Audit Re-price Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b Load into Builder Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b Delete Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b":
        - cell "v1.0 Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b Load into Builder Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b Delete Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b":
          - button "Audit"
          - button "Re-price Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b": Clone & Re-price
          - button "Load into Builder Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b": Load into Builder
          - button "Delete Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b": Delete
      - row "v1.0 Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7 Load into Builder Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7 Delete Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7":
        - cell "v1.0 Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7 Load into Builder Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7 Delete Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7":
          - button "Audit"
          - button "Re-price Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7": Clone & Re-price
          - button "Load into Builder Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7": Load into Builder
          - button "Delete Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7": Delete
      - row "v1.0 Post Test 021f0b78-7f90-4509-938f-fc781f878061 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 021f0b78-7f90-4509-938f-fc781f878061 Load into Builder Post Test 021f0b78-7f90-4509-938f-fc781f878061 Delete Post Test 021f0b78-7f90-4509-938f-fc781f878061":
        - cell "v1.0 Post Test 021f0b78-7f90-4509-938f-fc781f878061"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 021f0b78-7f90-4509-938f-fc781f878061 Load into Builder Post Test 021f0b78-7f90-4509-938f-fc781f878061 Delete Post Test 021f0b78-7f90-4509-938f-fc781f878061":
          - button "Audit"
          - button "Re-price Post Test 021f0b78-7f90-4509-938f-fc781f878061": Clone & Re-price
          - button "Load into Builder Post Test 021f0b78-7f90-4509-938f-fc781f878061": Load into Builder
          - button "Delete Post Test 021f0b78-7f90-4509-938f-fc781f878061": Delete
      - row "v1.0 Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500 Dec 31, 2026 £3,105.00 Audit Re-price Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500 Load into Builder Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500 Delete Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500":
        - cell "v1.0 Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500 Load into Builder Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500 Delete Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500":
          - button "Audit"
          - button "Re-price Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500": Clone & Re-price
          - button "Load into Builder Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500": Load into Builder
          - button "Delete Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500": Delete
      - row "v1.0 Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e Dec 31, 2026 £3,105.00 Audit Re-price Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e Load into Builder Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e Delete Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e":
        - cell "v1.0 Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e"
        - cell "Dec 31, 2026"
        - cell "£3,105.00"
        - cell "Audit Re-price Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e Load into Builder Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e Delete Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e":
          - button "Audit"
          - button "Re-price Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e": Clone & Re-price
          - button "Load into Builder Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e": Load into Builder
          - button "Delete Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e": Delete
      - row "v1.0 HMRC Public Service Beta & Live Implementation Dec 29, 2026 £0.00 Audit Re-price HMRC Public Service Beta & Live Implementation Load into Builder HMRC Public Service Beta & Live Implementation Delete HMRC Public Service Beta & Live Implementation":
        - cell "v1.0 HMRC Public Service Beta & Live Implementation"
        - cell "Dec 29, 2026"
        - cell "£0.00"
        - cell "Audit Re-price HMRC Public Service Beta & Live Implementation Load into Builder HMRC Public Service Beta & Live Implementation Delete HMRC Public Service Beta & Live Implementation":
          - button "Audit"
          - button "Re-price HMRC Public Service Beta & Live Implementation": Clone & Re-price
          - button "Load into Builder HMRC Public Service Beta & Live Implementation": Load into Builder
          - button "Delete HMRC Public Service Beta & Live Implementation": Delete
      - row "v1.0 GOV.UK Digital Service Standard Discovery & Alpha Dec 26, 2026 £0.00 Audit Re-price GOV.UK Digital Service Standard Discovery & Alpha Load into Builder GOV.UK Digital Service Standard Discovery & Alpha Delete GOV.UK Digital Service Standard Discovery & Alpha":
        - cell "v1.0 GOV.UK Digital Service Standard Discovery & Alpha"
        - cell "Dec 26, 2026"
        - cell "£0.00"
        - cell "Audit Re-price GOV.UK Digital Service Standard Discovery & Alpha Load into Builder GOV.UK Digital Service Standard Discovery & Alpha Delete GOV.UK Digital Service Standard Discovery & Alpha":
          - button "Audit"
          - button "Re-price GOV.UK Digital Service Standard Discovery & Alpha": Clone & Re-price
          - button "Load into Builder GOV.UK Digital Service Standard Discovery & Alpha": Load into Builder
          - button "Delete GOV.UK Digital Service Standard Discovery & Alpha": Delete
- contentinfo:
  - paragraph: GovTech Pricing Estimator — Internal Bid & Commercial Tooling
  - text: © 2026 GovTech Engineering
- complementary "Walkthrough Caption": "Scenario: Successful reprice"
```

# Test source

```ts
  1  | import { test, expect } from '@playwright/test';
  2  | import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';
  3  | 
  4  | test('AB-1100 Walkthrough', async ({ page }) => {
  5  |   await runDualViewportWalkthrough(page, async (vp) => {
  6  |     // 1. Successful reprice
  7  |     await showCaption(page, 'Scenario: Successful reprice', 2000);
  8  |     // Setup: Navigate to /builder, create estimate E1, then go back to /estimates and trigger re-price
  9  |     await moveAndClick(page, page.getByRole('link', { name: /builder/i }));
  10 |     await moveAndFill(page, page.getByLabel(/title/i), 'Estimate E1');
  11 |     await moveAndClick(page, page.getByRole('button', { name: /save estimate/i }).first());
  12 |     await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
  13 |     
  14 |     // Now trigger re-price
  15 |     await expect(page.getByText('Clone & Re-price').first()).toBeVisible();
  16 |     await moveAndClick(page, page.getByText('Clone & Re-price').first());
> 17 |     await expect(page.getByText(/Estimate successfully repriced/i)).toBeVisible({ timeout: 10000 });
     |                                                                     ^ Error: expect(locator).toBeVisible() failed
  18 | 
  19 |     // 2. Already on latest rate card
  20 |     await showCaption(page, 'Scenario: Already on latest', 2000);
  21 |     await moveAndClick(page, page.getByText('Clone & Re-price').first());
  22 |     await expect(page.getByText(/already on latest rate card/i)).toBeVisible({ timeout: 10000 });
  23 | 
  24 |     // 3. Forbidden (as BidViewer)
  25 |     await showCaption(page, 'Scenario: Forbidden', 2000);
  26 |     // Change persona to BidViewer
  27 |     await moveAndClick(page, page.getByRole('link', { name: /settings/i }));
  28 |     await moveAndSelect(page, page.getByLabel(/persona/i), 'BidViewer');
  29 |     await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
  30 |     await moveAndClick(page, page.getByRole('link', { name: /estimate e1/i }));
  31 |     await expect(page.getByRole('button', { name: /clone & re-price/i })).toBeHidden();
  32 |   });
  33 | });
  34 | 
```