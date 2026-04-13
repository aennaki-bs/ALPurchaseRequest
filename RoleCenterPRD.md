# PRD: Purchase Request Role Center

## 1. Overview

Add a dedicated Role Center page to the Purchase Request extension. The Role Center displays four tiles (cues), one per PR status, each showing the count of documents in that status. Clicking a tile opens the Purchase Request List pre-filtered to that status.

---

## 2. User Story

> As a purchasing agent, I want a home page that shows at a glance how many Purchase Requests are in each state (Draft, Submitted, Approved, Rejected), and I want to click any count to immediately see only the documents in that state.

---

## 3. New Objects Required

| # | Object Type | ID | Name | Purpose |
|---|-------------|----|------|---------|
| 1 | Table | 50002 | PR Activities | Cue table — holds FlowFields for status counts |
| 2 | Page | 50003 | PR Activities Cue Part | CardPart — renders the four cue tiles |
| 3 | Page | 50004 | Purchase Request Role Center | RoleCenter — the home page container |

No existing objects need to be modified.

---

## 4. Object Details

### 4.1 Table 50002 — PR Activities

A single-record cue table. Each field is a **FlowField** that counts records in `Purchase Request Header` filtered to the corresponding status.

| Field # | Name | Type | FlowField Filter | Caption |
|---------|------|------|-----------------|---------|
| 1 | Primary Key | Code[10] | — (key field, always '') | — |
| 2 | Draft Count | Integer | Count WHERE Status=Draft | Draft |
| 3 | Submitted Count | Integer | Count WHERE Status=Submitted | Submitted |
| 4 | Approved Count | Integer | Count WHERE Status=Approved | Approved |
| 5 | Rejected Count | Integer | Count WHERE Status=Rejected | Rejected |

- `DataClassification = CustomerContent` on the table.
- Each FlowField field: `Editable = false`, `FieldClass = FlowField`.
- The table has no triggers and no records are ever inserted — the single record is accessed with `Reset()` + `CalcFields(...)`.

**AL sketch:**
```al
table 50002 "PR Activities"
{
    Caption = 'PR Activities';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10]) { Caption = 'Primary Key'; DataClassification = CustomerContent; }
        field(2; "Draft Count"; Integer)
        {
            Caption = 'Draft';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Draft)));
            Editable = false;
        }
        field(3; "Submitted Count"; Integer)
        {
            Caption = 'Submitted';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Submitted)));
            Editable = false;
        }
        field(4; "Approved Count"; Integer)
        {
            Caption = 'Approved';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Approved)));
            Editable = false;
        }
        field(5; "Rejected Count"; Integer)
        {
            Caption = 'Rejected';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Rejected)));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}
```

---

### 4.2 Page 50003 — PR Activities Cue Part

- `PageType = CardPart`
- Source table: `PR Activities`
- On `OnOpenPage`: call `Reset()` and `CalcFields(...)` on all four count fields so the values are always fresh when the page loads.

The layout contains one `CueGroup` named `PR Status Overview`. Inside it, one `field` control per count field. Each field has an associated `action` (inside a `CueActionGroup`) that opens the Purchase Request List filtered to the matching status.

**Action behavior per cue:**

| Cue field | Action — what it does |
|-----------|----------------------|
| Draft Count | Opens P50002 with `SetRange(Status, "PR Status"::Draft)` |
| Submitted Count | Opens P50002 with `SetRange(Status, "PR Status"::Submitted)` |
| Approved Count | Opens P50002 with `SetRange(Status, "PR Status"::Approved)` |
| Rejected Count | Opens P50002 with `SetRange(Status, "PR Status"::Rejected)` |

**AL sketch:**
```al
page 50003 "PR Activities Cue Part"
{
    PageType = CardPart;
    SourceTable = "PR Activities";
    Caption = 'Purchase Requests';
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup(PRStatusCues)
            {
                Caption = 'PR Status Overview';

                field("Draft Count"; Rec."Draft Count")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Purchase Request List";
                }
                field("Submitted Count"; Rec."Submitted Count")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Purchase Request List";
                }
                field("Approved Count"; Rec."Approved Count")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Purchase Request List";
                }
                field("Rejected Count"; Rec."Rejected Count")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Purchase Request List";
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            cueaction(ViewDraft)
            {
                Caption = 'Show Draft';
                ApplicationArea = All;
                Image = List;
                trigger OnAction()
                var
                    PRHeader: Record "Purchase Request Header";
                begin
                    PRHeader.SetRange(Status, "PR Status"::Draft);
                    Page.Run(Page::"Purchase Request List", PRHeader);
                end;
            }
            cueaction(ViewSubmitted)
            {
                Caption = 'Show Submitted';
                ApplicationArea = All;
                Image = List;
                trigger OnAction()
                var
                    PRHeader: Record "Purchase Request Header";
                begin
                    PRHeader.SetRange(Status, "PR Status"::Submitted);
                    Page.Run(Page::"Purchase Request List", PRHeader);
                end;
            }
            cueaction(ViewApproved)
            {
                Caption = 'Show Approved';
                ApplicationArea = All;
                Image = List;
                trigger OnAction()
                var
                    PRHeader: Record "Purchase Request Header";
                begin
                    PRHeader.SetRange(Status, "PR Status"::Approved);
                    Page.Run(Page::"Purchase Request List", PRHeader);
                end;
            }
            cueaction(ViewRejected)
            {
                Caption = 'Show Rejected';
                ApplicationArea = All;
                Image = List;
                trigger OnAction()
                var
                    PRHeader: Record "Purchase Request Header";
                begin
                    PRHeader.SetRange(Status, "PR Status"::Rejected);
                    Page.Run(Page::"Purchase Request List", PRHeader);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
        Rec.CalcFields(
            "Draft Count",
            "Submitted Count",
            "Approved Count",
            "Rejected Count"
        );
    end;
}
```

> **Note on DrillDown vs. cueaction:** BC Role Centers support two patterns for cue navigation:
> - `DrillDownPageId` — opens the list page with no filter (raw table).
> - `cueaction` + `Page.Run(...)` with `SetRange` — opens the list filtered to the status.
>
> The cueaction approach is used here so each tile navigates to a **pre-filtered** view. The `DrillDownPageId` property is still set as a fallback (BC requires it on cue fields) but the `cueaction` click takes priority in the Role Center.

---

### 4.3 Page 50004 — Purchase Request Role Center

- `PageType = RoleCenter`
- `Caption = 'Purchase Request Manager'`
- `UsageCategory = RoleCenter`
- `ApplicationArea = All`

The layout contains one `part` that embeds the cue part (Page 50003). Optionally a second part can embed the Purchase Request List directly so recent documents are visible without navigating away.

The action bar contains at minimum:
- **New Purchase Request** — opens P50001 (Card) in new mode
- **Purchase Requests** — opens P50002 (List) with no filter

**AL sketch:**
```al
page 50004 "Purchase Request Role Center"
{
    PageType = RoleCenter;
    Caption = 'Purchase Request Manager';
    UsageCategory = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {
            part(PRCuePart; "PR Activities Cue Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Sections)
        {
            group(Documents)
            {
                Caption = 'Purchase Requests';
                action(NewPR)
                {
                    Caption = 'New Purchase Request';
                    ApplicationArea = All;
                    Image = New;
                    RunObject = page "Purchase Request Card";
                    RunPageMode = Create;
                }
                action(AllPRs)
                {
                    Caption = 'All Purchase Requests';
                    ApplicationArea = All;
                    Image = List;
                    RunObject = page "Purchase Request List";
                }
            }
        }
    }
}
```

---

## 5. File Locations

| File | Path |
|------|------|
| Table 50002 | `src/Tables/T50002_PRActivities.Table.al` |
| Page 50003 | `src/Pages/P50003_PRActivitiesCuePart.Page.al` |
| Page 50004 | `src/Pages/P50004_PurchaseRequestRoleCenter.Page.al` |

---

## 6. How It Works End-to-End

```
User selects "Purchase Request Manager" role in My Settings
        │
        ▼
BC loads Page 50004 (RoleCenter)
        │
        ▼
Part PRCuePart (Page 50003) is embedded
        │  OnOpenPage:
        │    Rec.Reset() + Rec.Get() (single record)
        │    CalcFields() → SSRS executes 4 COUNT queries on PRHeader
        │
        ▼
Four tiles render: Draft (n) | Submitted (n) | Approved (n) | Rejected (n)
        │
        ▼ (user clicks a tile, e.g. Submitted)
cueaction(ViewSubmitted) fires
        │
        PRHeader.SetRange(Status, "PR Status"::Submitted)
        Page.Run(Page::"Purchase Request List", PRHeader)
        │
        ▼
Purchase Request List opens, showing only Submitted records
```

---

## 7. Assigning the Role Center to a User

After publishing:
1. In BC, go to **My Settings** (top-right gear icon → My Settings).
2. In the **Role** field, search for **Purchase Request Manager**.
3. Select it and click **OK**.
4. BC reloads with the new Role Center as the home page.

To make it the default for new users of this profile, a Profile AL object can be added later (out of scope for this PRD).

---

## 8. Out of Scope (Future Enhancements)

| Feature | Why Deferred |
|---------|-------------|
| Cue color thresholds (e.g., turn tile red when Rejected > 0) | Requires `StyleExpr` on cue fields — can be added without schema changes |
| Activities part (task list, notifications) | Standard BC activities page — would require a separate part |
| Profile object to auto-assign role | Minor addition — can be done after core feature is validated |
| Headline part ("You have 3 pending approvals") | Requires `HeadlinePart` and `OnComputeHeadline` trigger |

---

## 9. Summary of Changes

| # | Change | Files Touched |
|---|--------|--------------|
| 1 | Add cue data table | `T50002_PRActivities.Table.al` (new) |
| 2 | Add cue UI part | `P50003_PRActivitiesCuePart.Page.al` (new) |
| 3 | Add Role Center page | `P50004_PurchaseRequestRoleCenter.Page.al` (new) |

No existing files need to be modified.
