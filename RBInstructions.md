# Report Builder Instructions — BON DE COMMANDE Layout
## File: `src/Reports/Layouts/PurchaseOrder.rdlc`

---

## Prerequisites

- **Microsoft Report Builder 15.x** (same version as your AL runtime)
- Open the RDLC file: `File → Open → PurchaseOrder.rdlc`
- The Dataset panel (`View → Report Data`) must be visible — expand **DataSet_Result** to see all fields

---

## Step 1 — Clear Existing Body Content

The default BC layout has dozens of nested tables and rectangles that conflict with the new design. Start clean:

1. Click anywhere in the **Body** canvas area
2. Press `Ctrl+A` to select all items
3. Press `Delete`
4. Confirm the body is empty (grey canvas only)
5. Keep the **Page Header** and **Page Footer** regions — you will use them later

> **Tip:** If the body won't clear completely, right-click each item → Delete. Nested items inside a rectangle must be deleted before the rectangle itself.

---

## Step 2 — Set Page Size and Margins

1. Go to **Report → Report Properties → Page**
2. Set:
   - **Paper size:** A4 (21 cm × 29.7 cm)
   - **Orientation:** Portrait
   - **Margins:** Top 1 cm, Bottom 1 cm, Left 1.5 cm, Right 1.5 cm
3. Click OK

---

## Step 3 — Company Header Band (Top of Body)

This creates the top band: company name on the left, barcode area on the right, title centered below.

### 3.1 — Insert a Rectangle for the full header

1. **Insert → Rectangle** — draw it spanning the full width (≈ 18 cm wide, 3 cm tall), positioned at top-left (0, 0)
2. Name it `rectHeader` (right-click → Textbox Properties → General → Name)
3. In **Border** tab: set bottom border = solid 1pt black; all other borders = none

### 3.2 — Company Name (top-left inside rectHeader)

1. **Insert → Text Box** inside `rectHeader`, top-left area (~10 cm wide, 1 cm tall)
2. Type the expression:
   ```
   =First(Fields!CompanyAddr1.Value, "DataSet_Result")
   ```
3. Font: **Arial Bold, 11pt**, color Black
4. This outputs the company name from BC (Company Setup → Name field)

### 3.3 — Company Info Lines (below company name, left side)

Insert additional text boxes inside `rectHeader` for each info line, stacked vertically:

| Text Box | Expression | Font |
|---|---|---|
| RC / CNSS / ICE | Static text or `=First(Fields!CompanyInfoVATRegNo.Value,"DataSet_Result")` | Arial 7pt |
| Phone | `=First(Fields!CompanyInfoPhoneNo.Value,"DataSet_Result")` | Arial 7pt |
| Address | `=First(Fields!CompanyAddr2.Value,"DataSet_Result")` | Arial 7pt |

> For RC, CNSS, ICE numbers that are stored in custom fields, type them as static labels if they are not exposed in the dataset, or ask your BC developer to add them to the report's OnAfterGetRecord.

### 3.4 — Barcode (top-right inside rectHeader)

The standard BC Purchase Order dataset does not include an image field. Add a barcode using the **No_PurchHeader** field encoded as text:

1. **Insert → Text Box** inside `rectHeader`, top-right corner (~4 cm wide, 1 cm tall)
2. Expression:
   ```
   =First(Fields!No_PurchHeader.Value, "DataSet_Result")
   ```
3. Font: **Free 3 of 9** or **Code 128** barcode font (must be installed on the server)
4. Font size: 28–32pt
5. Set a thin border: all sides 0.5pt solid

> **Alternative:** Use a barcode font installed on the report server. The text value of `No_PurchHeader` is rendered as a barcode when the font is set to a barcode font family.

---

## Step 4 — Report Title ("BON DE COMMANDE")

1. **Insert → Text Box** below `rectHeader`, full width, height ≈ 0.7 cm
2. Expression:
   ```
   =First(Fields!ReportTitleCopyText.Value, "DataSet_Result")
   ```
   > `ReportTitleCopyText` is the BC-translated report title. It will say "Order" in English, "Commande" in French, etc.  
   > **If you want to force "BON DE COMMANDE":** replace with a fixed string `"BON DE COMMANDE"` — but this loses multilingual support.
3. Font: **Arial Bold, 14pt**, Centered alignment
4. No border

---

## Step 5 — Info Box (Order Details + Supplier)

Below the title, insert a **Rectangle** spanning full width, height ≈ 3 cm. Name it `rectInfoBox`.

Add a **solid border** all around (1pt black).

Split it visually into left and right using an inner vertical line (Insert → Line, vertical, at ~50% width).

### 5.1 — Left Panel: Order Fields

Inside `rectInfoBox`, on the left half, insert label+value pairs as text boxes (stacked rows):

| Label (static) | Value Expression | Caption Field (multilingual) |
|---|---|---|
| `Commande N°` | `=First(Fields!No_PurchHeader.Value,"DataSet_Result")` | Use `=First(Fields!OrderNoCaption.Value,"DataSet_Result")` for the label instead of static text |
| `Date de Commande` | `=First(Fields!DocDate_PurchHeader.Value,"DataSet_Result")` | Use `=First(Fields!DocumentDateCaption.Value,"DataSet_Result")` |
| `Programme` | `=First(Fields!YourRef_PurchHeader.Value,"DataSet_Result")` | Static label or custom field |
| `N° D.A.` | *(custom field — leave blank or map to a custom field)* | Static label |
| `N° CMP` | *(custom field — leave blank or map to a custom field)* | Static label |

> **Language rule:** For every label, use the corresponding `*Caption` field from the dataset instead of hard-coded text. Caption fields are automatically translated by BC based on the user's language. For custom labels not in the dataset (Programme, N° D.A., N° CMP), they must either be static or added to the report codeunit.

For each row: label in **Bold 8pt**, value in Regular 8pt. Use `CanGrow = true` on value boxes.

### 5.2 — Right Panel: Supplier Info

Inside `rectInfoBox`, right half:

| Row | Expression |
|---|---|
| Supplier Name | `=First(Fields!BuyFromAddr1.Value,"DataSet_Result")` |
| Address line 2 | `=First(Fields!BuyFromAddr2.Value,"DataSet_Result")` |
| Address line 3 | `=First(Fields!BuyFromAddr3.Value,"DataSet_Result")` |
| Address line 4 | `=First(Fields!BuyFromAddr4.Value,"DataSet_Result")` |
| Devis N° label | Static: `"Devis N° :"` + space |

Font: Bold 9pt for name, Regular 8pt for address lines.

---

## Step 6 — Lines Table (Tablix)

This is the main table with 7 columns matching the PDF.

### 6.1 — Insert a Tablix

1. **Insert → Table** — draw it below `rectInfoBox`, full width
2. In the wizard, choose **DataSet_Result** as the data source
3. Add a **group** on `No_PurchHeader` so rows repeat per purchase order
4. Click Finish

### 6.2 — Set Up Columns

Right-click the table → **Insert Column** until you have exactly **7 columns**. Set widths:

| # | Header Label | Width | Value Expression | Caption Expression |
|---|---|---|---|---|
| 1 | Réf | 1.8 cm | `=Fields!No_PurchLine.Value` | `=Fields!No_PurchLineCaption.Value` |
| 2 | Libellé | 6.5 cm | `=Fields!Desc_PurchLine.Value` | `=Fields!Desc_PurchLineCaption.Value` |
| 3 | Qté | 1.5 cm | `=Fields!Qty_PurchLine.Value` | `=Fields!Qty_PurchLineCaption.Value` |
| 4 | PU HT | 2.0 cm | `=Fields!DirUnitCost_PurchLine.Value` | `=Fields!DirectUniCostCaption.Value` |
| 5 | Total HT | 2.0 cm | `=Fields!LineAmt_PurchLine.Value` | `=Fields!AmountCaption.Value` |
| 6 | TVA | 1.2 cm | `=Fields!VATIdentifier_PurchLine.Value` | `=Fields!VATIdentifier_PurchLineCaption.Value` |
| 7 | Total TTC | 2.0 cm | `=Fields!LineAmt2_PurchLine.Value` | *(Static "Total TTC" or add custom caption)* |

> **Note:** `LineAmt2_PurchLine` is the amount including VAT per line. If this field is blank, it may not be computed by the standard report — consult the BC developer to expose it, or calculate it as `=Fields!LineAmt_PurchLine.Value * (1 + Fields!VATAmtLineVAT.Value / 100)`.

### 6.3 — Style the Header Row

Select the entire header row:
- Background color: `#C0C0C0` (light grey, matching the PDF)
- Font: **Arial Bold 8pt**
- All borders: 0.5pt solid black
- Text alignment: Center for numeric columns, Left for Libellé

### 6.4 — Style the Data Row

Select data row cells:
- Font: Arial Regular 8pt
- CanGrow: **True** (essential for Libellé which can be multi-line)
- Borders: 0.5pt solid black (all sides)
- Numeric columns (Qté, PU HT, Total HT, TVA, Total TTC): Right-align

### 6.5 — Add a Row Filter (hide empty lines)

1. Right-click the Tablix → **Tablix Properties → Filters**
2. Add filter: `=Fields!LineNo_PurchLine.Value` **Greater Than** `0`
3. This hides the header grouping row that has `LineNo = 0`

---

## Step 7 — Totals Section

Below the lines Tablix, insert a **Rectangle** (~8 cm wide, 4 cm tall) aligned to the **right** side of the page. Name it `rectTotals`. Give it a 1pt border.

Inside, create a 2-column table (label | value):

| Label | Value Expression |
|---|---|
| `Total HT Avant Rabais` | `=First(Fields!TotalSubTotal.Value,"DataSet_Result")` |
| `Rabais / Remise sur TTC` | `=First(Fields!TotalInvoiceDiscountAmount.Value,"DataSet_Result")` |
| `Total HT Après Rabais` | `=First(Fields!TotalAmount.Value,"DataSet_Result")` |
| `Total TVA Après Rabais` | `=First(Fields!VATAmount.Value,"DataSet_Result")` |
| `Total TTC Après Rabais` | `=First(Fields!TotalAmountInclVAT.Value,"DataSet_Result")` |

> **Language note:** Replace static label text with Caption fields where available:
> - `TotalSubTotal` → use `=First(Fields!SubtotalCaption.Value,"DataSet_Result")`
> - `VATAmount` → use `=First(Fields!VATAmtLineVATAmtCaption.Value,"DataSet_Result")`
> - For "Après Rabais" labels, there are no standard captions — these must either be static or added to the report.

Style: last row (TTC total) in **Bold**. All rows: right-aligned values, 8pt font.

---

## Step 8 — Terms / Conditions Text (Bottom Left)

Insert a **Text Box** to the left of `rectTotals`, same vertical position, ~9 cm wide:

1. Expression (static text — not from dataset):
   ```
   "Le Bon de Commande a une durée de vie. Elle est en fonction du délai de livraison convenu et confirmé par le fournisseur.
   Le Bon de Livraison doit obligatoirement faire référence au N° de Bon de Commande.
   La Facture est à établir en quatre (04) exemplaires, au quelle doit être joint, un (01) seul Bon de Commande correspondant.
   La Facture doit faire référence au N° de Bon de Commande et au N° de(s) Bon(s) de Livraison.
   Modalités de Paiement : 120 jours à compter de la date de Facture"
   ```
2. Font: Arial 6.5pt
3. CanGrow: True
4. No border, or a thin border matching `rectTotals`

> If you want this text to change by language: add a custom field to the report codeunit, expose it in the dataset, and reference `Fields!TermsText.Value`.

---

## Step 9 — Signature Footer Band

Below both `rectTotals` and the terms text box, insert a full-width Rectangle, height ≈ 1 cm. Name it `rectSignature`.

1. Left side text box: Static `"DATE et VISA Responsable(s) habilité(s)"`, font Bold 9pt
2. Right side text box: Static `"Les prix mentionnés sont en Dirham"`, font Regular 8pt, right-aligned

> **Language note:** For multilingual support on these strings, ask the BC developer to expose them as Caption fields in the dataset, then use `=Fields!...Caption.Value` expressions.

---

## Step 10 — Page Footer

Click the **Page Footer** band (bottom of the report canvas).

Insert three text boxes:

| Position | Content | Expression |
|---|---|---|
| Left | Company address | `=First(Fields!CompanyAddr1.Value,"DataSet_Result") & " - " & First(Fields!CompanyAddr2.Value,"DataSet_Result")` |
| Center | Document reference | `=First(Fields!No_PurchHeader.Value,"DataSet_Result") & " / " & "Édité le " & Format(Today(),"dd/MM/yyyy")` |
| Right | Supplier name | `=First(Fields!BuyFromAddr1.Value,"DataSet_Result")` |

Page number (bottom-left or center):
```
="Page " & Globals!PageNumber & "/" & Globals!TotalPages
```

Font: Arial 7pt for all footer items.

---

## Step 11 — Language Handling (Summary)

BC automatically fills Caption fields based on the user's language profile. Follow this rule:

| Element | How to handle |
|---|---|
| Column headers (Réf, Libellé, Qté…) | Use `Fields!*Caption.Value` expressions — **never** hardcode |
| Section labels (Commande N°, Date…) | Use `Fields!OrderNoCaption.Value`, `Fields!DocumentDateCaption.Value` |
| Report title | Use `Fields!ReportTitleCopyText.Value` — BC translates it |
| Totals labels | Use `Fields!SubtotalCaption.Value`, `Fields!TotalCaption.Value` where available |
| Custom labels (Programme, N° D.A., Rabais, Dirham notice) | Must be added as Caption fields in the report codeunit and exposed in the dataset — consult BC developer |
| Date format | Use `Format(Fields!DocDate_PurchHeader.Value, "dd/MM/yyyy")` — or leave as-is and let BC format it |

---

## Step 12 — Making the Code Visible (Bare Code)

The RDLC has a `<Code>` block that BC uses internally for page state tracking. To view and understand it in Report Builder:

1. Go to **Report → Report Properties → Code** tab
2. The code block is the VB.NET functions like `SetData`, `IsNewPage`, `GetData`
3. **Do not delete this code** — it is required for multi-document rendering
4. You can add helper functions here, for example a formatting function:
   ```vb
   Public Function FormatAmount(ByVal value As Decimal) As String
       Return Format(value, "#,##0.000")
   End Function
   ```
   Then call it in expressions: `=Code.FormatAmount(Fields!TotalAmountInclVAT.Value)`

---

## Step 13 — Preview and Save

1. Click **Run** (top toolbar) to preview — the report will show empty data since there is no live connection, but you can verify layout and structure
2. Check column widths do not overflow the page: total width must not exceed page width minus margins (≈ 18 cm)
3. Save: `File → Save` — this overwrites `PurchaseOrder.rdlc`
4. Back in VS Code / AL project: rebuild and deploy the extension
5. In BC: go to a Purchase Order → Print → select **BS-Link Purchase Order** layout

---

## Common Mistakes to Avoid

| Issue | Fix |
|---|---|
| Columns overflow page | Check total Tablix width ≤ 18 cm |
| "Parameter not found" error | Do not reference fields that don't exist in DataSet_Result |
| Empty supplier box | `BuyFromAddr1` is the vendor name; `VendAddr1` is the pay-to vendor |
| Date shows wrong format | Wrap with `=Format(Fields!DocDate_PurchHeader.Value, "dd/MM/yyyy")` |
| Barcode font not rendering | Install the barcode font on Windows AND the BC server |
| Lines table shows 1 blank row | Add the filter: `LineNo_PurchLine > 0` on the Tablix |
| Report title is "Order" not "BON DE COMMANDE" | Either hardcode the title or create a French translation file in the AL project |

---

## Field Reference Card (Most Used)

```
Company:       CompanyAddr1..8, CompanyInfoPhoneNo, CompanyInfoVATRegNo
Order header:  No_PurchHeader, DocDate_PurchHeader, YourRef_PurchHeader
Vendor:        BuyFromAddr1..8, BuyFrmVendNo_PurchHeader
Pay-to vendor: VendAddr1..8, PayToVendNo_PurchHeader
Lines:         No_PurchLine, Desc_PurchLine, Qty_PurchLine,
               DirUnitCost_PurchLine, LineAmt_PurchLine,
               VATIdentifier_PurchLine, LineAmt2_PurchLine
Totals:        TotalSubTotal, TotalInvoiceDiscountAmount,
               TotalAmount, VATAmount, TotalAmountInclVAT
Captions:      No_PurchLineCaption, Desc_PurchLineCaption,
               Qty_PurchLineCaption, DirectUniCostCaption,
               AmountCaption, OrderNoCaption, DocumentDateCaption
```
