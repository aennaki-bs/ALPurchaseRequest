# RepotPlaning.md — Purchase Request Print/Report Feature

## Table of Contents
1. [Feature Overview](#1-feature-overview)
2. [Visual Design Reference](#2-visual-design-reference)
3. [Codebase Summary](#3-codebase-summary)
4. [Files to Create / Modify](#4-files-to-create--modify)
5. [Step-by-Step Implementation Plan](#5-step-by-step-implementation-plan)
   - [Step 1 — Create the Report Object](#step-1--create-the-report-object-r50000purchaserequestreportal)
   - [Step 2 — Create the RDLC Layout File](#step-2--create-the-rdlc-layout-file-purchaserequestrdlc)
   - [Step 3 — Add the Print Action to the Card Page](#step-3--add-the-print-action-to-the-card-page-p50001)
   - [Step 4 — Add the Print Action to the List Page](#step-4--add-the-print-action-to-the-list-page-p50002)
   - [Step 5 — Register Layout in app.json (if needed)](#step-5--register-layout-in-appjson-if-needed)
6. [Complete Code for Each File](#6-complete-code-for-each-file)
   - [6.1 Report Object — R50000_PurchaseRequest.Report.al](#61-report-object--r50000_purchaserequestreporal)
   - [6.2 Page 50001 — Print Action Addition](#62-page-50001--print-action-addition)
   - [6.3 Page 50002 — Print Action Addition](#63-page-50002--print-action-addition)
7. [RDLC Layout Design Blueprint](#7-rdlc-layout-design-blueprint)
8. [How the Print Flow Works (End-to-End)](#8-how-the-print-flow-works-end-to-end)
9. [Testing Checklist](#9-testing-checklist)
10. [Folder Structure After Implementation](#10-folder-structure-after-implementation)

---

## 1. Feature Overview

### Goal
Add a **Print** action to the Purchase Request Card and List pages. When triggered, BC generates a formatted document (similar to the standard Purchase Order report shown in the screenshots) that can be:
- Previewed in the browser
- Saved as PDF
- Sent to a printer

### Layout Technology: RDLC
The report uses an **RDLC** (Report Definition Language Client-side) layout — an XML-based format designed for structured reports. It requires **no Microsoft Word**, and can be designed with:
- **SQL Server Report Builder** (free Microsoft download, Windows)
- **VS Code RDLC extension** (lightweight, editor-based)

RDLC gives full control over fonts, borders, colors, repeating rows, and conditional visibility — making it ideal for invoice/order-style documents like the one in the screenshots.

### Report Content (inspired by the screenshots)
The generated document will include:
- **Header section:** Report title ("Purchase Request PR-XXXX"), date, page number, company name
- **Requester block:** Requester ID, Request Date
- **Company block:** Company name and address (destination)
- **Status block:** Current status, approval info (if applicable), rejection reason (if rejected)
- **Lines table:** Item No., Description, Quantity, Unit Cost, Line Amount
- **Totals section:** Total Amount
- **Footer:** Company phone and email

---

## 2. Visual Design Reference

Based on the screenshots, the target output format (Commande achat / Purchase Order style) uses:

```
+-------------------------------------------------------------------+
| Purchase Request PR-0001                      [CompanyName]       |
| 25 January 2027                                                   |
| Page 1 / 1                                                        |
+-----------------------------+-------------------------------------+
| REQUESTER INFO              | COMPANY ADDRESS (Destination)       |
| Requester: USER001          | CRONUS France S.A.                  |
| Request Date: 01/25/2027    | 5 av. Pierre de Coubertin           |
|                             | 75008 Paris                         |
+-----------------------------+-------------------------------------+
| Status: Approved            | Approved By: MANAGER01              |
| Approval Date: 01/27/2027   |                                     |
+-------------------------------------------------------------------+
| No.      | Description          | Qty | Unit Cost | Amount        |
|----------|----------------------|-----|-----------|---------------|
| ITEM-001 | Speaker Manual       | 100 |      0.00 |          0.00 |
| LS-75    | Speaker, Cherry 75W  |  10 |      0.00 |          0.00 |
+-------------------------------------------------------------------+
|                             Total Amount (EUR)              0.00  |
+-------------------------------------------------------------------+
| [CompanyPhone]                              [CompanyEmail]        |
+-------------------------------------------------------------------+
```

---

## 3. Codebase Summary

### Existing Objects (relevant to the report)

| Object | ID | File | Purpose |
|--------|----|------|---------|
| Table | 50000 | `T50000_PurchaseRequestHeader.Table.al` | Header data (No., Description, Requester ID, Request Date, Status, Total Amount, Approved By, Approval Date, Rejection Reason) |
| Table | 50001 | `T50001_PurchaseRequestLine.Table.al` | Line data (Request No., Line No., Item No., Description, Quantity, Unit Cost, Line Amount) |
| Page | 50001 | `P50001_PurchaseRequestCard.Page.al` | Card page — Print action will be added here |
| Page | 50002 | `P50002_PurchaseRequestList.Page.al` | List page — Print action will be added here |

### What Does NOT Exist Yet
- No `report` object
- No layout file (`.rdlc`)
- No print/export action on any page

---

## 4. Files to Create / Modify

| Action | File Path | Description |
|--------|-----------|-------------|
| **CREATE** | `src/Reports/R50000_PurchaseRequest.Report.al` | New AL Report object |
| **CREATE** | `src/Reports/Layouts/PurchaseRequest.rdlc` | RDLC layout file for the report |
| **MODIFY** | `src/Pages/P50001_PurchaseRequestCard.Page.al` | Add Print action |
| **MODIFY** | `src/Pages/P50002_PurchaseRequestList.Page.al` | Add Print action |

> **Note on folder structure:** The `src/Reports/` folder does not exist yet. We will create it. The `Layouts/` subfolder holds the `.rdlc` file that defines the visual template.

---

## 5. Step-by-Step Implementation Plan

---

### Step 1 — Create the Report Object (`R50000_PurchaseRequest.Report.al`)

**What it is:**
An AL `report` object is the core of the print feature. It:
1. Defines the **dataset** (which tables/fields to pull data from)
2. Specifies the **layout** (the `.rdlc` file)
3. Provides an optional **request page** (filter options shown to user before printing)

**How it works in AL:**
A report object has a `dataset` section with nested `dataitem` blocks. The outer `dataitem` is the header table, and the inner is the lines table. They are linked by a foreign key (`DataItemLink`).

For each `dataitem` we declare `column` elements — each column maps a table field to a name the layout can reference.

**Sections to write:**

#### A. Report Properties
```al
report 50000 "Purchase Request"
{
    Caption = 'Purchase Request';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = RdlcLayout;
}
```
- `UsageCategory = ReportsAndAnalysis` makes the report visible in the search.
- `DefaultRenderingLayout = RdlcLayout` tells BC to use our `.rdlc` file by default.

#### B. Dataset — `PRHeader` dataitem (outer loop)
```al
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

    // Company info columns (populated from OnInitReport)
    column(CompanyName; CompanyName) { }
    column(CompanyAddress; CompanyAddress) { }
    column(CompanyCity; CompanyCity) { }
    column(CompanyPhone; CompanyPhone) { }
    column(CompanyEmail; CompanyEmail) { }
}
```
> Company info is loaded via a `var` variable (`CompanyInfo: Record "Company Information"`) in `OnInitReport()`.

#### C. Dataset — `PRLine` dataitem (inner loop, nested inside PRHeader)
```al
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
```
- `DataItemLink` is the join condition: lines where `Request No. = PRHeader."No."`.
- `DataItemTableView = sorting(...)` ensures lines are output in order.

#### D. Request Page (optional filter UI)
The request page lets the user set filters before the report runs:
```al
requestpage
{
    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Caption = 'Options';
                field(ShowApprovalDetails; ShowApprovalDetails)
                {
                    ApplicationArea = All;
                    Caption = 'Show Approval Details';
                    ToolTip = 'Enable to show approval/rejection information on the report.';
                }
            }
        }
    }
}
```
- `ShowApprovalDetails` is a `Boolean` variable; when true, the RDLC layout shows the approval section (controlled by a conditional visibility expression in the `.rdlc`).

#### E. Rendering Block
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
- `Type = RDLC` tells BC this is an RDLC file (not Word).
- The `LayoutFile` path is relative to the extension root (where `app.json` is).

#### F. Variables and Triggers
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
    // Load company info once before dataset iteration starts
    if CompanyInfo.Get() then begin
        CompanyName    := CompanyInfo.Name;
        CompanyAddress := CompanyInfo.Address;
        CompanyCity    := CompanyInfo.City;
        CompanyPhone   := CompanyInfo."Phone No.";
        CompanyEmail   := CompanyInfo."E-Mail";
    end;
    ShowApprovalDetails := true;
end;
```

---

### Step 2 — Create the RDLC Layout File (`PurchaseRequest.rdlc`)

#### What is RDLC?

An `.rdlc` file is an **XML document** that describes the visual layout of a report — fonts, positions, borders, tables, colors, and conditional logic. Business Central reads this file at print time and merges it with the dataset produced by the report object.

Unlike Word layouts (which need MS Office to design), RDLC is designed with **free, dedicated tools**.

---

#### Tool Options (no Microsoft Word needed)

**Option A — SQL Server Report Builder (Recommended)**
- Free download from Microsoft: search "SQL Server Report Builder download"
- A standalone Windows application with a visual drag-and-drop designer
- Full support for tables, grouping, expressions, conditional visibility, formatting
- Produces standard `.rdlc` files compatible with Business Central
- Workflow:
  1. Open Report Builder
  2. Create a new blank report
  3. Add an **Embedded Dataset** using the XML schema BC generates from the report object
  4. Drag fields onto the design surface
  5. Save as `.rdlc` → place in `src/Reports/Layouts/`

**Option B — VS Code with RDLC Extension**
- Install the **"RDLC Report Designer"** extension from the VS Code marketplace
- Provides a graphical designer inside VS Code
- Lighter weight than Report Builder, good for simple layouts
- Workflow: same as Option A but done directly in the editor

**Option C — Edit the XML directly**
- An `.rdlc` file is plain XML — it can be written by hand or generated
- The AL Language VS Code extension can auto-generate a starter `.rdlc` from the report dataset:
  1. Open command palette (`Ctrl+Shift+P`)
  2. Run: **"AL: Generate Report Layout"** (or right-click the `.al` file → "Generate Report Layout")
  3. A starter `.rdlc` is created with all dataset columns laid out in a basic table
  4. Refine the XML in VS Code or open the file in Report Builder for visual editing

> **Recommended workflow:** Use the AL extension to auto-generate the starter `.rdlc` (Step C above), then open it in Report Builder to add styling, headers, footers, and conditional sections.

---

#### How BC Connects the Report Object to the RDLC

The dataset columns defined in the `.al` file become **fields** in the RDLC's dataset schema. In the RDLC, you reference them as:

| AL Column Name | RDLC Field Reference |
|---------------|----------------------|
| `No_` | `=Fields!No_.Value` |
| `RequesterID` | `=Fields!RequesterID.Value` |
| `RequestDate` | `=Fields!RequestDate.Value` |
| `StatusText` | `=Fields!StatusText.Value` |
| `TotalAmount` | `=Fields!TotalAmount.Value` |
| `ApprovedBy` | `=Fields!ApprovedBy.Value` |
| `ApprovalDate` | `=Fields!ApprovalDate.Value` |
| `RejectionReason` | `=Fields!RejectionReason.Value` |
| `CompanyName` | `=Fields!CompanyName.Value` |
| `CompanyAddress` | `=Fields!CompanyAddress.Value` |
| `CompanyCity` | `=Fields!CompanyCity.Value` |
| `CompanyPhone` | `=Fields!CompanyPhone.Value` |
| `CompanyEmail` | `=Fields!CompanyEmail.Value` |
| `ItemNo_` | `=Fields!ItemNo_.Value` |
| `LineDescription` | `=Fields!LineDescription.Value` |
| `Quantity` | `=Fields!Quantity.Value` |
| `UnitCost` | `=Fields!UnitCost.Value` |
| `LineAmount` | `=Fields!LineAmount.Value` |

---

#### RDLC Structure — Section by Section

An RDLC file is built from **report items** placed on a design surface. The key items we need:

**1. Textboxes** — for static labels and single-value fields (title, dates, requester info)

**2. Tables / Tablix** — for the lines section. A Tablix in RDLC has:
- A **header row** (static labels: "No.", "Description", etc.)
- A **detail row** (repeats for each line record, bound to the `PRLine` dataset group)

**3. Rectangles** — used as containers to group related elements visually (e.g., the info block)

**4. Line items** — horizontal rules / separators between sections

**5. Page Header / Page Footer** — areas that repeat on every page (company name top-right, phone/email at bottom)

---

#### Conditional Visibility for Approval Section

In RDLC, any element can have a **Visibility** expression. For the approval block:

```xml
<!-- Show this rectangle only if Approved or Rejected -->
<Visibility>
  <Hidden>=Fields!StatusText.Value = "Draft" Or Fields!StatusText.Value = "Submitted"</Hidden>
</Visibility>
```

For the rejection reason row:

```xml
<!-- Show only if Rejected -->
<Visibility>
  <Hidden>=Fields!StatusText.Value <> "Rejected"</Hidden>
</Visibility>
```

This is the RDLC equivalent of `Visible = Rec.Status = Rec.Status::Rejected` from the page.

---

#### RDLC Lines Table — Grouping

The lines table uses a **Tablix** with a detail group bound to the inner dataset. In the auto-generated starter RDLC, this is set up automatically. The detail rows automatically repeat once per `PRLine` record, grouped under the parent `PRHeader`.

In Report Builder, this appears as:
- A table with a header row (bold labels)
- A detail row with field expressions

---

#### RDLC Formatting Conventions (matching screenshot style)

| Element | Setting |
|---------|---------|
| Report title font | Bold, 14pt |
| Section labels | Bold, 8pt, dark gray |
| Field values | Regular, 9pt |
| Table header row | Bold, 8pt, light gray background |
| Table data rows | Regular, 9pt, alternating white/light background (optional) |
| Currency columns | Right-aligned, formatted as `#,##0.00` |
| Totals row | Bold, right-aligned |
| Page border | None (clean white document) |
| Page size | A4 (21cm × 29.7cm) |
| Margins | 1.5cm all sides |

---

### Step 3 — Add the Print Action to the Card Page (P50001)

**What to modify:** `src/Pages/P50001_PurchaseRequestCard.Page.al`

**Where to add it:** Inside the `actions { area(Processing) { ... } }` block, after the existing actions. We will also promote it to the action bar.

**The action code:**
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
        PRReport: Report "Purchase Request";
    begin
        // Filter the report to only the current record
        PRReport.SetTableView(Rec);
        // Open the print/preview dialog
        PRReport.Run();
    end;
}
```

**Explanation line by line:**
- `Report "Purchase Request"` — refers to our new report object by name.
- `PRReport.SetTableView(Rec)` — pre-filters the report to only print the current purchase request (so the user doesn't see a filter dialog for "which request to print").
- `PRReport.Run()` — triggers the BC print dialog (preview, save as PDF, or send to printer).

---

### Step 4 — Add the Print Action to the List Page (P50002)

**What to modify:** `src/Pages/P50002_PurchaseRequestList.Page.al`

**Behaviour difference from the Card:** On the list page, the user may want to print one or multiple selected requests. We use `CurrPage.SetSelectionFilter()` to capture multi-selection.

**The action code:**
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
        PRReport: Report "Purchase Request";
    begin
        // Apply current selection as filter
        CurrPage.SetSelectionFilter(PRHeader);
        PRReport.SetTableView(PRHeader);
        PRReport.Run();
    end;
}
```

**Explanation:**
- `CurrPage.SetSelectionFilter(PRHeader)` — builds a filter on `PRHeader` matching all rows the user has selected (Ctrl+click) in the list. If nothing is selected, it falls back to the current row.
- The rest is the same as the card page.

---

### Step 5 — Register Layout in app.json (if needed)

In most BC runtime versions (15.0+, which this extension uses), the `rendering` block in the report object is sufficient and no extra registration in `app.json` is needed.

The `.rdlc` file is automatically included in the extension package because it is referenced via `LayoutFile` in the report object. The AL compiler picks it up during build.

**Verify:** After building, confirm that the `.rdlc` path matches exactly what is in the `LayoutFile` property. On Linux-based BC servers, paths are case-sensitive.

---

## 6. Complete Code for Each File

---

### 6.1 Report Object — `R50000_PurchaseRequest.Report.al`

```al
report 50000 "Purchase Request"
{
    Caption = 'Purchase Request';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = RdlcLayout;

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

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filters)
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

    rendering
    {
        layout(RdlcLayout)
        {
            Type = RDLC;
            LayoutFile = 'src/Reports/Layouts/PurchaseRequest.rdlc';
            Caption = 'Purchase Request (RDLC)';
        }
    }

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
            CompanyName    := CompanyInfo.Name;
            CompanyAddress := CompanyInfo.Address;
            CompanyCity    := CompanyInfo.City;
            CompanyPhone   := CompanyInfo."Phone No.";
            CompanyEmail   := CompanyInfo."E-Mail";
        end;
        ShowApprovalDetails := true;
    end;
}
```

---

### 6.2 Page 50001 — Print Action Addition

**In `P50001_PurchaseRequestCard.Page.al`, add the following inside `area(Processing)` after the `ResetDraft` action block:**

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
        PRReport: Report "Purchase Request";
    begin
        PRReport.SetTableView(Rec);
        PRReport.Run();
    end;
}
```

**Full context of the modified actions block (showing where to insert):**

```al
actions
{
    area(Processing)
    {
        action(Submit) { ... }       // existing
        action(Approve) { ... }      // existing
        action(Reject) { ... }       // existing
        action(ResetDraft) { ... }   // existing

        // ↓ NEW ACTION — add here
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
                PRReport: Report "Purchase Request";
            begin
                PRReport.SetTableView(Rec);
                PRReport.Run();
            end;
        }
    }
}
```

---

### 6.3 Page 50002 — Print Action Addition

**In `P50002_PurchaseRequestList.Page.al`, add inside `area(Processing)` after the `ClearFilters` action:**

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
        PRReport: Report "Purchase Request";
    begin
        CurrPage.SetSelectionFilter(PRHeader);
        PRReport.SetTableView(PRHeader);
        PRReport.Run();
    end;
}
```

---

## 7. RDLC Layout Design Blueprint

### How to Get the Starter RDLC (No Word Needed)

**Fastest path — AL auto-generate:**
1. Write the report `.al` file (Step 1 above).
2. In VS Code, open the command palette (`Ctrl+Shift+P`).
3. Run: **"AL: Generate Report Layout"**.
4. A starter `.rdlc` file is created at the path specified in `LayoutFile`.
5. The starter file contains a basic table with all dataset columns — functional but unstyled.
6. Open this file in **SQL Server Report Builder** (free) to add styling, grouping, and conditional sections visually.

---

### RDLC Document Sections

The `.rdlc` file is structured as an XML document with the following sections:

```
<Report>
  ├── <DataSources>          — Connection info (BC fills this at runtime)
  ├── <DataSets>             — Schema mirroring the AL dataset columns
  ├── <ReportSections>
  │   └── <ReportSection>
  │       ├── <Page>         — Page size, margins (A4, 1.5cm margins)
  │       └── <Body>
  │           └── <ReportItems>
  │               ├── Textbox: Report Title ("Purchase Request " + No_)
  │               ├── Textbox: RequestDate
  │               ├── Textbox: CompanyName (top right)
  │               ├── Rectangle: Info Block (2-column layout)
  │               │   ├── Left: RequesterID, RequestDate
  │               │   └── Right: CompanyName, CompanyAddress, CompanyCity
  │               ├── Rectangle: Approval Block (conditionally visible)
  │               │   ├── StatusText
  │               │   ├── ApprovedBy
  │               │   ├── ApprovalDate
  │               │   └── RejectionReason (visible only if Rejected)
  │               ├── Tablix: Lines Table
  │               │   ├── Header Row: "No." | "Description" | "Qty" | "Unit Cost" | "Amount"
  │               │   └── Detail Row (repeating): ItemNo_ | LineDescription | Quantity | UnitCost | LineAmount
  │               └── Textbox: TotalAmount (right-aligned, bold)
  ├── <PageHeader>           — Repeats on every page
  │   └── Textbox: CompanyName
  └── <PageFooter>           — Repeats on every page
      ├── Textbox: CompanyPhone
      ├── Textbox: CompanyEmail
      └── Textbox: Page number expression (=Globals!PageNumber & " / " & Globals!TotalPages)
```

---

### Key RDLC Expressions Reference

| Purpose | RDLC Expression |
|---------|----------------|
| Display a field value | `=Fields!No_.Value` |
| Page number | `="Page " & Globals!PageNumber & " / " & Globals!TotalPages` |
| Format a date | `=Format(Fields!RequestDate.Value, "dd MMMM yyyy")` |
| Format a currency | `=Format(Fields!TotalAmount.Value, "N2")` |
| Conditional text | `=IIF(Fields!StatusText.Value = "Approved", "Approved ✓", Fields!StatusText.Value)` |
| Hide approval block | `=Fields!StatusText.Value = "Draft" Or Fields!StatusText.Value = "Submitted"` |
| Hide rejection row | `=Fields!StatusText.Value <> "Rejected"` |
| Row background color | `=IIF(RowNumber(Nothing) Mod 2 = 0, "LightGray", "White")` |

---

### Formatting Conventions (matching screenshot style)

| Element | Setting |
|---------|---------|
| Report title font | Bold, 14pt, dark blue or black |
| Section labels | Bold, 8pt, dark gray |
| Field values | Regular, 9pt |
| Table header row | Bold, 9pt, light blue-gray background |
| Table data rows | Regular, 9pt, white background |
| Currency columns | Right-aligned, `#,##0.00` format |
| Totals row | Bold, right-aligned, top border |
| Page size | A4 (21cm × 29.7cm) |
| Margins | 1.5cm all sides |

---

## 8. How the Print Flow Works (End-to-End)

```
User clicks [Print] button on Purchase Request Card (P50001)
          │
          ▼
OnAction() trigger executes:
  PRReport.SetTableView(Rec)  ← Pre-filters to current request No.
  PRReport.Run()
          │
          ▼
BC opens the Report Request Page (optional filter dialog)
  - User can toggle "Show Approval Details"
  - User clicks [Print] or [Preview]
          │
          ▼
Report Engine executes:
  1. OnInitReport() fires → loads CompanyInfo variables
  2. Outer loop: PRHeader dataitem iterates filtered records
     For each header record:
       a. All header columns are populated
       b. Inner loop: PRLine dataitem iterates matching lines
          (linked via DataItemLink: "Request No." = "No.")
          For each line: line columns are populated
          Inner loop ends
     Outer loop ends
          │
          ▼
BC merges the dataset into the RDLC layout:
  - Field expressions (=Fields!X.Value) replaced with actual data
  - Detail rows in the Tablix repeat once per PRLine record
  - Visibility expressions evaluated (approval/rejection sections shown/hidden)
  - Page header/footer appended to each page
          │
          ▼
Output document rendered:
  - Preview shown in browser (if "Preview" selected)
  - Saved as PDF (if "Save as PDF" selected)
  - Sent to printer (if a printer is selected)
```

---

## 9. Testing Checklist

After implementation, verify the following:

| Test | Expected Result |
|------|----------------|
| Click Print on a Draft request with 2 lines | Report previews with both lines; approval section hidden |
| Click Print on an Approved request | Approval section visible: Approved By + Date shown |
| Click Print on a Rejected request | Rejection Reason row appears |
| Company name appears in report | Correct company name from Company Information table |
| Total Amount matches card total | Figures are equal |
| Select 3 requests in List and click Print | 3 separate request pages in output |
| Print with 0 lines | Report shows empty lines table, Total Amount = 0 |
| Save as PDF works | PDF saves and opens correctly |
| Page footer shows phone and email | CompanyPhone and CompanyEmail display in footer |

---

## 10. Folder Structure After Implementation

```
ALPurchaseRequest/
├── app.json
├── RepotPlaning.md                              ← this file
├── src/
│   ├── Tables/
│   │   ├── T50000_PurchaseRequestHeader.Table.al
│   │   ├── T50001_PurchaseRequestLine.Table.al
│   │   └── TE50000_ItemPRExtension.TableExt.al
│   ├── Pages/
│   │   ├── P50000_PRLinesSubpage.Page.al
│   │   ├── P50001_PurchaseRequestCard.Page.al   ← MODIFIED (Print action added)
│   │   ├── P50002_PurchaseRequestList.Page.al   ← MODIFIED (Print action added)
│   │   └── PE50000_ItemCardPRExt.PageExt.al
│   ├── Enums/
│   │   └── E50000_PRStatus.Enum.al
│   ├── CodeUnits/
│   │   ├── CU50000_PRManagement.Codeunit.al
│   │   └── CU50001_PREventSubscriber.Codeunit.al
│   └── Reports/                                 ← NEW FOLDER
│       ├── R50000_PurchaseRequest.Report.al     ← NEW FILE
│       └── Layouts/                             ← NEW FOLDER
│           └── PurchaseRequest.rdlc             ← NEW FILE (RDLC template)
├── Translations/
│   └── ALPurchaseRequest.g.xlf
└── Documentation/
    └── BC_AL_RealLife_PurchaseRequest.md
```

---

## Summary of Changes

| # | File | Action | Why |
|---|------|--------|-----|
| 1 | `src/Reports/R50000_PurchaseRequest.Report.al` | Create | Core report object — defines dataset and RDLC rendering |
| 2 | `src/Reports/Layouts/PurchaseRequest.rdlc` | Create | RDLC template — visual layout for printed document (no Word needed) |
| 3 | `src/Pages/P50001_PurchaseRequestCard.Page.al` | Modify | Add Print action button to the Card page |
| 4 | `src/Pages/P50002_PurchaseRequestList.Page.al` | Modify | Add Print action button to the List page |

**Total new AL objects:** 1 (Report 50000)
**Total modified pages:** 2 (P50001, P50002)
**Total new files:** 3 (Report `.al`, `.rdlc` layout, Layouts folder)

**Tools needed:**
- VS Code with AL Language extension (already have this)
- SQL Server Report Builder (free Microsoft download) — for visual RDLC design
- OR: edit the auto-generated `.rdlc` XML directly in VS Code
