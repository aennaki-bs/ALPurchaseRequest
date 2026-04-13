# Purchase Request Report — Technical Documentation

## 1. Overview

The Purchase Request extension includes a print/report feature that produces a formatted PDF or preview of any Purchase Request. The report is triggered from two pages and uses an RDLC layout designed in SQL Server Report Builder.

**Files involved:**

| File | Purpose |
|------|---------|
| `src/Reports/R50000_PurchaseRequest.Report.al` | AL report object — dataset, request page, rendering block |
| `src/Reports/Layouts/PurchaseRequest.rdlc` | RDLC layout — visual design of the printed document |
| `src/Pages/P50001_PurchaseRequestCard.Page.al` | Card page — Print action (single record) |
| `src/Pages/P50002_PurchaseRequestList.Page.al` | List page — Print action (selected records) |

---

## 2. Report Object (R50000_PurchaseRequest.Report.al)

### 2.1 Report Header

```al
report 50000 "Purchase Request"
{
    Caption = 'Purchase Request';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = RdlcLayout;
```

- `UsageCategory = ReportsAndAnalysis` — makes the report searchable from the BC Tell Me search
- `DefaultRenderingLayout = RdlcLayout` — tells BC which layout to use when running the report

### 2.2 Dataset

```al
dataset
{
    dataitem(PRHeader; "Purchase Request Header")
    {
        column(No_; "No.") { }
        column(Description; Description) { }
        column(RequesterID; "Requester ID") { }
        column(RequestDate; "Request Date") { }
        column(StatusText; Format(Status)) { }
        column(TotalAmount; "Total Amount") { }
        column(ApprovedBy; "Approved By") { }
        column(ApprovalDate; "Approval Date") { }
        column(RejectionReason; "Rejection Reason") { }

        column(CompanyName; CompanyName) { }
        column(CompanyAddress; CompanyAddress) { }
        column(CompanyCity; CompanyCity) { }
        column(CompanyPhone; CompanyPhone) { }
        column(CompanyEmail; CompanyEmail) { }

        dataitem(PRLine; "Purchase Request Line")
        {
            DataItemLink = "Request No." = field("No.");
            DataItemTableView = sorting("Request No.", "Line No.");

            column(LineNo_; "Line No.") { }
            column(ItemNo_; "Item No.") { }
            column(LineDescription; Description) { }
            column(Quantity; Quantity) { }
            column(UnitCost; "Unit Cost") { }
            column(LineAmount; "Line Amount") { }
        }
    }
}
```

**Key points:**
- `PRLine` is a nested dataitem — it is linked to `PRHeader` via `"Request No." = field("No.")`. For each header record, BC automatically loops through the matching lines.
- `StatusText` uses `Format(Status)` to convert the enum value (0, 1, 2, 3) to a readable string (Draft, Submitted, Approved, Rejected).
- Company info columns (`CompanyName`, etc.) are populated from the AL `var` block, not directly from a table column — they come from `Company Information` loaded in `OnInitReport`.

### 2.3 Company Information Loading

```al
var
    CompanyInfo: Record "Company Information";
    CompanyName: Text[100];
    CompanyAddress: Text[100];
    CompanyCity: Text[50];
    CompanyPhone: Text[30];
    CompanyEmail: Text[80];
    ShowApprovalDetails: Boolean;

trigger OnInitReport()
begin
    if CompanyInfo.Get() then begin
        CompanyName := CompanyInfo.Name;
        CompanyAddress := CompanyInfo.Address;
        CompanyCity := CompanyInfo.City;
        CompanyPhone := CompanyInfo."Phone No.";
        CompanyEmail := CompanyInfo."E-Mail";
    end;
    ShowApprovalDetails := true;
end;
```

`OnInitReport` runs once before any dataset processing. Company info is a singleton table (no primary key required for `Get()`), so this is safe.

### 2.4 Request Page

```al
requestpage
{
    layout
    {
        area(Content)
        {
            group(Options)
            {
                Caption = 'Options';
                field(ShowApprovalDetails; ShowApprovalDetails)
                {
                    ApplicationArea = All;
                    Caption = 'Show Approval Details';
                    ToolTip = 'Show approval or rejection details on the printed report.';
                }
            }
        }
    }
}
```

The request page is the dialog shown to the user before the report runs. It allows them to:
- Set filters on the dataset (built-in filter tab)
- Toggle `ShowApprovalDetails` (custom option)

> **Note:** `ShowApprovalDetails` is declared in the report `var` block but the RDLC layout must reference it as a report parameter to act on it. Currently the field is exposed on the request page but the RDLC does not yet have conditional visibility wired to it — this is a planned enhancement.

### 2.5 Rendering Block

```al
rendering
{
    layout(RdlcLayout)
    {
        Type = RDLC;
        LayoutFile = 'src/Reports/Layouts/PurchaseRequest.rdlc';
        Caption = 'Purchase Request (RDLC)';
    }
}
```

Points to the physical `.rdlc` file. The path is relative to the AL project root (`app.json` location). BC packages this file inside the `.app` when publishing.

---

## 3. Print Actions

### 3.1 Card Page (P50001) — Single Record

```al
action(PrintRequest)
{
    Caption = 'Print';
    ApplicationArea = All;
    Image = Print;
    ToolTip = 'Print or preview this purchase request as a formatted document.';
    Promoted = true;
    PromotedCategory = Process;
    PromotedIsBig = true;

    trigger OnAction()
    var
        PRHeader: Record "Purchase Request Header";
    begin
        PRHeader := Rec;
        PRHeader.SetRecFilter();
        Report.Run(Report::"Purchase Request", true, false, PRHeader);
    end;
}
```

**Why `SetRecFilter()` is required:**

When a user opens a Card page, `Rec` holds the current record's field values but has no table filter applied. If you pass `Rec` directly to `Report.Run`, the report engine sees an unfiltered table and loads all records.

`SetRecFilter()` adds a filter on the primary key fields equal to the current record's values. After calling it, `PRHeader` is filtered to exactly one record — the one currently open on the card.

**`Report.Run` signature:**
```al
Report.Run(ReportId, RequestPage, SystemPrinter, var Record)
```

| Parameter | Value | Meaning |
|-----------|-------|---------|
| `ReportId` | `Report::"Purchase Request"` | Report 50000 |
| `RequestPage` | `true` | Show the filter/options dialog before running |
| `SystemPrinter` | `false` | Let the user choose the printer / use preview |
| `var Record` | `PRHeader` | Pre-filter the dataset to this record set |

### 3.2 List Page (P50002) — Selected Records

```al
action(PrintRequests)
{
    Caption = 'Print';
    ApplicationArea = All;
    Image = Print;
    ToolTip = 'Print selected purchase request(s).';
    Promoted = true;
    PromotedCategory = Process;

    trigger OnAction()
    var
        PRHeader: Record "Purchase Request Header";
    begin
        CurrPage.SetSelectionFilter(PRHeader);
        Report.Run(Report::"Purchase Request", true, false, PRHeader);
    end;
}
```

`CurrPage.SetSelectionFilter(PRHeader)` captures whichever rows the user has selected (or the current row if nothing is explicitly selected) and applies a filter to `PRHeader`. The report then iterates only those records.

---

## 4. RDLC Layout (PurchaseRequest.rdlc)

### 4.1 Page Dimensions

The layout targets A4 paper in portrait orientation:

| Property | Value |
|----------|-------|
| Page width | 21 cm |
| Page height | 29.7 cm |
| Left margin | 1.5 cm |
| Right margin | 1.5 cm |
| Top margin | 2 cm |
| Bottom margin | 2 cm |

**Available content width:** 21 − 1.5 − 1.5 = **18 cm**

**Critical RDLC values that must be maintained:**

| RDLC Element | Correct Value | Why It Matters |
|---|---|---|
| `<ReportSection><Width>` | `18cm` | Must equal exactly available width; any excess causes SSRS to add a second page column, producing blank even-numbered pages |
| `<Body><Height>` | `20.87cm` | Must not exceed available body area per page; excess causes last Tablix row to be clipped at page boundary |

**Body height calculation:**
```
29.7 (page) − 2 (top margin) − 2 (bottom margin) − 2.29016 (page header height) − 2.54 (page footer height) = 20.87 cm
```

### 4.2 Dataset Field Reference

These are the column names generated by BC from the AL dataset. Use these exact names as expressions in Report Builder (prefix with the dataitem name):

**PRHeader fields:**

| Column Name | Source Field | Notes |
|---|---|---|
| `No_` | `"No."` | Trailing underscore because AL strips the dot |
| `Description` | `Description` | |
| `RequesterID` | `"Requester ID"` | |
| `RequestDate` | `"Request Date"` | |
| `StatusText` | `Format(Status)` | Already a string — no need to Format() again in RDLC |
| `TotalAmount` | `"Total Amount"` | Decimal |
| `ApprovedBy` | `"Approved By"` | |
| `ApprovalDate` | `"Approval Date"` | |
| `RejectionReason` | `"Rejection Reason"` | |
| `CompanyName` | AL var | From Company Information |
| `CompanyAddress` | AL var | |
| `CompanyCity` | AL var | |
| `CompanyPhone` | AL var | |
| `CompanyEmail` | AL var | |

**PRLine fields (inside the nested Tablix):**

| Column Name | Source Field |
|---|---|
| `LineNo_` | `"Line No."` |
| `ItemNo_` | `"Item No."` |
| `LineDescription` | `Description` |
| `Quantity` | `Quantity` |
| `UnitCost` | `"Unit Cost"` |
| `LineAmount` | `"Line Amount"` |

**Expression format in Report Builder:**
```
=Fields!No_.Value
=Fields!TotalAmount.Value
=Fields!LineAmount.Value
```

### 4.3 Tablix (Lines Table)

The lines are rendered in a Tablix bound to the `PRLine` dataset. The Tablix has:
- A header row with column labels (static — not inside a group)
- A detail row bound to the `PRLine` group

Column widths should sum to exactly 18 cm (or less if you want inner padding). Typical layout:

| Column | Width |
|--------|-------|
| Item No. | 2.5 cm |
| Description | 5.5 cm |
| Qty | 2 cm |
| Unit Cost | 3 cm |
| Line Amount | 3 cm |
| Padding/extra | 2 cm |

### 4.4 Page Header and Footer

**Page numbers must go in `<PageHeader>` or `<PageFooter>`.** The `Globals!PageNumber` and `Globals!TotalPages` built-in fields are only valid in these sections. If you place a text box referencing these in the report body, Report Builder will throw a compile/render error.

Expression for page number:
```
="Page " & Globals!PageNumber & " of " & Globals!TotalPages
```

To add a page header in Report Builder: **Insert menu → Header**.

---

## 5. VS Code AL Extension Auto-Reformat Issue

**Problem:** Every time you save the `.rdlc` file from within Report Builder (File → Save), the VS Code AL extension detects the file change and reformats it. This resets:
- `<ReportSection><Width>` back to a non-round value (e.g., `18.05292cm`)
- `<Body><Height>` back to the full canvas height (e.g., `30.21229cm`)

Both of these incorrect values cause rendering problems (blank pages and clipped rows respectively).

**Recommended workflow:**
1. Make your design changes in Report Builder and save the file.
2. Immediately publish the extension (Ctrl+F5 in VS Code).
3. Test in BC.
4. If blank pages reappear, open `PurchaseRequest.rdlc` in VS Code and manually fix:
   - Find `<ReportSection>` → set `<Width>18cm</Width>`
   - Find `<Body>` → set `<Height>20.87cm</Height>`
5. Publish again.

> Do not edit the RDLC in Report Builder again after the manual fix unless you repeat steps 4–5.

---

## 6. End-to-End Print Flow

```
User clicks "Print" action
        │
        ▼
[Card Page]                          [List Page]
PRHeader := Rec                      CurrPage.SetSelectionFilter(PRHeader)
PRHeader.SetRecFilter()
        │                                     │
        └──────────────┬──────────────────────┘
                       ▼
        Report.Run(50000, true, false, PRHeader)
                       │
                       ▼
         BC shows Request Page dialog
         (filter tab + ShowApprovalDetails toggle)
                       │
                       ▼
         User clicks OK / Preview
                       │
                       ▼
         AL report engine loops PRHeader records
         (filtered by SetRecFilter or SetSelectionFilter)
                       │
              For each PRHeader row:
                       ├── Reads company info columns (from var)
                       └── Loops PRLine rows matching "Request No."
                       │
                       ▼
         SSRS renders the RDLC layout with dataset values
                       │
                       ▼
         PDF preview shown in browser / sent to printer
```

---

## 7. Critical Rules Summary

| Rule | Reason |
|------|--------|
| Always call `SetRecFilter()` before `Report.Run` on a Card page | Without it, the report loads all records |
| Use `CurrPage.SetSelectionFilter()` on a List page | Captures multi-row selection |
| Pass `true` as the `RequestPage` parameter | Shows the filter dialog; `false` runs silently |
| Keep `<ReportSection><Width>` at exactly `18cm` | Prevents blank even-numbered pages |
| Keep `<Body><Height>` at `20.87cm` or less | Prevents last row from being clipped |
| Page numbers (`Globals!PageNumber`) only in PageHeader/PageFooter | BC/SSRS limitation — causes error if placed in body |
| `StatusText` uses `Format(Status)` in AL | Enum values render as integers without this |
| Nested dataitem requires `DataItemLink` | Links lines to correct header by "Request No." |
