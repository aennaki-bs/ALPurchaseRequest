# Multi-PR Report: Step-by-Step Guide in Report Builder

This guide explains how to configure the Purchase Request report so that selecting multiple records from the list prints each one on its own page — all in a single PDF/print job — using the SQL Server Report Builder GUI instead of editing the RDLC XML directly.

---

## Context: What Was Changed

The original report had:
- Flat body items (textboxes for Requester, Company, Status) positioned absolutely
- A separate `LinesTable` Tablix for the line items

This structure only works for a single PR because those flat body items always show the first record's values. To support multi-PR printing with per-PR page breaks, everything must be wrapped inside a single Tablix that groups by `No.` and inserts a page break between each group.

---

## Prerequisites

- SQL Server Report Builder installed (version 15.x)
- The file `src/Reports/Layouts/PurchaseRequest.rdlc` opened in Report Builder
  - To open `.rdlc` files: in the Open dialog, type `*.*` in the file name box to show all file types

---

## Overview of the Target Structure

```
DocumentTablix (outer Tablix, full width 18cm)
│
├── Outer Row Group: PR_Group  ← groups by No., page break between instances
│   ├── Group Header Row 1:  [invisible PR No. reference + top separator border]
│   ├── Group Header Row 2:  [REQUESTER label] | [DESTINATION label]
│   ├── Group Header Row 3:  [Requester ID]    | [Company Name]
│   ├── Group Header Row 4:  [Request Date]    | [Company Address]
│   ├── Group Header Row 5:  [empty]           | [Company City]
│   ├── Group Header Row 6:  [Status: ...]     | [Approved By: ...]
│   ├── Group Header Row 7:  [empty]           | [Approval Date / Rejection Reason]
│   ├── Group Header Row 8:  [bottom separator border]
│   ├── Group Header Row 9:  [No.][Description][Qty][Unit Cost][Amount]  ← column headers
│   │
│   ├── Detail Row:          [line data per PRLine]
│   └── Footer Row:          [empty x3][Total Amount label][Total Amount value]
```

---

## Step 1 — Delete the Existing Flat Body Items

1. Click the **Design** tab in Report Builder to enter design mode.
2. Click on each of the following items in the report body and press **Delete**:
   - The top separator line (`Sep1`)
   - The `REQUESTER` label textbox
   - The `RequesterID` value textbox
   - The `RequestDate` value textbox
   - The `DESTINATION` label textbox
   - The `CompanyName`, `CompanyAddress`, `CompanyCity` value textboxes
   - The middle separator line (`Sep2`)
   - The `ApprovalBlock` rectangle (status bar)
   - The bottom separator line (`Sep3`)
   - The existing `LinesTable` Tablix (the lines grid)

   > **Tip:** Click on an item, hold Ctrl and click others to select multiple items, then press Delete.

3. The body should now be completely empty.

---

## Step 2 — Insert a New Tablix

1. On the **Insert** menu, click **Table** → **Insert Table**.
2. Draw the Tablix across the full body width (from left edge to right edge — 18 cm).
3. By default, Report Builder creates a Tablix with 3 columns and a header row + detail row. You will reshape this in the next steps.

---

## Step 3 — Set Up 5 Columns

The Tablix needs 5 columns matching the lines grid:

| Column | Width |
|--------|-------|
| Item No. | 3 cm |
| Description | 7.5 cm |
| Qty | 2 cm |
| Unit Cost | 2.5 cm |
| Amount | 3 cm |

1. Right-click the leftmost column header → **Insert Column** → **Right** (repeat until you have 5 columns).
2. To set column widths: click a column header to select the column, then in the **Properties** panel set `Width` to the values above. Or drag the column borders to approximate widths.

---

## Step 4 — Add the Outer Row Group on No.

This is the key step — it creates one section per PR with a page break between sections.

1. **Add a parent group on the detail row:**
   - Right-click on the detail row's row handle (the grey square on the far left of the row, in the Row Groups panel at the bottom) → **Add Group** → **Parent Group**.
   - In the **Tablix Group** dialog:
     - **Group by:** select `[No_]` from the dropdown (this is the PRHeader No. field).
     - Uncheck **Add group header** and **Add group footer** (you will add rows manually).
     - Click **OK**.

   > After this step, you will see a new outer grouping level in the Row Groups panel at the bottom of the screen.

2. **Set the page break on the group:**
   - Right-click the outer group name (e.g., `Group1` or `PR_Group`) in the **Row Groups** panel → **Group Properties**.
   - Go to the **Page Breaks** tab.
   - Check **Between each instance of a group**.
   - Click **OK**.

3. **Rename the group** (optional but recommended):
   - Right-click the group → **Group Properties** → **General** tab → Name: `PR_Group`.

---

## Step 5 — Add Group Header Rows (PR Info Section)

You need 9 group header rows above the detail row. Each one will hold part of the PR header info.

**To add a group header row above the detail row:**
- Right-click the detail row handle in the Row Groups panel → **Insert Row** → **Group Header** (or **Above — Inside Group**).
- Repeat until you have 9 static rows above the detail row inside the PR_Group.

Label the rows (for your reference):

| Row | Height | Content |
|-----|--------|---------|
| H1 | 0.3 cm | Invisible PR No. + top Navy separator (bottom border) |
| H2 | 0.4 cm | "REQUESTER" label \| "DESTINATION" label |
| H3 | 0.5 cm | Requester ID value \| Company Name value |
| H4 | 0.5 cm | Request Date value \| Company Address value |
| H5 | 0.5 cm | (empty) \| Company City value |
| H6 | 0.5 cm | Status bar — Status+StatusText \| Approved By |
| H7 | 0.5 cm | Status bar — (empty) \| Approval Date or Rejection Reason |
| H8 | 0.15 cm | Bottom separator (bottom border Navy) |
| H9 | 0.6 cm | Column headers: No. / Description / Qty / Unit Cost / Amount |

To set row height: click the row, then in the Properties panel set `Height`.

---

## Step 6 — Merge Cells in Header Rows

Rows H1 and H8 span the full width (all 5 columns). Rows H2–H7 split into a left section (columns 1–2) and right section (columns 3–5).

**To merge cells:**
1. Click the first cell you want to merge, then Shift+click the last cell in the range.
2. Right-click the selection → **Merge Cells**.

Apply these merges:
- **H1:** merge all 5 cells → full width
- **H2:** merge cells 1–2 (left) AND merge cells 3–5 (right) → two sections
- **H3:** same as H2
- **H4:** same as H2
- **H5:** same as H2
- **H6:** same as H2
- **H7:** same as H2
- **H8:** merge all 5 cells → full width
- **H9:** no merge (5 individual cells — column headers)

---

## Step 7 — Fill in Cell Content

Click each cell and enter expressions or static text. Use the **fx** button to open the expression editor.

### H1 — PR No. reference (invisible) + separator
- Full-width cell content: type `=First(Fields!No_.Value)` in the expression editor.
- Set font color to **White** (so it's invisible but still renders for ReportItems! reference).
- Cell name: set to `PRNoRef` via Properties panel → Name field.
- **Bottom border:** Right-click cell → Textbox Properties → Border → Bottom: Color=Navy, Width=2pt, Style=Solid.

### H2 — Labels
- Left cell (cols 1–2): type `REQUESTER`
  - Font: 7pt, Bold, Color=Gray
- Right cell (cols 3–5): type `DESTINATION`
  - Font: 7pt, Bold, Color=Gray

### H3 — Values
- Left cell: `=First(Fields!RequesterID.Value)` — 9pt
- Right cell: `=First(Fields!CompanyName.Value)` — 9pt, Bold

### H4 — Values
- Left cell: `=Format(First(Fields!RequestDate.Value), "dd/MM/yyyy")` — 9pt, Color=Gray
- Right cell: `=First(Fields!CompanyAddress.Value)` — 9pt

### H5 — Values
- Left cell: (leave empty)
- Right cell: `=First(Fields!CompanyCity.Value)` — 9pt

### H6 — Status bar row 1
- Left cell (cols 1–2): two text runs in one textbox:
  - Static run: `Status: ` — 8pt, Bold, Gray
  - Dynamic run: `=First(Fields!StatusText.Value)` — 9pt, Bold
  - Background color: AliceBlue
- Right cell (cols 3–5):
  - Expression: `=IIF(First(Fields!StatusText.Value) = "Draft" Or First(Fields!StatusText.Value) = "Submitted", "", "Approved By: ") & IIF(First(Fields!StatusText.Value) = "Draft" Or First(Fields!StatusText.Value) = "Submitted", "", First(Fields!ApprovedBy.Value))`
  - Background color: AliceBlue

### H7 — Status bar row 2
- Left cell: empty, background AliceBlue
- Right cell:
  - Expression: `=IIF(First(Fields!StatusText.Value) = "Draft" Or First(Fields!StatusText.Value) = "Submitted", "", IIF(First(Fields!StatusText.Value) = "Rejected", "Rejection Reason: " & First(Fields!RejectionReason.Value), IIF(Year(First(Fields!ApprovalDate.Value)) <= 1, "", "Approval Date: " & Format(First(Fields!ApprovalDate.Value), "dd/MM/yyyy"))))`
  - Background color: AliceBlue

### H8 — Separator
- Full-width cell: leave empty
- **Bottom border:** Color=Navy, Width=2pt, Style=Solid

### H9 — Column headers
- Cell 1: `No.` — 8pt, Bold — Background: LightSteelBlue
- Cell 2: `Description` — 8pt, Bold — Background: LightSteelBlue
- Cell 3: `Qty` — 8pt, Bold, Right-aligned — Background: LightSteelBlue
- Cell 4: `Unit Cost` — 8pt, Bold, Right-aligned — Background: LightSteelBlue
- Cell 5: `Amount` — 8pt, Bold, Right-aligned — Background: LightSteelBlue

---

## Step 8 — Fill in the Detail Row

Click each cell of the detail row (the one with `(Group1)` or `Details` in the Row Groups panel):

| Cell | Expression | Format | Alignment |
|------|-----------|--------|-----------|
| 1 | `=Fields!ItemNo_.Value` | — | Left |
| 2 | `=Fields!LineDescription.Value` | — | Left |
| 3 | `=Fields!Quantity.Value` | `#,##0.##` | Right |
| 4 | `=Fields!UnitCost.Value` | `#,##0.00` | Right |
| 5 | `=Fields!LineAmount.Value` | `#,##0.00` | Right |

Add a **bottom border** (LightGrey, 0.5pt, Solid) to each detail row cell via Textbox Properties → Border.

---

## Step 9 — Add the Footer Row (Total Amount)

1. Right-click the detail row handle in the Row Groups panel → **Insert Row** → **Group Footer** (or **Below — Inside Group**).
2. Set row height to 0.7 cm.
3. Merge cells 1–3 (leave empty with a top Navy border).
4. Cell 4: type `Total Amount` — 9pt, Bold, Right-aligned — Top border: Navy 1pt.
5. Cell 5: `=First(Fields!TotalAmount.Value)` — 9pt, Bold, Right-aligned — Format: `#,##0.00` — Top border: Navy 1pt.

---

## Step 10 — Update the Page Header Title

The page header shows "Purchase Request PR-XXXX". To show the correct PR number per page (important for multi-PR printing):

1. Click on the Title textbox in the page header.
2. Change the second text run expression from:
   ```
   =First(Fields!No_.Value, "DataSet_Result")
   ```
   to:
   ```
   =ReportItems!PRNoRef.Value
   ```
   This reads the value of the `PRNoRef` textbox (H1 cell) which is the first PR No. rendered on the current page — so it updates correctly for each PR section.

---

## Step 11 — Fix Critical Dimensions

After saving from Report Builder, **always verify and fix these two values** in the RDLC XML (Report Builder resets them):

| Element | Required Value | Why |
|---------|---------------|-----|
| `<ReportSection><Width>` | `18cm` | Must equal exactly the available page width to prevent blank extra pages |
| `<Body><Height>` | `20.86cm` | Must not exceed available body area per page |

To fix manually in VS Code after each Report Builder save:
1. Open `PurchaseRequest.rdlc` in VS Code.
2. Find `<ReportSection>` → ensure `<Width>18cm</Width>`.
3. Find `<Body>` → ensure `<Height>20.86cm</Height>`.
4. Publish with **Ctrl+F5**.

---

## Step 12 — Known Schema Restrictions (BC SSRS 2016/01)

BC uses an older SSRS schema with stricter rules than the latest Report Builder. When editing XML directly, keep these in mind:

| What you tried | What BC requires |
|---|---|
| `<Visibility>` on a `<TablixRow>` | Not allowed — use `IIF()` expressions in cell content instead |
| `<PageBreak>` inside `<TablixMember>` | Not allowed — must be inside `<Group>` element |
| `<RepeatOnNewPage>true</RepeatOnNewPage>` on one static row | All static rows in the same group must have the same value — remove it or set all |

---

## Summary of the Logic

When you select 3 PRs (e.g., PR-0001, PR-0003, PR-0005) and click Print:

1. BC passes a filter to the report with all 3 records.
2. The dataset contains rows for all 3 PRs and their lines (flat, combined).
3. SSRS renders the `DocumentTablix`:
   - First pass through `PR_Group`: PR-0001 → renders header rows + its lines + total → **page break**.
   - Second pass: PR-0003 → renders header rows + its lines + total → **page break**.
   - Third pass: PR-0005 → renders header rows + its lines + total → (no break after last).
4. Result: a 3-section PDF, each section on its own page(s), sent to the printer in one job.
