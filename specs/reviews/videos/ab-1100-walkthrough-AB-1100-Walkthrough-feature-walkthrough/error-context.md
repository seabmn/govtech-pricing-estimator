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
Error: page.waitForResponse: Test timeout of 60000ms exceeded.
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
          - link "Saved Estimates" [active] [ref=f1e29] [cursor=pointer]:
            - /url: estimates
        - listitem [ref=f1e30]:
          - link "SFIA Rate Card" [ref=f1e31] [cursor=pointer]:
            - /url: rate-card
    - main [ref=f1e32]:
      - generic [ref=f1e34]:
        - generic [ref=f1e35]:
          - heading "Saved Estimates" [level=2] [ref=f1e36]
          - generic [ref=f1e37]:
            - button "Save Estimate" [ref=f1e38] [cursor=pointer]
            - textbox "Search saved estimates..." [ref=f1e40]
        - table [ref=f1e42]:
          - rowgroup [ref=f1e43]:
            - row [ref=f1e44]:
              - columnheader "Estimate Title" [ref=f1e45]
              - columnheader "Creation Date" [ref=f1e46]
              - columnheader "Gross Total" [ref=f1e47]
              - columnheader "Actions" [ref=f1e48]
          - rowgroup [ref=f1e49]:
            - row [ref=f1e50]:
              - cell "v1.0 Post Test 8fd595e6-4980-4d28-8874-8c08032712ca" [ref=f1e51]:
                - generic [ref=f1e52]: v1.0
                - text: Post Test 8fd595e6-4980-4d28-8874-8c08032712ca
              - cell "Dec 31, 2026" [ref=f1e53]
              - cell "£3,105.00" [ref=f1e54]
              - cell [ref=f1e55]:
                - button "Audit" [ref=f1e56] [cursor=pointer]
                - button "Re-price Post Test 8fd595e6-4980-4d28-8874-8c08032712ca" [ref=f1e57] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 8fd595e6-4980-4d28-8874-8c08032712ca" [ref=f1e58] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 8fd595e6-4980-4d28-8874-8c08032712ca" [ref=f1e59] [cursor=pointer]: Delete
            - row [ref=f1e60]:
              - cell "v1.0 Post Test a146e6f1-45e6-4ae6-a0f1-e8c9820efcc8" [ref=f1e61]:
                - generic [ref=f1e62]: v1.0
                - text: Post Test a146e6f1-45e6-4ae6-a0f1-e8c9820efcc8
              - cell "Dec 31, 2026" [ref=f1e63]
              - cell "£3,105.00" [ref=f1e64]
              - cell [ref=f1e65]:
                - button "Audit" [ref=f1e66] [cursor=pointer]
                - button "Re-price Post Test a146e6f1-45e6-4ae6-a0f1-e8c9820efcc8" [ref=f1e67] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test a146e6f1-45e6-4ae6-a0f1-e8c9820efcc8" [ref=f1e68] [cursor=pointer]: Load into Builder
                - button "Delete Post Test a146e6f1-45e6-4ae6-a0f1-e8c9820efcc8" [ref=f1e69] [cursor=pointer]: Delete
            - row [ref=f1e70]:
              - cell "v1.0 Post Test 8ce66c9f-9278-44d5-9c99-07a9cb63b897" [ref=f1e71]:
                - generic [ref=f1e72]: v1.0
                - text: Post Test 8ce66c9f-9278-44d5-9c99-07a9cb63b897
              - cell "Dec 31, 2026" [ref=f1e73]
              - cell "£3,105.00" [ref=f1e74]
              - cell [ref=f1e75]:
                - button "Audit" [ref=f1e76] [cursor=pointer]
                - button "Re-price Post Test 8ce66c9f-9278-44d5-9c99-07a9cb63b897" [ref=f1e77] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 8ce66c9f-9278-44d5-9c99-07a9cb63b897" [ref=f1e78] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 8ce66c9f-9278-44d5-9c99-07a9cb63b897" [ref=f1e79] [cursor=pointer]: Delete
            - row [ref=f1e80]:
              - cell "v1.0 Post Test ee7966dc-d8f6-4e67-8624-94c3204f52ca" [ref=f1e81]:
                - generic [ref=f1e82]: v1.0
                - text: Post Test ee7966dc-d8f6-4e67-8624-94c3204f52ca
              - cell "Dec 31, 2026" [ref=f1e83]
              - cell "£3,105.00" [ref=f1e84]
              - cell [ref=f1e85]:
                - button "Audit" [ref=f1e86] [cursor=pointer]
                - button "Re-price Post Test ee7966dc-d8f6-4e67-8624-94c3204f52ca" [ref=f1e87] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test ee7966dc-d8f6-4e67-8624-94c3204f52ca" [ref=f1e88] [cursor=pointer]: Load into Builder
                - button "Delete Post Test ee7966dc-d8f6-4e67-8624-94c3204f52ca" [ref=f1e89] [cursor=pointer]: Delete
            - row [ref=f1e90]:
              - cell "v1.0 Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e91]:
                - generic [ref=f1e92]: v1.0
                - text: Post Test 64652466-15d6-47a9-813a-5b8a710eae7e
              - cell "Dec 31, 2026" [ref=f1e93]
              - cell "£3,105.00" [ref=f1e94]
              - cell [ref=f1e95]:
                - button "Audit" [ref=f1e96] [cursor=pointer]
                - button "Re-price Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e97] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e98] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 64652466-15d6-47a9-813a-5b8a710eae7e" [ref=f1e99] [cursor=pointer]: Delete
            - row [ref=f1e100]:
              - cell "v1.0 Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e101]:
                - generic [ref=f1e102]: v1.0
                - text: Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c
              - cell "Dec 31, 2026" [ref=f1e103]
              - cell "£3,105.00" [ref=f1e104]
              - cell [ref=f1e105]:
                - button "Audit" [ref=f1e106] [cursor=pointer]
                - button "Re-price Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e107] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e108] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 7cfbd5b8-da09-4536-84bd-4029ef48ea5c" [ref=f1e109] [cursor=pointer]: Delete
            - row [ref=f1e110]:
              - cell "v1.0 Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e111]:
                - generic [ref=f1e112]: v1.0
                - text: Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e
              - cell "Dec 31, 2026" [ref=f1e113]
              - cell "£3,105.00" [ref=f1e114]
              - cell [ref=f1e115]:
                - button "Audit" [ref=f1e116] [cursor=pointer]
                - button "Re-price Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e117] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e118] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 1cf96570-8b0e-4b41-acd5-baa252ae846e" [ref=f1e119] [cursor=pointer]: Delete
            - row [ref=f1e120]:
              - cell "v1.0 Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e121]:
                - generic [ref=f1e122]: v1.0
                - text: Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e
              - cell "Dec 31, 2026" [ref=f1e123]
              - cell "£3,105.00" [ref=f1e124]
              - cell [ref=f1e125]:
                - button "Audit" [ref=f1e126] [cursor=pointer]
                - button "Re-price Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e127] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e128] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 3ad79a75-668e-4d3d-bbc0-e859a58e446e" [ref=f1e129] [cursor=pointer]: Delete
            - row [ref=f1e130]:
              - cell "v1.0 Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e131]:
                - generic [ref=f1e132]: v1.0
                - text: Post Test 661d0ee6-842b-4321-baa6-64418f7687ad
              - cell "Dec 31, 2026" [ref=f1e133]
              - cell "£3,105.00" [ref=f1e134]
              - cell [ref=f1e135]:
                - button "Audit" [ref=f1e136] [cursor=pointer]
                - button "Re-price Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e137] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e138] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 661d0ee6-842b-4321-baa6-64418f7687ad" [ref=f1e139] [cursor=pointer]: Delete
            - row [ref=f1e140]:
              - cell "v1.0 Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e141]:
                - generic [ref=f1e142]: v1.0
                - text: Post Test 101235f7-efd7-4d67-8cae-7979817d192a
              - cell "Dec 31, 2026" [ref=f1e143]
              - cell "£3,105.00" [ref=f1e144]
              - cell [ref=f1e145]:
                - button "Audit" [ref=f1e146] [cursor=pointer]
                - button "Re-price Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e147] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e148] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 101235f7-efd7-4d67-8cae-7979817d192a" [ref=f1e149] [cursor=pointer]: Delete
            - row [ref=f1e150]:
              - cell "v1.0 Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e151]:
                - generic [ref=f1e152]: v1.0
                - text: Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017
              - cell "Dec 31, 2026" [ref=f1e153]
              - cell "£3,105.00" [ref=f1e154]
              - cell [ref=f1e155]:
                - button "Audit" [ref=f1e156] [cursor=pointer]
                - button "Re-price Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e157] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e158] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 9d3ca2aa-dee2-43e4-8732-bd1b2847f017" [ref=f1e159] [cursor=pointer]: Delete
            - row [ref=f1e160]:
              - cell "v1.0 Estimate E1" [ref=f1e161]:
                - generic [ref=f1e162]: v1.0
                - text: Estimate E1
              - cell "Dec 31, 2026" [ref=f1e163]
              - cell "£0.00" [ref=f1e164]
              - cell [ref=f1e165]:
                - button "Audit" [ref=f1e166] [cursor=pointer]
                - button "Re-price Estimate E1" [ref=f1e167] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Estimate E1" [ref=f1e168] [cursor=pointer]: Load into Builder
                - button "Delete Estimate E1" [ref=f1e169] [cursor=pointer]: Delete
            - row [ref=f1e170]:
              - cell "v1.0 Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e171]:
                - generic [ref=f1e172]: v1.0
                - text: Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640
              - cell "Dec 31, 2026" [ref=f1e173]
              - cell "£3,105.00" [ref=f1e174]
              - cell [ref=f1e175]:
                - button "Audit" [ref=f1e176] [cursor=pointer]
                - button "Re-price Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e177] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e178] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 3c0c1e62-d4a1-458e-94fa-027c5c276640" [ref=f1e179] [cursor=pointer]: Delete
            - row [ref=f1e180]:
              - cell "v1.0 Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e181]:
                - generic [ref=f1e182]: v1.0
                - text: Post Test abf86a85-35d3-43de-a185-c02db278eb04
              - cell "Dec 31, 2026" [ref=f1e183]
              - cell "£3,105.00" [ref=f1e184]
              - cell [ref=f1e185]:
                - button "Audit" [ref=f1e186] [cursor=pointer]
                - button "Re-price Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e187] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e188] [cursor=pointer]: Load into Builder
                - button "Delete Post Test abf86a85-35d3-43de-a185-c02db278eb04" [ref=f1e189] [cursor=pointer]: Delete
            - row [ref=f1e190]:
              - cell "v1.0 Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e191]:
                - generic [ref=f1e192]: v1.0
                - text: Post Test a40a0113-e649-41db-88ad-cfbc16eda020
              - cell "Dec 31, 2026" [ref=f1e193]
              - cell "£3,105.00" [ref=f1e194]
              - cell [ref=f1e195]:
                - button "Audit" [ref=f1e196] [cursor=pointer]
                - button "Re-price Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e197] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e198] [cursor=pointer]: Load into Builder
                - button "Delete Post Test a40a0113-e649-41db-88ad-cfbc16eda020" [ref=f1e199] [cursor=pointer]: Delete
            - row [ref=f1e200]:
              - cell "v1.0 Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e201]:
                - generic [ref=f1e202]: v1.0
                - text: Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73
              - cell "Dec 31, 2026" [ref=f1e203]
              - cell "£3,105.00" [ref=f1e204]
              - cell [ref=f1e205]:
                - button "Audit" [ref=f1e206] [cursor=pointer]
                - button "Re-price Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e207] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e208] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 5bca486e-f793-4117-9e45-e1bb1c853b73" [ref=f1e209] [cursor=pointer]: Delete
            - row [ref=f1e210]:
              - cell "v1.0 Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e211]:
                - generic [ref=f1e212]: v1.0
                - text: Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2
              - cell "Dec 31, 2026" [ref=f1e213]
              - cell "£3,105.00" [ref=f1e214]
              - cell [ref=f1e215]:
                - button "Audit" [ref=f1e216] [cursor=pointer]
                - button "Re-price Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e217] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e218] [cursor=pointer]: Load into Builder
                - button "Delete Post Test cab4759d-3678-47d4-bd4c-d418a7b981f2" [ref=f1e219] [cursor=pointer]: Delete
            - row [ref=f1e220]:
              - cell "v1.0 Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e221]:
                - generic [ref=f1e222]: v1.0
                - text: Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface
              - cell "Dec 31, 2026" [ref=f1e223]
              - cell "£3,105.00" [ref=f1e224]
              - cell [ref=f1e225]:
                - button "Audit" [ref=f1e226] [cursor=pointer]
                - button "Re-price Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e227] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e228] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 3e529ea7-418f-4ee8-aa44-fcf1a1deface" [ref=f1e229] [cursor=pointer]: Delete
            - row [ref=f1e230]:
              - cell "v1.0 Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e231]:
                - generic [ref=f1e232]: v1.0
                - text: Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba
              - cell "Dec 31, 2026" [ref=f1e233]
              - cell "£3,105.00" [ref=f1e234]
              - cell [ref=f1e235]:
                - button "Audit" [ref=f1e236] [cursor=pointer]
                - button "Re-price Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e237] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e238] [cursor=pointer]: Load into Builder
                - button "Delete Post Test adccf089-783b-4bd5-8cb9-e0e63f1062ba" [ref=f1e239] [cursor=pointer]: Delete
            - row [ref=f1e240]:
              - cell "v1.0 Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e241]:
                - generic [ref=f1e242]: v1.0
                - text: Post Test 47680997-64d1-43aa-897a-8f2c3f58febd
              - cell "Dec 31, 2026" [ref=f1e243]
              - cell "£3,105.00" [ref=f1e244]
              - cell [ref=f1e245]:
                - button "Audit" [ref=f1e246] [cursor=pointer]
                - button "Re-price Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e247] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e248] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 47680997-64d1-43aa-897a-8f2c3f58febd" [ref=f1e249] [cursor=pointer]: Delete
            - row [ref=f1e250]:
              - cell "v1.0 Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e251]:
                - generic [ref=f1e252]: v1.0
                - text: Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842
              - cell "Dec 31, 2026" [ref=f1e253]
              - cell "£3,105.00" [ref=f1e254]
              - cell [ref=f1e255]:
                - button "Audit" [ref=f1e256] [cursor=pointer]
                - button "Re-price Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e257] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e258] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 1ba9f5f3-6743-487b-9c37-87d1a6223842" [ref=f1e259] [cursor=pointer]: Delete
            - row [ref=f1e260]:
              - cell "v1.0 Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e261]:
                - generic [ref=f1e262]: v1.0
                - text: Post Test 19375c35-8be0-489b-9e20-44f56a153f64
              - cell "Dec 31, 2026" [ref=f1e263]
              - cell "£3,105.00" [ref=f1e264]
              - cell [ref=f1e265]:
                - button "Audit" [ref=f1e266] [cursor=pointer]
                - button "Re-price Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e267] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e268] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 19375c35-8be0-489b-9e20-44f56a153f64" [ref=f1e269] [cursor=pointer]: Delete
            - row [ref=f1e270]:
              - cell "v1.0 Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e271]:
                - generic [ref=f1e272]: v1.0
                - text: Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa
              - cell "Dec 31, 2026" [ref=f1e273]
              - cell "£3,105.00" [ref=f1e274]
              - cell [ref=f1e275]:
                - button "Audit" [ref=f1e276] [cursor=pointer]
                - button "Re-price Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e277] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e278] [cursor=pointer]: Load into Builder
                - button "Delete Post Test e4cda057-1242-4d03-bfe9-e67cf48a8eaa" [ref=f1e279] [cursor=pointer]: Delete
            - row [ref=f1e280]:
              - cell "v1.0 Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e281]:
                - generic [ref=f1e282]: v1.0
                - text: Post Test 78c66511-64e7-46cb-a9c5-474427ac8361
              - cell "Dec 31, 2026" [ref=f1e283]
              - cell "£3,105.00" [ref=f1e284]
              - cell [ref=f1e285]:
                - button "Audit" [ref=f1e286] [cursor=pointer]
                - button "Re-price Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e287] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e288] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 78c66511-64e7-46cb-a9c5-474427ac8361" [ref=f1e289] [cursor=pointer]: Delete
            - row [ref=f1e290]:
              - cell "v1.0 Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e291]:
                - generic [ref=f1e292]: v1.0
                - text: Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b
              - cell "Dec 31, 2026" [ref=f1e293]
              - cell "£3,105.00" [ref=f1e294]
              - cell [ref=f1e295]:
                - button "Audit" [ref=f1e296] [cursor=pointer]
                - button "Re-price Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e297] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e298] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 927e8935-4d44-46c2-8bb7-01d239ef160b" [ref=f1e299] [cursor=pointer]: Delete
            - row [ref=f1e300]:
              - cell "v1.0 Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e301]:
                - generic [ref=f1e302]: v1.0
                - text: Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7
              - cell "Dec 31, 2026" [ref=f1e303]
              - cell "£3,105.00" [ref=f1e304]
              - cell [ref=f1e305]:
                - button "Audit" [ref=f1e306] [cursor=pointer]
                - button "Re-price Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e307] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e308] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 42878aec-6a27-421e-8f22-76c3c69be1e7" [ref=f1e309] [cursor=pointer]: Delete
            - row [ref=f1e310]:
              - cell "v1.0 Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e311]:
                - generic [ref=f1e312]: v1.0
                - text: Post Test 021f0b78-7f90-4509-938f-fc781f878061
              - cell "Dec 31, 2026" [ref=f1e313]
              - cell "£3,105.00" [ref=f1e314]
              - cell [ref=f1e315]:
                - button "Audit" [ref=f1e316] [cursor=pointer]
                - button "Re-price Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e317] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e318] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 021f0b78-7f90-4509-938f-fc781f878061" [ref=f1e319] [cursor=pointer]: Delete
            - row [ref=f1e320]:
              - cell "v1.0 Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e321]:
                - generic [ref=f1e322]: v1.0
                - text: Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500
              - cell "Dec 31, 2026" [ref=f1e323]
              - cell "£3,105.00" [ref=f1e324]
              - cell [ref=f1e325]:
                - button "Audit" [ref=f1e326] [cursor=pointer]
                - button "Re-price Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e327] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e328] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 03a1e127-d064-4ab8-b5f5-453696ed0500" [ref=f1e329] [cursor=pointer]: Delete
            - row [ref=f1e330]:
              - cell "v1.0 Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e331]:
                - generic [ref=f1e332]: v1.0
                - text: Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e
              - cell "Dec 31, 2026" [ref=f1e333]
              - cell "£3,105.00" [ref=f1e334]
              - cell [ref=f1e335]:
                - button "Audit" [ref=f1e336] [cursor=pointer]
                - button "Re-price Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e337] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e338] [cursor=pointer]: Load into Builder
                - button "Delete Post Test 2913061d-f9fc-42ad-8941-59957dc35c1e" [ref=f1e339] [cursor=pointer]: Delete
            - row [ref=f1e340]:
              - cell "v1.0 HMRC Public Service Beta & Live Implementation" [ref=f1e341]:
                - generic [ref=f1e342]: v1.0
                - text: HMRC Public Service Beta & Live Implementation
              - cell "Dec 29, 2026" [ref=f1e343]
              - cell "£0.00" [ref=f1e344]
              - cell [ref=f1e345]:
                - button "Audit" [ref=f1e346] [cursor=pointer]
                - button "Re-price HMRC Public Service Beta & Live Implementation" [ref=f1e347] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder HMRC Public Service Beta & Live Implementation" [ref=f1e348] [cursor=pointer]: Load into Builder
                - button "Delete HMRC Public Service Beta & Live Implementation" [ref=f1e349] [cursor=pointer]: Delete
            - row [ref=f1e350]:
              - cell "v1.0 GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e351]:
                - generic [ref=f1e352]: v1.0
                - text: GOV.UK Digital Service Standard Discovery & Alpha
              - cell "Dec 26, 2026" [ref=f1e353]
              - cell "£0.00" [ref=f1e354]
              - cell [ref=f1e355]:
                - button "Audit" [ref=f1e356] [cursor=pointer]
                - button "Re-price GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e357] [cursor=pointer]: Clone & Re-price
                - button "Load into Builder GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e358] [cursor=pointer]: Load into Builder
                - button "Delete GOV.UK Digital Service Standard Discovery & Alpha" [ref=f1e359] [cursor=pointer]: Delete
    - contentinfo [ref=f1e360]:
      - generic [ref=f1e361]:
        - paragraph [ref=f1e363]: GovTech Pricing Estimator — Internal Bid & Commercial Tooling
        - generic [ref=f1e364]: © 2026 GovTech Engineering
  - complementary "Walkthrough Caption": "Scenario: Successful reprice"
```

# Test source

```ts
  1  | import { test, expect } from '@playwright/test';
  2  | import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';
  3  | 
  4  | test('AB-1100 Walkthrough', async ({ page }) => {
  5  |   test.setTimeout(60000);
  6  |   await runDualViewportWalkthrough(page, async (vp) => {
  7  |     // 1. Successful reprice
  8  |     await showCaption(page, 'Scenario: Successful reprice', 2000);
  9  |     await moveAndClick(page, page.getByRole('link', { name: /builder/i }));
  10 |     await moveAndFill(page, page.getByLabel(/title/i), 'Estimate E1');
  11 |     await moveAndClick(page, page.getByRole('button', { name: /save estimate/i }).first());
  12 |     await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
  13 |     
  14 |     // Target the specific row
  15 |     const row = page.getByRole('row', { name: 'Estimate E1' });
  16 |     await expect(row.getByRole('button', { name: /re-price/i })).toBeVisible();
  17 |     
> 18 |     const repriceResponse = await page.waitForResponse(resp => resp.url().includes('reprice-latest'));
     |                                        ^ Error: page.waitForResponse: Test timeout of 60000ms exceeded.
  19 |     await moveAndClick(page, row.getByRole('button', { name: /re-price/i }));
  20 |     
  21 |     const status = repriceResponse.status();
  22 |     if (status === 200) {
  23 |         // Assertion: Check for success notification
  24 |         await expect(page.getByText('Estimate successfully repriced to latest rate card version!')).toBeVisible();
  25 |     } else if (status === 409) {
  26 |         // Assertion: Check for warning banner
  27 |         await expect(page.getByText('Estimate is already on the latest rate card version.')).toBeVisible();
  28 |     }
  29 |     await page.waitForTimeout(2000);
  30 | 
  31 |     // 2. Already on latest rate card
  32 |     await showCaption(page, 'Scenario: Already on latest', 2000);
  33 |     await moveAndClick(page, page.getByText('Clone & Re-price').first());
  34 |     // Assertion: Check for warning banner
  35 |     await expect(page.getByText('Already on latest rate card')).toBeVisible();
  36 |     await page.waitForTimeout(2000);
  37 | 
  38 |     // 3. Forbidden (as BidViewer)
  39 |     await showCaption(page, 'Scenario: Forbidden', 2000);
  40 |     await page.selectOption('#persona-select', 'BidViewer');
  41 |     await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
  42 |     await moveAndClick(page, page.getByRole('link', { name: /estimate e1/i }));
  43 |     await expect(page.getByText('Clone & Re-price')).toBeHidden();
  44 | 
  45 |     // 4. Conflict (Estimate locked)
  46 |     await showCaption(page, 'Scenario: Conflict', 2000);
  47 |     await page.selectOption('#persona-select', 'CommercialDirector');
  48 |     await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
  49 |     
  50 |     // Simulate lock - assume there is a lock button
  51 |     await moveAndClick(page, page.getByRole('button', { name: /lock/i }));
  52 |     
  53 |     // Expect 409
  54 |     const responsePromise = page.waitForResponse(resp => resp.status() === 409);
  55 |     await moveAndClick(page, page.getByText('Clone & Re-price').first());
  56 |     await responsePromise;
  57 |     await expect(page.getByText(/conflict/i)).toBeVisible();
  58 | 
  59 |   });
  60 | });
  61 | 
```