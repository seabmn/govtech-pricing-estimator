# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: ab-1100-walkthrough.spec.ts >> AB-1100 Walkthrough
- Location: e2e\ab-1100-walkthrough.spec.ts:4:1

# Error details

```
Error: expect(received).toEqual(expected) // deep equality

- Expected  -   1
+ Received  + 260

- Array []
+ Array [
+   Object {
+     "description": "Ensure that elements labelled through their content must have their visible text as part of their accessible name",
+     "help": "Elements must have their visible text as part of their accessible name",
+     "helpUrl": "https://dequeuniversity.com/rules/axe/4.14/label-content-name-mismatch?application=playwright",
+     "id": "label-content-name-mismatch",
+     "impact": "serious",
+     "nodes": Array [
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798753282899\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(1) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798753194272\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(2) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798753108950\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(3) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798753065619\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(4) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798752961555\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(5) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798752864150\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(6) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1 1798752627243\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(7) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Estimate E1\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "button[aria-label=\"Re-price Estimate E1\"]",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Post Test 4e7233e1-7b9b-4a36-88d7-c3982e651d96\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(9) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price Post Test 7a0953e2-82b4-47e3-b993-60dd204e90dc\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(10) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price HMRC Public Service Beta &amp; Live Implementation\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(11) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+       Object {
+         "all": Array [],
+         "any": Array [
+           Object {
+             "data": null,
+             "id": "label-content-name-mismatch",
+             "impact": "serious",
+             "message": "Text inside the element is not included in the accessible name",
+             "relatedNodes": Array [],
+           },
+         ],
+         "failureSummary": "Fix any of the following:
+   Text inside the element is not included in the accessible name",
+         "html": "<button _ngcontent-ng-c4264985513=\"\" class=\"govuk-button btn btn-primary btn-sm\" aria-label=\"Re-price GOV.UK Digital Service Standard Discovery &amp; Alpha\"> Clone &amp; Re-price </button>",
+         "impact": "serious",
+         "none": Array [],
+         "target": Array [
+           "tr:nth-child(12) > .actions-cell.text-right > .btn-primary.btn-sm.btn:nth-child(2)",
+         ],
+       },
+     ],
+     "tags": Array [
+       "cat.semantics",
+       "wcag21a",
+       "wcag253",
+       "EN-301-549",
+       "EN-9.2.5.3",
+       "RGAAv4",
+       "RGAA-6.1.5",
+     ],
+   },
+ ]
```

# Page snapshot

```yaml
- generic [ref=f1e1]:
  - generic [ref=f1e3]:
    - banner [ref=f1e4]:
      - generic [ref=f1e5]:
        - heading "GovTech Pricing Estimator" [level=1] [ref=f1e12]
        - generic [ref=f1e13]:
          - generic [ref=f1e14]:
            - generic [ref=f1e15]: Active User Role
            - combobox "Active User Role" [ref=f1e16]:
              - option "Bid Reviewer"
              - option "Commercial Director" [selected]
              - option "Delivery Manager"
          - generic [ref=f1e17]:
            - generic [ref=f1e18]: Select Language
            - combobox "Select Language" [ref=f1e19]:
              - option "English (en-GB)" [selected]
              - option "Cymraeg (cy-GB)"
              - option "Gàidhlig (gd-GB)"
    - region "BETA" [ref=f1e20]:
      - generic [ref=f1e21]:
        - strong [ref=f1e22]: BETA
        - generic [ref=f1e23]: This is a new service – your feedback will help us to improve it.
    - navigation "GovTech Pricing Estimator" [ref=f1e24]:
      - list [ref=f1e25]:
        - listitem [ref=f1e26]:
          - link "Estimate Builder" [ref=f1e27] [cursor=pointer]:
            - /url: builder
        - listitem [ref=f1e28]:
          - link "Saved Estimates" [ref=f1e29] [cursor=pointer]:
            - /url: estimates
        - listitem [ref=f1e30]:
          - link "SFIA Rate Card" [ref=f1e31] [cursor=pointer]:
            - /url: rate-card
    - main [ref=f1e32]:
      - alert [ref=f1e34]:
        - heading "Error" [level=2] [ref=f1e36]
        - generic [ref=f1e37]:
          - paragraph [ref=f1e38]: Bid Reviewer role does not have permission to re-price estimates.
          - button "Dismiss" [ref=f1e39] [cursor=pointer]
      - generic [ref=f1e41]:
        - generic [ref=f1e42]:
          - heading "Saved Estimates" [level=2] [ref=f1e43]
          - generic [ref=f1e44]:
            - button "Save Estimate" [ref=f1e45] [cursor=pointer]
            - textbox "Search saved estimates..." [ref=f1e47]
        - table [ref=f1e49]:
          - rowgroup [ref=f1e50]:
            - row [ref=f1e51]:
              - columnheader "Estimate Title" [ref=f1e52]
              - columnheader "Creation Date" [ref=f1e53]
              - columnheader "Gross Total" [ref=f1e54]
              - columnheader "Actions" [ref=f1e55]
          - rowgroup [ref=f1e56]:
            - row [ref=f1e57]:
              - cell "v1.0 Estimate E1 1798753282899" [ref=f1e58]:
                - generic [ref=f1e59]: v1.0
                - text: Estimate E1 1798753282899
              - cell "Dec 31, 2026" [ref=f1e60]
              - cell "£0.00" [ref=f1e61]
              - cell [ref=f1e62]:
                - button "Audit" [ref=f1e63] [cursor=pointer]
                - button "Re-price Estimate E1 1798753282899" [active] [ref=f1e64] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798753282899" [ref=f1e65] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798753282899" [ref=f1e66] [cursor=pointer]: Delete
            - row [ref=f1e67]:
              - cell "v1.0 Estimate E1 1798753194272" [ref=f1e68]:
                - generic [ref=f1e69]: v1.0
                - text: Estimate E1 1798753194272
              - cell "Dec 31, 2026" [ref=f1e70]
              - cell "£0.00" [ref=f1e71]
              - cell [ref=f1e72]:
                - button "Audit" [ref=f1e73] [cursor=pointer]
                - button "Re-price Estimate E1 1798753194272" [ref=f1e74] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798753194272" [ref=f1e75] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798753194272" [ref=f1e76] [cursor=pointer]: Delete
            - row [ref=f1e77]:
              - cell "v1.0 Estimate E1 1798753108950" [ref=f1e78]:
                - generic [ref=f1e79]: v1.0
                - text: Estimate E1 1798753108950
              - cell "Dec 31, 2026" [ref=f1e80]
              - cell "£0.00" [ref=f1e81]
              - cell [ref=f1e82]:
                - button "Audit" [ref=f1e83] [cursor=pointer]
                - button "Re-price Estimate E1 1798753108950" [ref=f1e84] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798753108950" [ref=f1e85] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798753108950" [ref=f1e86] [cursor=pointer]: Delete
            - row [ref=f1e87]:
              - cell "v1.0 Estimate E1 1798753065619" [ref=f1e88]:
                - generic [ref=f1e89]: v1.0
                - text: Estimate E1 1798753065619
              - cell "Dec 31, 2026" [ref=f1e90]
              - cell "£0.00" [ref=f1e91]
              - cell [ref=f1e92]:
                - button "Audit" [ref=f1e93] [cursor=pointer]
                - button "Re-price Estimate E1 1798753065619" [ref=f1e94] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798753065619" [ref=f1e95] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798753065619" [ref=f1e96] [cursor=pointer]: Delete
            - row [ref=f1e97]:
              - cell "v1.0 Estimate E1 1798752961555" [ref=f1e98]:
                - generic [ref=f1e99]: v1.0
                - text: Estimate E1 1798752961555
              - cell "Dec 31, 2026" [ref=f1e100]
              - cell "£0.00" [ref=f1e101]
              - cell [ref=f1e102]:
                - button "Audit" [ref=f1e103] [cursor=pointer]
                - button "Re-price Estimate E1 1798752961555" [ref=f1e104] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798752961555" [ref=f1e105] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798752961555" [ref=f1e106] [cursor=pointer]: Delete
            - row [ref=f1e107]:
              - cell "v1.0 Estimate E1 1798752864150" [ref=f1e108]:
                - generic [ref=f1e109]: v1.0
                - text: Estimate E1 1798752864150
              - cell "Dec 31, 2026" [ref=f1e110]
              - cell "£0.00" [ref=f1e111]
              - cell [ref=f1e112]:
                - button "Audit" [ref=f1e113] [cursor=pointer]
                - button "Re-price Estimate E1 1798752864150" [ref=f1e114] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798752864150" [ref=f1e115] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798752864150" [ref=f1e116] [cursor=pointer]: Delete
            - row [ref=f1e117]:
              - cell "v1.0 Estimate E1 1798752627243" [ref=f1e118]:
                - generic [ref=f1e119]: v1.0
                - text: Estimate E1 1798752627243
              - cell "Dec 31, 2026" [ref=f1e120]
              - cell "£0.00" [ref=f1e121]
              - cell [ref=f1e122]:
                - button "Audit" [ref=f1e123] [cursor=pointer]
                - button "Re-price Estimate E1 1798752627243" [ref=f1e124] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1 1798752627243" [ref=f1e125] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1 1798752627243" [ref=f1e126] [cursor=pointer]: Delete
            - row [ref=f1e127]:
              - cell "v1.0 Estimate E1" [ref=f1e128]:
                - generic [ref=f1e129]: v1.0
                - text: Estimate E1
              - cell "Dec 31, 2026" [ref=f1e130]
              - cell "£0.00" [ref=f1e131]
              - cell [ref=f1e132]:
                - button "Audit" [ref=f1e133] [cursor=pointer]
                - button "Re-price Estimate E1" [ref=f1e134] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1" [ref=f1e135] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1" [ref=f1e136] [cursor=pointer]: Delete
            - row [ref=f1e137]:
              - cell "v1.0 Post Test 4e7233e1-7b9b-4a36-88d7-c3982e651d96" [ref=f1e138]:
                - generic [ref=f1e139]: v1.0
                - text: Post Test 4e7233e1-7b9b-4a36-88d7-c3982e651d96
              - cell "Dec 31, 2026" [ref=f1e140]
              - cell "£3,105.00" [ref=f1e141]
              - cell [ref=f1e142]:
                - button "Audit" [ref=f1e143] [cursor=pointer]
                - button "Re-price Post Test 4e7233e1-7b9b-4a36-88d7-c3982e651d96" [ref=f1e144] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 4e7233e1-7b9b-4a36-88d7-c3982e651d96" [ref=f1e145] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 4e7233e1-7b9b-4a36-88d7-c3982e651d96" [ref=f1e146] [cursor=pointer]: Delete
            - row [ref=f1e147]:
              - cell "v1.0 Post Test 7a0953e2-82b4-47e3-b993-60dd204e90dc" [ref=f1e148]:
                - generic [ref=f1e149]: v1.0
                - text: Post Test 7a0953e2-82b4-47e3-b993-60dd204e90dc
              - cell "Dec 31, 2026" [ref=f1e150]
              - cell "£3,105.00" [ref=f1e151]
              - cell [ref=f1e152]:
                - button "Audit" [ref=f1e153] [cursor=pointer]
                - button "Re-price Post Test 7a0953e2-82b4-47e3-b993-60dd204e90dc" [ref=f1e154] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 7a0953e2-82b4-47e3-b993-60dd204e90dc" [ref=f1e155] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 7a0953e2-82b4-47e3-b993-60dd204e90dc" [ref=f1e156] [cursor=pointer]: Delete
            - row [ref=f1e157]:
              - cell "v1.0 HMRC Public Service Beta & Live Implementation" [ref=f1e158]:
                - generic [ref=f1e159]: v1.0
                - text: HMRC Public Service Beta & Live Implementation
              - cell "Dec 29, 2026" [ref=f1e160]
              - cell "£0.00" [ref=f1e161]
              - cell [ref=f1e162]:
                - button "Audit" [ref=f1e163] [cursor=pointer]
                - button "Re-price HMRC Public Service Beta & Live Implementation" [ref=f1e164] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder HMRC Public Service Beta & Live Implementation" [ref=f1e165] [cursor=pointer]: Load into Builder
                - button "Delete HMRC Public Service Beta & Live Implementation" [ref=f1e166] [cursor=pointer]: Delete
            - row [ref=f1e167]:
              - cell "v1.0 GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e168]:
                - generic [ref=f1e169]: v1.0
                - text: GOV.UK Digital Service Standard Discovery & Alpha
              - cell "Dec 26, 2026" [ref=f1e170]
              - cell "£0.00" [ref=f1e171]
              - cell [ref=f1e172]:
                - button "Audit" [ref=f1e173] [cursor=pointer]
                - button "Re-price GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e174] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e175] [cursor=pointer]: Load into Builder
                - button "Delete GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e176] [cursor=pointer]: Delete
    - contentinfo [ref=f1e177]:
      - generic [ref=f1e178]:
        - paragraph [ref=f1e180]: GovTech Pricing Estimator — Internal Bid & Commercial Tooling
        - generic [ref=f1e181]: © 2026 GovTech Engineering
  - complementary "Walkthrough Caption": "Scenario 2: BidViewer role restricted from re-pricing"
```

# Test source

```ts
  28  |       cap.style.cssText =
  29  |         'position:fixed;top:50%;left:50%;transform:translate(-50%,-50%);' +
  30  |         'background:#ffdd00;color:#0b0c0c;padding:20px 32px;border:4px solid #0b0c0c;' +
  31  |         'border-radius:8px;font:700 21px/1.45 "Inter","Segoe UI",sans-serif;' +
  32  |         'z-index:100001;max-width:82%;text-align:center;opacity:0;pointer-events:none;' +
  33  |         'box-shadow:0 12px 32px rgba(0,0,0,0.55);transition:opacity 0.35s ease;';
  34  |       document.body.appendChild(cap);
  35  |     }
  36  |   });
  37  | }
  38  | 
  39  | export async function showCaption(page: Page, text: string, readMs = 2400) {
  40  |   await ensureOverlay(page);
  41  |   await page.evaluate((msg) => {
  42  |     const bg = document.querySelector('[data-testid="e2e-backdrop"]') as HTMLElement;
  43  |     const cap = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
  44  |     if (cap) {
  45  |       cap.textContent = msg;
  46  |       cap.style.opacity = '1';
  47  |     }
  48  |     if (bg) bg.style.opacity = '1';
  49  |   }, text);
  50  |   await page.waitForTimeout(readMs);
  51  |   await page.evaluate(() => {
  52  |     const bg = document.querySelector('[data-testid="e2e-backdrop"]') as HTMLElement;
  53  |     const cap = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
  54  |     if (bg) bg.style.opacity = '0';
  55  |     if (cap) cap.style.opacity = '0';
  56  |   });
  57  |   await page.waitForTimeout(400);
  58  | }
  59  | 
  60  | async function glideCursorTo(page: Page, locator: Locator) {
  61  |   await ensureOverlay(page);
  62  |   await locator.scrollIntoViewIfNeeded();
  63  |   const box = await locator.boundingBox();
  64  |   if (box) {
  65  |     const x = Math.round(box.x + box.width / 2);
  66  |     const y = Math.round(box.y + box.height / 2);
  67  |     await page.evaluate(({ cx, cy }) => {
  68  |       const cur = document.querySelector('[data-testid="e2e-cursor"]') as HTMLElement;
  69  |       if (cur) {
  70  |         cur.style.left = `${cx}px`;
  71  |         cur.style.top = `${cy}px`;
  72  |         cur.style.transform = 'translate(-50%,-50%) scale(1.4)';
  73  |         setTimeout(() => { cur.style.transform = 'translate(-50%,-50%) scale(1)'; }, 220);
  74  |       }
  75  |     }, { cx: x, cy: y });
  76  |     await page.waitForTimeout(450);
  77  |   }
  78  | }
  79  | 
  80  | export async function moveAndClick(page: Page, locator: Locator, caption?: string) {
  81  |   if (caption) await showCaption(page, caption, 2200);
  82  |   await glideCursorTo(page, locator);
  83  |   await locator.click();
  84  |   await page.waitForTimeout(700);
  85  | }
  86  | 
  87  | export async function moveAndFill(page: Page, locator: Locator, value: string, caption?: string) {
  88  |   if (caption) await showCaption(page, caption, 2200);
  89  |   await glideCursorTo(page, locator);
  90  |   await locator.fill(value);
  91  |   await page.waitForTimeout(600);
  92  | }
  93  | 
  94  | export async function moveAndSelect(page: Page, locator: Locator, value: string, caption?: string) {
  95  |   if (caption) await showCaption(page, caption, 2200);
  96  |   await glideCursorTo(page, locator);
  97  |   await locator.selectOption(value);
  98  |   await page.waitForTimeout(700);
  99  | }
  100 | 
  101 | export async function runDualViewportWalkthrough(
  102 |   page: Page,
  103 |   journey: (viewportLabel: 'Desktop 1280x800' | 'Mobile 375x812') => Promise<void>
  104 | ) {
  105 |   for (const vp of [
  106 |     { label: 'Desktop 1280x800' as const, width: 1280, height: 800 },
  107 |     { label: 'Mobile 375x812' as const, width: 375, height: 812 }
  108 |   ]) {
  109 |     await page.setViewportSize({ width: vp.width, height: vp.height });
  110 |     await page.goto('/');
  111 |     await page.evaluate(() => {
  112 |       localStorage.clear();
  113 |       localStorage.setItem('govtech_locale', 'en-GB');
  114 |       localStorage.setItem('govtech_active_persona', 'CommercialDirector');
  115 |     });
  116 |     await page.reload();
  117 |     await showCaption(page, `Walkthrough Pass — ${vp.label}`, 2400);
  118 |     await journey(vp.label);
  119 |     await page.waitForTimeout(1200);
  120 | 
  121 |     const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
  122 |     expect(overflow).toBe(false);
  123 |     const axe = await new AxeBuilder({ page })
  124 |       .exclude('[data-testid="e2e-caption"]')
  125 |       .exclude('[data-testid="e2e-cursor"]')
  126 |       .exclude('[data-testid="e2e-backdrop"]')
  127 |       .analyze();
> 128 |     expect(axe.violations).toEqual([]);
      |                            ^ Error: expect(received).toEqual(expected) // deep equality
  129 |   }
  130 | }
  131 | 
```