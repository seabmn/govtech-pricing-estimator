# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: ab-1100-walkthrough.spec.ts >> AB-1100 Walkthrough
- Location: e2e\ab-1100-walkthrough.spec.ts:4:1

# Error details

```
Test timeout of 60000ms exceeded.
```

```
Error: locator.scrollIntoViewIfNeeded: Test timeout of 60000ms exceeded.
Call log:
  - waiting for getByRole('link', { name: /estimate e1/i })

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
              - option "Bid Reviewer" [selected]
              - option "Commercial Director"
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
          - link "Saved Estimates" [active] [ref=f1e29] [cursor=pointer]:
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
          - textbox "Search saved estimates..." [ref=f1e46]
        - table [ref=f1e48]:
          - rowgroup [ref=f1e49]:
            - row [ref=f1e50]:
              - columnheader "Estimate Title" [ref=f1e51]
              - columnheader "Creation Date" [ref=f1e52]
              - columnheader "Gross Total" [ref=f1e53]
              - columnheader "Actions" [ref=f1e54]
          - rowgroup [ref=f1e55]:
            - row [ref=f1e56]:
              - cell "v1.0 Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e57]:
                - generic [ref=f1e58]: v1.0
                - text: Post Test 64652466-15d6-47a9-813a-5b8a710eae7e
              - cell "Dec 31, 2026" [ref=f1e59]
              - cell "£3,105.00" [ref=f1e60]
              - cell [ref=f1e61]:
                - button "Audit" [ref=f1e62] [cursor=pointer]
                - button "Re-price Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e63] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e64] [cursor=pointer]: Load into Builder
            - row [ref=f1e65]:
              - cell "v1.0 Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e66]:
                - generic [ref=f1e67]: v1.0
                - text: Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c
              - cell "Dec 31, 2026" [ref=f1e68]
              - cell "£3,105.00" [ref=f1e69]
              - cell [ref=f1e70]:
                - button "Audit" [ref=f1e71] [cursor=pointer]
                - button "Re-price Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e72] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e73] [cursor=pointer]: Load into Builder
            - row [ref=f1e74]:
              - cell "v1.0 Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e75]:
                - generic [ref=f1e76]: v1.0
                - text: Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e
              - cell "Dec 31, 2026" [ref=f1e77]
              - cell "£3,105.00" [ref=f1e78]
              - cell [ref=f1e79]:
                - button "Audit" [ref=f1e80] [cursor=pointer]
                - button "Re-price Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e81] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e82] [cursor=pointer]: Load into Builder
            - row [ref=f1e83]:
              - cell "v1.0 Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e84]:
                - generic [ref=f1e85]: v1.0
                - text: Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e
              - cell "Dec 31, 2026" [ref=f1e86]
              - cell "£3,105.00" [ref=f1e87]
              - cell [ref=f1e88]:
                - button "Audit" [ref=f1e89] [cursor=pointer]
                - button "Re-price Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e90] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e91] [cursor=pointer]: Load into Builder
            - row [ref=f1e92]:
              - cell "v1.0 Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e93]:
                - generic [ref=f1e94]: v1.0
                - text: Post Test 661d0ee6-842b-4321-baa6-64418f7687ad
              - cell "Dec 31, 2026" [ref=f1e95]
              - cell "£3,105.00" [ref=f1e96]
              - cell [ref=f1e97]:
                - button "Audit" [ref=f1e98] [cursor=pointer]
                - button "Re-price Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e99] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e100] [cursor=pointer]: Load into Builder
            - row [ref=f1e101]:
              - cell "v1.0 Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e102]:
                - generic [ref=f1e103]: v1.0
                - text: Post Test 101235f7-efd7-4d67-8cae-7979817d192a
              - cell "Dec 31, 2026" [ref=f1e104]
              - cell "£3,105.00" [ref=f1e105]
              - cell [ref=f1e106]:
                - button "Audit" [ref=f1e107] [cursor=pointer]
                - button "Re-price Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e108] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e109] [cursor=pointer]: Load into Builder
            - row [ref=f1e110]:
              - cell "v1.0 Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e111]:
                - generic [ref=f1e112]: v1.0
                - text: Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017
              - cell "Dec 31, 2026" [ref=f1e113]
              - cell "£3,105.00" [ref=f1e114]
              - cell [ref=f1e115]:
                - button "Audit" [ref=f1e116] [cursor=pointer]
                - button "Re-price Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e117] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e118] [cursor=pointer]: Load into Builder
            - row [ref=f1e119]:
              - cell "v1.0 Estimate E1" [ref=f1e120]:
                - generic [ref=f1e121]: v1.0
                - text: Estimate E1
              - cell "Dec 31, 2026" [ref=f1e122]
              - cell "£0.00" [ref=f1e123]
              - cell [ref=f1e124]:
                - button "Audit" [ref=f1e125] [cursor=pointer]
                - button "Re-price Estimate E1" [ref=f1e126] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1" [ref=f1e127] [cursor=pointer]: Load into Builder
            - row [ref=f1e128]:
              - cell "v1.0 Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e129]:
                - generic [ref=f1e130]: v1.0
                - text: Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640
              - cell "Dec 31, 2026" [ref=f1e131]
              - cell "£3,105.00" [ref=f1e132]
              - cell [ref=f1e133]:
                - button "Audit" [ref=f1e134] [cursor=pointer]
                - button "Re-price Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e135] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e136] [cursor=pointer]: Load into Builder
            - row [ref=f1e137]:
              - cell "v1.0 Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e138]:
                - generic [ref=f1e139]: v1.0
                - text: Post Test abf86a85-35d3-43de-a185-c02db278eb04
              - cell "Dec 31, 2026" [ref=f1e140]
              - cell "£3,105.00" [ref=f1e141]
              - cell [ref=f1e142]:
                - button "Audit" [ref=f1e143] [cursor=pointer]
                - button "Re-price Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e144] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e145] [cursor=pointer]: Load into Builder
            - row [ref=f1e146]:
              - cell "v1.0 Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e147]:
                - generic [ref=f1e148]: v1.0
                - text: Post Test a40a0113-e649-41db-88ad-cfbc16eda020
              - cell "Dec 31, 2026" [ref=f1e149]
              - cell "£3,105.00" [ref=f1e150]
              - cell [ref=f1e151]:
                - button "Audit" [ref=f1e152] [cursor=pointer]
                - button "Re-price Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e153] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e154] [cursor=pointer]: Load into Builder
            - row [ref=f1e155]:
              - cell "v1.0 Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e156]:
                - generic [ref=f1e157]: v1.0
                - text: Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73
              - cell "Dec 31, 2026" [ref=f1e158]
              - cell "£3,105.00" [ref=f1e159]
              - cell [ref=f1e160]:
                - button "Audit" [ref=f1e161] [cursor=pointer]
                - button "Re-price Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e162] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e163] [cursor=pointer]: Load into Builder
            - row [ref=f1e164]:
              - cell "v1.0 Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e165]:
                - generic [ref=f1e166]: v1.0
                - text: Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2
              - cell "Dec 31, 2026" [ref=f1e167]
              - cell "£3,105.00" [ref=f1e168]
              - cell [ref=f1e169]:
                - button "Audit" [ref=f1e170] [cursor=pointer]
                - button "Re-price Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e171] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e172] [cursor=pointer]: Load into Builder
            - row [ref=f1e173]:
              - cell "v1.0 Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e174]:
                - generic [ref=f1e175]: v1.0
                - text: Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface
              - cell "Dec 31, 2026" [ref=f1e176]
              - cell "£3,105.00" [ref=f1e177]
              - cell [ref=f1e178]:
                - button "Audit" [ref=f1e179] [cursor=pointer]
                - button "Re-price Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e180] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e181] [cursor=pointer]: Load into Builder
            - row [ref=f1e182]:
              - cell "v1.0 Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e183]:
                - generic [ref=f1e184]: v1.0
                - text: Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba
              - cell "Dec 31, 2026" [ref=f1e185]
              - cell "£3,105.00" [ref=f1e186]
              - cell [ref=f1e187]:
                - button "Audit" [ref=f1e188] [cursor=pointer]
                - button "Re-price Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e189] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e190] [cursor=pointer]: Load into Builder
            - row [ref=f1e191]:
              - cell "v1.0 Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e192]:
                - generic [ref=f1e193]: v1.0
                - text: Post Test 47680997-64d1-43aa-897a-8f2c3f58febd
              - cell "Dec 31, 2026" [ref=f1e194]
              - cell "£3,105.00" [ref=f1e195]
              - cell [ref=f1e196]:
                - button "Audit" [ref=f1e197] [cursor=pointer]
                - button "Re-price Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e198] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e199] [cursor=pointer]: Load into Builder
            - row [ref=f1e200]:
              - cell "v1.0 Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e201]:
                - generic [ref=f1e202]: v1.0
                - text: Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842
              - cell "Dec 31, 2026" [ref=f1e203]
              - cell "£3,105.00" [ref=f1e204]
              - cell [ref=f1e205]:
                - button "Audit" [ref=f1e206] [cursor=pointer]
                - button "Re-price Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e207] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e208] [cursor=pointer]: Load into Builder
            - row [ref=f1e209]:
              - cell "v1.0 Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e210]:
                - generic [ref=f1e211]: v1.0
                - text: Post Test 19375c35-8be0-489b-9e20-44f56a153f64
              - cell "Dec 31, 2026" [ref=f1e212]
              - cell "£3,105.00" [ref=f1e213]
              - cell [ref=f1e214]:
                - button "Audit" [ref=f1e215] [cursor=pointer]
                - button "Re-price Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e216] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e217] [cursor=pointer]: Load into Builder
            - row [ref=f1e218]:
              - cell "v1.0 Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e219]:
                - generic [ref=f1e220]: v1.0
                - text: Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa
              - cell "Dec 31, 2026" [ref=f1e221]
              - cell "£3,105.00" [ref=f1e222]
              - cell [ref=f1e223]:
                - button "Audit" [ref=f1e224] [cursor=pointer]
                - button "Re-price Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e225] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e226] [cursor=pointer]: Load into Builder
            - row [ref=f1e227]:
              - cell "v1.0 Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e228]:
                - generic [ref=f1e229]: v1.0
                - text: Post Test 78c66511-64e7-46cb-a9c5-474427ac8361
              - cell "Dec 31, 2026" [ref=f1e230]
              - cell "£3,105.00" [ref=f1e231]
              - cell [ref=f1e232]:
                - button "Audit" [ref=f1e233] [cursor=pointer]
                - button "Re-price Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e234] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e235] [cursor=pointer]: Load into Builder
            - row [ref=f1e236]:
              - cell "v1.0 Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e237]:
                - generic [ref=f1e238]: v1.0
                - text: Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b
              - cell "Dec 31, 2026" [ref=f1e239]
              - cell "£3,105.00" [ref=f1e240]
              - cell [ref=f1e241]:
                - button "Audit" [ref=f1e242] [cursor=pointer]
                - button "Re-price Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e243] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e244] [cursor=pointer]: Load into Builder
            - row [ref=f1e245]:
              - cell "v1.0 Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e246]:
                - generic [ref=f1e247]: v1.0
                - text: Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7
              - cell "Dec 31, 2026" [ref=f1e248]
              - cell "£3,105.00" [ref=f1e249]
              - cell [ref=f1e250]:
                - button "Audit" [ref=f1e251] [cursor=pointer]
                - button "Re-price Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e252] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e253] [cursor=pointer]: Load into Builder
            - row [ref=f1e254]:
              - cell "v1.0 Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e255]:
                - generic [ref=f1e256]: v1.0
                - text: Post Test 021f0b78-7f90-4509-938f-fc781f878061
              - cell "Dec 31, 2026" [ref=f1e257]
              - cell "£3,105.00" [ref=f1e258]
              - cell [ref=f1e259]:
                - button "Audit" [ref=f1e260] [cursor=pointer]
                - button "Re-price Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e261] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e262] [cursor=pointer]: Load into Builder
            - row [ref=f1e263]:
              - cell "v1.0 Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e264]:
                - generic [ref=f1e265]: v1.0
                - text: Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500
              - cell "Dec 31, 2026" [ref=f1e266]
              - cell "£3,105.00" [ref=f1e267]
              - cell [ref=f1e268]:
                - button "Audit" [ref=f1e269] [cursor=pointer]
                - button "Re-price Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e270] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e271] [cursor=pointer]: Load into Builder
            - row [ref=f1e272]:
              - cell "v1.0 Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e273]:
                - generic [ref=f1e274]: v1.0
                - text: Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e
              - cell "Dec 31, 2026" [ref=f1e275]
              - cell "£3,105.00" [ref=f1e276]
              - cell [ref=f1e277]:
                - button "Audit" [ref=f1e278] [cursor=pointer]
                - button "Re-price Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e279] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e280] [cursor=pointer]: Load into Builder
            - row [ref=f1e281]:
              - cell "v1.0 HMRC Public Service Beta & Live Implementation" [ref=f1e282]:
                - generic [ref=f1e283]: v1.0
                - text: HMRC Public Service Beta & Live Implementation
              - cell "Dec 29, 2026" [ref=f1e284]
              - cell "£0.00" [ref=f1e285]
              - cell [ref=f1e286]:
                - button "Audit" [ref=f1e287] [cursor=pointer]
                - button "Re-price HMRC Public Service Beta & Live Implementation" [ref=f1e288] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder HMRC Public Service Beta & Live Implementation" [ref=f1e289] [cursor=pointer]: Load into Builder
            - row [ref=f1e290]:
              - cell "v1.0 GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e291]:
                - generic [ref=f1e292]: v1.0
                - text: GOV.UK Digital Service Standard Discovery & Alpha
              - cell "Dec 26, 2026" [ref=f1e293]
              - cell "£0.00" [ref=f1e294]
              - cell [ref=f1e295]:
                - button "Audit" [ref=f1e296] [cursor=pointer]
                - button "Re-price GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e297] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e298] [cursor=pointer]: Load into Builder
    - contentinfo [ref=f1e299]:
      - generic [ref=f1e300]:
        - paragraph [ref=f1e302]: GovTech Pricing Estimator — Internal Bid & Commercial Tooling
        - generic [ref=f1e303]: © 2026 GovTech Engineering
  - complementary "Walkthrough Caption": "Scenario: Forbidden"
```

# Test source

```ts
  1   | ﻿import { Page, Locator, expect } from '@playwright/test';
  2   | import AxeBuilder from '@axe-core/playwright';
  3   | 
  4   | export async function ensureOverlay(page: Page) {
  5   |   await page.evaluate(() => {
  6   |     if (!document.querySelector('[data-testid="e2e-cursor"]')) {
  7   |       const cur = document.createElement('div');
  8   |       cur.setAttribute('data-testid', 'e2e-cursor');
  9   |       cur.style.cssText =
  10  |         'position:fixed;top:40px;left:40px;width:24px;height:24px;border-radius:50%;' +
  11  |         'background:#ffdd00;border:3px solid #d4351c;box-shadow:0 3px 10px rgba(0,0,0,0.5);' +
  12  |         'pointer-events:none;z-index:100002;transform:translate(-50%,-50%);' +
  13  |         'transition:top 0.38s cubic-bezier(0.22,1,0.36,1),left 0.38s cubic-bezier(0.22,1,0.36,1),transform 0.15s ease;';
  14  |       document.body.appendChild(cur);
  15  |     }
  16  |     if (!document.querySelector('[data-testid="e2e-backdrop"]')) {
  17  |       const bg = document.createElement('div');
  18  |       bg.setAttribute('data-testid', 'e2e-backdrop');
  19  |       bg.style.cssText =
  20  |         'position:fixed;inset:0;background:rgba(11,12,12,0.72);backdrop-filter:blur(2px);' +
  21  |         'opacity:0;pointer-events:none;z-index:100000;transition:opacity 0.35s ease;';
  22  |       document.body.appendChild(bg);
  23  |     }
  24  |     if (!document.querySelector('[data-testid="e2e-caption"]')) {
  25  |       const cap = document.createElement('aside');
  26  |       cap.setAttribute('data-testid', 'e2e-caption');
  27  |       cap.setAttribute('aria-label', 'Walkthrough Caption');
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
> 62  |   await locator.scrollIntoViewIfNeeded();
      |                 ^ Error: locator.scrollIntoViewIfNeeded: Test timeout of 60000ms exceeded.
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
  128 |     expect(axe.violations).toEqual([]);
  129 |   }
  130 | }
  131 | 
```