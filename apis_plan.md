# APIs Plan — ALPurchaseRequest Extension
**Publisher:** BS-Link
**Date:** 2026-03-26
**Runtime:** BC 15.0 / Platform 26.0.0.0
**Pattern:** Same as APIDocVerse — API Pages expose endpoints, Codeunits handle business logic

---

## Implementation Pattern (DocVerse-Consistent)

Your existing **APIDocVerse** project uses:
- `PageType = API` with `APIPublisher = 'bslink'`
- Standard BC OData endpoint: `http://localhost:{ODataPort}/{Instance}/api/bslink/{group}/v1.0/{entitySet}`
- **Windows Authentication (NTLM)** in Postman

This plan follows the **exact same pattern**. The difference is that complex operations (status changes, external calls) are handled by dedicated **Codeunits** that the API Pages call — the same way DocVerse uses `Codeunit 50000 APICreateAndPostDoc`.

**Your BC260 base URL (confirmed):**
```
http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0
```
> OData Port **7048** confirmed from BC Service Tier Administration (BC260 → OData Services → Port).
> No configuration changes needed: Enable API Services ✓, Enable V4 Endpoint ✓ are already set.

---

## Postman Authentication (NTLM — same as DocVerse)

In every Postman request:
```
Auth Type  : NTLM Authentication
Username   : ENNAKI
Password   : ••••••••••••
Domain     : DESKTOP-8FCEQ15
Workstation: localhost
```

No changes needed — identical to your DocVerse collection setup.

---

## Overview of Objects

| # | Category | AL Objects | IDs |
|---|----------|-----------|-----|
| 1 | Read / Write API | 2 API Pages + 1 Codeunit | Pages 50006–50007, CU 50002 |
| 2 | Status Change Service API | 4 API Pages + 1 Codeunit | Pages 50008–50011, CU 50003 |
| 3 | Consume External API | 1 Codeunit + 1 Table + 1 Page | CU 50004, T 50010, P 50012 |

---

## Category 1 — Read / Write API

### Goal
Expose Purchase Request Headers and Lines as CRUD-capable REST endpoints — the same way DocVerse exposes Customers, Items, Vendors, etc.

### API Metadata
```
APIPublisher = 'bslink'
APIGroup     = 'purchaserequest'
APIVersion   = 'v1.0'
```

### Files
```
src/APIs/AP50006_PurchaseRequestAPI.Page.al
src/APIs/AP50007_PurchaseRequestLineAPI.Page.al
src/CodeUnits/CU50002_PRReadWriteLogic.Codeunit.al
```

---

### AP50006 — Purchase Request Header API

**URL:**
```
GET    http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/purchaseRequests
GET    http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/purchaseRequests({systemId})
POST   http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/purchaseRequests
PATCH  http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/purchaseRequests({systemId})
DELETE http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/purchaseRequests({systemId})
```

**AL Code:**
```al
page 50006 "Purchase Request API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'purchaseRequest';
    EntitySetName = 'purchaseRequests';
    SourceTable = "Purchase Request Header";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(no; Rec."No.") { Caption = 'No'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(requesterId; Rec."Requester ID") { Caption = 'Requester ID'; }
                field(requestDate; Rec."Request Date") { Caption = 'Request Date'; }
                field(status; Rec.Status) { Caption = 'Status'; }
                field(totalAmount; Rec."Total Amount") { Caption = 'Total Amount'; }
                field(approvedBy; Rec."Approved By") { Caption = 'Approved By'; }
                field(approvalDate; Rec."Approval Date") { Caption = 'Approval Date'; }
                field(rejectionReason; Rec."Rejection Reason") { Caption = 'Rejection Reason'; }

                part(purchaseRequestLines; "Purchase Request Line API") // page 50007
                {
                    Caption = 'Lines';
                    EntityName = 'purchaseRequestLine';
                    EntitySetName = 'purchaseRequestLines';
                    SubPageLink = "Request No." = field("No.");
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        PRLogic: Codeunit "PR Read Write Logic";
    begin
        PRLogic.ValidateInsert(Rec);
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        PRLogic: Codeunit "PR Read Write Logic";
    begin
        PRLogic.ValidateDelete(Rec);
        exit(true);
    end;
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `page 50006 "Purchase Request API"` | Declares a new AL Page object with ID 50006. The name in quotes is what other objects reference it by. |
| 3 | `PageType = API` | Tells BC this is not a UI page — it is a REST API endpoint. BC registers it in the OData API router and makes it accessible via the `/api/` URL path. |
| 4 | `APIPublisher = 'bslink'` | First segment of the URL path after `/api/`. Identifies your company/publisher. Must match across all your API pages for the same group. |
| 5 | `APIGroup = 'purchaserequest'` | Second segment of the URL path. Groups related entities together (like `docverse` groups all DocVerse entities). |
| 6 | `APIVersion = 'v1.0'` | Third segment of the URL path. Allows you to release a `v2.0` in the future without breaking existing consumers. |
| 7 | `EntityName = 'purchaseRequest'` | The singular name used in the JSON response body and when accessing a single record: `.../purchaseRequests({id})` returns `"@odata.type": "purchaseRequest"`. |
| 8 | `EntitySetName = 'purchaseRequests'` | The plural name — this is the last segment of the URL: `.../purchaseRequests`. Must be plural by OData convention. |
| 9 | `SourceTable = "Purchase Request Header"` | Binds this page to `T50000`. Every GET, POST, PATCH, DELETE operates directly on rows in this table. |
| 10 | `ODataKeyFields = SystemId` | Tells OData which field is the unique key for a single-record URL. `SystemId` is a built-in GUID field on every BC table (runtime 15.0+). Using it avoids exposing internal `Code[20]` keys and is the standard DocVerse pattern. |
| 11 | `DelayedInsert = true` | BC collects all field values from the POST body first, then fires `OnInsert` once. Without this, `OnInsert` fires before all fields are populated, which would cause validation failures. |
| 12 | `Extensible = false` | Prevents other extensions from adding fields to this API page, keeping the API surface controlled and predictable. |
| 15–17 | `area(Content) { repeater(Group)` | Standard API page layout structure. `area(Content)` is the only allowed area for API pages. `repeater` tells BC this page returns a collection (array) of records. |
| 18 | `field(id; Rec.SystemId)` | Exposes the `SystemId` GUID field as `"id"` in JSON. The first parameter (`id`) is the JSON key name. `Rec.SystemId` is the AL field. This is what Postman uses as the key in `purchaseRequests({id})`. |
| 19 | `field(no; Rec."No.")` | Exposes the PR number (e.g. `PR-0001`) as `"no"` in JSON. Read-only in practice because `T50000.OnInsert` auto-assigns it. |
| 20–22 | `field(description ...)` ... `field(requestDate ...)` | Exposes editable header fields. A PATCH request can modify `description` and `requestDate` by including them in the JSON body. |
| 23 | `field(status; Rec.Status)` | Exposes the PR Status enum as a string (`"Draft"`, `"Submitted"`, etc.) in JSON. Callers cannot write to this directly — status changes go through the Category 2 endpoints. |
| 24–27 | `field(totalAmount ...)` ... `field(rejectionReason ...)` | Read-only computed/workflow fields. BC exposes them in GET responses but ignores them if included in a PATCH body (because the underlying table fields have `Editable = false`). |
| 29–34 | `part(purchaseRequestLines; ...)` | Embeds AP50007 as a nested sub-resource. When you call `GET .../purchaseRequests({id})?$expand=purchaseRequestLines`, BC automatically joins and returns the lines inside the header JSON. `SubPageLink` filters lines to the current header's `No.`. |
| 37–42 | `trigger OnInsertRecord(...)` | Fires when BC receives a `POST` request to create a new record, just before the row is written to the database. `BelowxRec` indicates position (irrelevant for APIs). Returning `true` tells BC to proceed with the insert. |
| 40 | `PRLogic.ValidateInsert(Rec)` | Delegates validation to `CU50002`. Keeps the page thin — all business rules live in the codeunit, not scattered in page triggers. |
| 41 | `exit(true)` | Must return `true` to allow the insert to proceed. Returning `false` would silently cancel the insert without an error. |
| 44–50 | `trigger OnDeleteRecord()` | Fires when BC receives a `DELETE` request. Returning `true` allows the deletion to proceed; `false` cancels it. We call `PRLogic.ValidateDelete(Rec)` which raises an `Error()` if the status is not Draft — this surfaces to the API caller as HTTP 400. |

---

### AP50007 — Purchase Request Line API

**URL (nested under header):**
```
GET    .../purchaseRequests({id})/purchaseRequestLines
POST   .../purchaseRequests({id})/purchaseRequestLines
PATCH  .../purchaseRequests({id})/purchaseRequestLines({lineSystemId})
DELETE .../purchaseRequests({id})/purchaseRequestLines({lineSystemId})
```

**AL Code:**
```al
page 50007 "Purchase Request Line API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'purchaseRequestLine';
    EntitySetName = 'purchaseRequestLines';
    SourceTable = "Purchase Request Line";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(requestNo; Rec."Request No.") { Caption = 'Request No'; }
                field(lineNo; Rec."Line No.") { Caption = 'Line No'; }
                field(itemNo; Rec."Item No.") { Caption = 'Item No'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(quantity; Rec.Quantity) { Caption = 'Quantity'; }
                field(unitCost; Rec."Unit Cost") { Caption = 'Unit Cost'; }
                field(lineAmount; Rec."Line Amount") { Caption = 'Line Amount'; }
            }
        }
    }
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `page 50007 "Purchase Request Line API"` | Separate page for the lines entity. It is registered as an independent API endpoint AND as the sub-page inside AP50006's `part(...)`. |
| 3–10 | `PageType = API` ... `Extensible = false` | Same API page properties as AP50006. `EntityName = 'purchaseRequestLine'` / `EntitySetName = 'purchaseRequestLines'` define the JSON type name and the URL collection name. |
| 9 | `SourceTable = "Purchase Request Line"` | Binds to `T50001`. When called as a sub-page from AP50006, BC automatically applies the `SubPageLink` filter so only lines belonging to the current header are returned. |
| 18 | `field(id; Rec.SystemId)` | Each line has its own `SystemId` GUID. This is what you use in `purchaseRequestLines({lineSystemId})` to target a specific line for PATCH or DELETE. |
| 19 | `field(requestNo; Rec."Request No.")` | The foreign key linking this line to its parent header. BC sets this automatically when the line is created via the nested URL. |
| 20 | `field(lineNo; Rec."Line No.")` | Auto-assigned integer (10000, 20000, ...) by `T50001.GetNextLineNo()`. Exposed as read-only in the response. |
| 21 | `field(itemNo; Rec."Item No.")` | Writable. When a POST includes `"itemNo"`, the `T50001 OnValidate` trigger auto-fills `Description` and `Unit Cost` from the Item table. |
| 22 | `field(description; Rec.Description)` | Auto-filled from the Item when `itemNo` is set, but can also be overridden by sending it explicitly in the POST body. |
| 23 | `field(quantity; Rec.Quantity)` | Writable. When changed, `T50001 OnValidate` recalculates `Line Amount = Quantity × Unit Cost`. |
| 24 | `field(unitCost; Rec."Unit Cost")` | Writable. Can be overridden after item selection. Triggers line amount recalculation. |
| 25 | `field(lineAmount; Rec."Line Amount")` | Computed field (`Quantity × Unit Cost`). Always read-only — `T50001` has `Editable = false` on this field. BC ignores any value sent for it in a POST/PATCH body. |
| — | *(no triggers)* | No `OnInsertRecord` / `OnDeleteRecord` needed here because line-level business rules (auto line no., amount calc) are fully handled inside `T50001`'s own `OnInsert` / `OnValidate` / `OnModify` triggers. |

> **Note:** `T50000` and `T50001` need a `SystemId` field. In BC runtime 15.0+ every table has a built-in `SystemId` GUID field — no code change needed.

---

### CU50002 — PR Read Write Logic

Business logic called by the API page triggers (insert/delete validation):

```al
codeunit 50002 "PR Read Write Logic"
{
    procedure ValidateInsert(var PRHeader: Record "Purchase Request Header")
    begin
        // No. is assigned automatically in OnInsert trigger of T50000
        // Status is forced to Draft in OnInsert — no override allowed via API
        if PRHeader.Status <> PRHeader.Status::Draft then
            Error('New requests must have status Draft.');
    end;

    procedure ValidateDelete(var PRHeader: Record "Purchase Request Header")
    begin
        if PRHeader.Status <> PRHeader.Status::Draft then
            Error('Only Draft requests can be deleted. Current status: %1', PRHeader.Status);
    end;
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `codeunit 50002 "PR Read Write Logic"` | Declares a codeunit object. Codeunits contain procedures but hold no data. This is where all business rules for Cat.1 live, separate from the page. |
| 3 | `procedure ValidateInsert(var PRHeader: Record "Purchase Request Header")` | Public procedure called by `AP50006.OnInsertRecord`. `var` means the record is passed by reference — any field change made here is reflected back in the page. |
| 6–7 | `if PRHeader.Status <> PRHeader.Status::Draft then Error(...)` | Guards against a scenario where someone sends `"status": "Approved"` in the POST body. Since `T50000.OnInsert` forces `Status = Draft`, this check is defensive — but `Error()` is the correct way to reject a request; it produces an HTTP 400 response with the message text. |
| 10 | `procedure ValidateDelete(var PRHeader: Record "Purchase Request Header")` | Called by `AP50006.OnDeleteRecord`. Receives the record that BC is about to delete. |
| 12–13 | `if PRHeader.Status <> PRHeader.Status::Draft then Error(...)` | Blocks deletion of any request that is not in Draft. `%1` is a placeholder that BC replaces with the actual current status value at runtime (e.g. "Submitted"). The error message becomes the HTTP 400 response body that Postman shows. |

---

### Postman Examples — Category 1

**GET all:**
```
GET http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/purchaseRequests
Auth: NTLM (ENNAKI / DESKTOP-8FCEQ15)
```

**GET single:**
```
GET .../purchaseRequests({systemId})
```

**POST (create):**
```
POST .../purchaseRequests
Content-Type: application/json

{
  "description": "IT Equipment Q2"
}
```
BC auto-assigns `No.`, `Status = Draft`, `Requester ID`, `Request Date`.

**PATCH (update description):**
```
PATCH .../purchaseRequests({systemId})
Content-Type: application/json
If-Match: *

{
  "description": "IT Equipment Q2 - Updated"
}
```

**DELETE:**
```
DELETE .../purchaseRequests({systemId})
If-Match: *
```
Returns 409 if status is not Draft (error raised in `ValidateDelete`).

**POST line:**
```
POST .../purchaseRequests({id})/purchaseRequestLines
Content-Type: application/json

{
  "itemNo": "ITEM001",
  "quantity": 5
}
```

---

## Category 2 — Status Change Service API

### Goal
Provide dedicated endpoints that act as service actions to trigger workflow transitions. External systems POST to an action endpoint — the API Page calls a codeunit that delegates to `CU50000 PR Management`. Status is never written directly by the caller.

### Design
Each action uses a **temporary buffer table** as the page source. The page's `OnInsertRecord` trigger calls the corresponding codeunit procedure. This is the same pattern DocVerse uses for `APICreateAndPostDoc`.

### Files
```
src/APIs/T50012_PRActionBuffer.Table.al       ← temporary buffer (shared by all 4 pages)
src/APIs/AP50008_PRSubmitAPI.Page.al
src/APIs/AP50009_PRApproveAPI.Page.al
src/APIs/AP50010_PRRejectAPI.Page.al
src/APIs/AP50011_PRResetDraftAPI.Page.al
src/CodeUnits/CU50003_PRStatusLogic.Codeunit.al
```

---

### T50012 — PR Action Buffer (Temporary)

```al
table 50012 "PR Action Buffer"
{
    TableType = Temporary;
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; "Request No."; Code[20]) { }
        field(3; "Rejection Reason"; Text[250]) { }
        field(4; "Result Message"; Text[500]) { Editable = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        if IsNullGuid(Id) then
            Id := CreateGuid();
    end;
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `table 50012 "PR Action Buffer"` | Declares a table object. Unlike T50000/T50001, this table is never permanently stored in the database — it is purely a data carrier for the API request/response cycle. |
| 3 | `TableType = Temporary` | Critical setting. This tells BC the table only exists in memory during a single request. No rows are ever written to SQL. It exists only to give the API page a structured schema to read/write from. |
| 4 | `DataClassification = CustomerContent` | Required compliance property. Tells BC how to classify the data for GDPR/privacy purposes. |
| 7 | `field(1; Id; Guid)` | A GUID field that acts as the primary key. API pages backed by a temporary table still need `ODataKeyFields` — this `Id` is used for that. `DataClassification = SystemMetadata` means BC treats it as infrastructure data, not user business data. |
| 8 | `field(2; "Request No."; Code[20])` | The input field. The API caller sends `"requestNo": "PR-0001"` in the POST body. BC maps it to this field. |
| 9 | `field(3; "Rejection Reason"; Text[250])` | Only used by the Reject endpoint. For Submit/Approve/Reset, the caller simply omits it and it stays empty. |
| 10 | `field(4; "Result Message"; Text[500])` | Output field. The codeunit writes the success message here after performing the action. This field is returned in the 201 response body so the caller knows what happened. `Editable = false` — callers cannot send a value for this field. |
| 11 | `keys { key(PK; Id) { Clustered = true; } }` | Defines `Id` as the primary key. `Clustered = true` means BC sorts the in-memory table by this key — standard requirement for all BC tables. |
| 13–16 | `trigger OnInsert()` | Fires automatically when a new row is added to the in-memory buffer. `IsNullGuid(Id)` checks if the GUID was not provided by the caller. If empty, `CreateGuid()` generates a new random GUID. This ensures the API always returns a valid `id` in the response even if the caller did not send one. |

---

### AP50008 — PR Submit API

**URL:**
```
POST http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0/submitRequests
Content-Type: application/json
Body: { "requestNo": "PR-0001" }
```

**Response (201 Created):**
```json
{
  "id": "xxxxxxxx-...",
  "requestNo": "PR-0001",
  "rejectionReason": "",
  "resultMessage": "Purchase Request PR-0001 has been submitted successfully!"
}
```

**AL Code:**
```al
page 50008 "PR Submit API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'submitRequest';
    EntitySetName = 'submitRequests';
    SourceTable = "PR Action Buffer";
    ODataKeyFields = Id;
    DelayedInsert = true;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.Id) { }
                field(requestNo; Rec."Request No.") { }
                field(resultMessage; Rec."Result Message") { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        PRStatusLogic: Codeunit "PR Status Logic";
    begin
        PRStatusLogic.Submit(Rec);
        exit(true);
    end;
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `page 50008 "PR Submit API"` | A dedicated page for the Submit action only. One page per action keeps each endpoint focused and independently testable. |
| 3–6 | `PageType = API` ... `APIVersion = 'v1.0'` | Same API registration as Cat.1 pages. Same publisher, group, version — they all live under the same base URL. |
| 7–8 | `EntityName = 'submitRequest'` / `EntitySetName = 'submitRequests'` | The URL ends with `/submitRequests`. The JSON response type is `submitRequest`. Naming it as an action-noun (not a data entity) makes the intent clear to API consumers. |
| 9 | `SourceTable = "PR Action Buffer"` | The page is backed by `T50012` (temporary). This means BC never reads from or writes to a real database table for this endpoint — the buffer only lives for the duration of this HTTP request. |
| 10 | `ODataKeyFields = Id` | The `Id` GUID field from the buffer table is used as the OData key, satisfying BC's requirement that every API page has a key field. |
| 11 | `DelayedInsert = true` | Same reason as AP50006 — ensures all body fields are populated before the `OnInsertRecord` trigger fires. |
| 12 | `InsertAllowed = true` | Explicitly allows POST. This is the only operation this endpoint supports. |
| 13 | `ModifyAllowed = false` | Blocks PATCH. A status transition cannot be "partially updated" — it either happens or it doesn't. |
| 14 | `DeleteAllowed = false` | Blocks DELETE. Once an action is requested, it cannot be undone via the API (use the Reset endpoint instead). |
| 19 | `field(id; Rec.Id)` | Returns the auto-generated GUID in the response. The caller can use it to identify this action invocation, though it has no business meaning. |
| 20 | `field(requestNo; Rec."Request No.")` | Receives `"requestNo"` from the POST body and echoes it back in the response for confirmation. |
| 21 | `field(resultMessage; Rec."Result Message")` | Returns the outcome message written by the codeunit (e.g. "submitted successfully"). This is what tells the caller the action succeeded. |
| 24–30 | `trigger OnInsertRecord(...)` | The core of this pattern. When BC receives the POST, it populates `Rec` with the body fields, then fires this trigger before attempting to persist the row. |
| 27 | `PRStatusLogic.Submit(Rec)` | Delegates entirely to `CU50003`. The page itself has zero business logic — it only receives the HTTP request, calls the codeunit, and returns the result. |
| 28 | `exit(true)` | Tells BC to complete the insert on the temporary buffer (writing the response fields). If the codeunit raised an `Error()`, this line is never reached and BC returns HTTP 400 instead. |

---

### AP50009 — PR Approve API

**URL:**
```
POST .../approveRequests
Body: { "requestNo": "PR-0001" }
```

Same structure as AP50008. `EntityName = 'approveRequest'`, `EntitySetName = 'approveRequests'`.
`OnInsertRecord` calls `PRStatusLogic.Approve(Rec)`.

---

### AP50010 — PR Reject API

**URL:**
```
POST .../rejectRequests
Body: { "requestNo": "PR-0001", "rejectionReason": "Budget exceeded for Q1." }
```

```al
// Extra field exposed:
field(rejectionReason; Rec."Rejection Reason") { }

// OnInsertRecord:
PRStatusLogic.Reject(Rec);
```

> **Why the extra field?** The Reject action requires a mandatory reason. The caller sends `"rejectionReason"` in the POST body. BC maps it to `Rec."Rejection Reason"` in the buffer, and `CU50003.Reject()` reads it and passes it to `CU50000.RejectRequest()`. If the caller omits it, `CU50003` raises an error: `"Rejection reason is required."` → HTTP 400.

---

### AP50011 — PR Reset to Draft API

**URL:**
```
POST .../resetDraftRequests
Body: { "requestNo": "PR-0001" }
```

Same structure as AP50008. `EntityName = 'resetDraftRequest'`, `EntitySetName = 'resetDraftRequests'`.
`OnInsertRecord` calls `PRStatusLogic.ResetToDraft(Rec)`.

---

### CU50003 — PR Status Logic

Central codeunit that all four action pages delegate to. Delegates further to `CU50000 PR Management`.

```al
codeunit 50003 "PR Status Logic"
{
    procedure Submit(var Buffer: Record "PR Action Buffer")
    var
        PRHeader: Record "Purchase Request Header";
        PRMgmt: Codeunit "PR Management";
    begin
        GetHeader(Buffer."Request No.", PRHeader);
        PRMgmt.SubmitRequest(PRHeader);
        Buffer."Result Message" := CopyStr(
            StrSubstNo('Purchase Request %1 submitted successfully.', Buffer."Request No."), 1, 500);
    end;

    procedure Approve(var Buffer: Record "PR Action Buffer")
    var
        PRHeader: Record "Purchase Request Header";
        PRMgmt: Codeunit "PR Management";
    begin
        GetHeader(Buffer."Request No.", PRHeader);
        PRMgmt.ApproveRequest(PRHeader);
        Buffer."Result Message" := CopyStr(
            StrSubstNo('Purchase Request %1 approved.', Buffer."Request No."), 1, 500);
    end;

    procedure Reject(var Buffer: Record "PR Action Buffer")
    var
        PRHeader: Record "Purchase Request Header";
        PRMgmt: Codeunit "PR Management";
    begin
        GetHeader(Buffer."Request No.", PRHeader);
        if Buffer."Rejection Reason" = '' then
            Error('Rejection reason is required.');
        PRMgmt.RejectRequest(PRHeader, Buffer."Rejection Reason");
        Buffer."Result Message" := CopyStr(
            StrSubstNo('Purchase Request %1 rejected.', Buffer."Request No."), 1, 500);
    end;

    procedure ResetToDraft(var Buffer: Record "PR Action Buffer")
    var
        PRHeader: Record "Purchase Request Header";
        PRMgmt: Codeunit "PR Management";
    begin
        GetHeader(Buffer."Request No.", PRHeader);
        PRMgmt.ResetToDraft(PRHeader);
        Buffer."Result Message" := CopyStr(
            StrSubstNo('Purchase Request %1 reset to Draft.', Buffer."Request No."), 1, 500);
    end;

    local procedure GetHeader(RequestNo: Code[20]; var PRHeader: Record "Purchase Request Header")
    begin
        if not PRHeader.Get(RequestNo) then
            Error('Purchase Request %1 not found.', RequestNo);
    end;
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `codeunit 50003 "PR Status Logic"` | The single codeunit responsible for all four workflow transitions. Centralising them here means if a rule changes, you update one file, not four pages. |
| 3 | `procedure Submit(var Buffer: Record "PR Action Buffer")` | Receives the buffer record by reference (`var`). The buffer holds `Request No.` as input and `Result Message` as output. Passing by reference means writing to `Buffer."Result Message"` is visible to the calling page. |
| 5 | `PRHeader: Record "Purchase Request Header"` | Local variable to load the actual PR record from the database. |
| 6 | `PRMgmt: Codeunit "PR Management"` | Reference to `CU50000`, which owns all the workflow business rules. This codeunit does not duplicate those rules — it just calls them. |
| 8 | `GetHeader(Buffer."Request No.", PRHeader)` | Calls the local helper at the bottom of this codeunit. If the request number does not exist in the database, `GetHeader` raises an error and execution stops here. |
| 9 | `PRMgmt.SubmitRequest(PRHeader)` | Delegates to `CU50000`. That procedure checks `Status = Draft`, verifies lines exist, verifies all lines have an Item No., then sets `Status = Submitted` and calls `Modify(true)`. If any check fails, it raises an `Error()` which propagates up to the HTTP response as HTTP 400. |
| 10–12 | `Buffer."Result Message" := CopyStr(StrSubstNo(...), 1, 500)` | Writes the success message into the buffer record. `StrSubstNo` builds a string with `%1` replaced by the request number. `CopyStr(..., 1, 500)` truncates to 500 characters to fit the field definition — required by AL when assigning a `Text` expression to a `Text[500]` field. |
| 14–22 | `procedure Approve(...)` | Identical structure to `Submit`. Calls `PRMgmt.ApproveRequest()` which validates `Status = Submitted`, sets `Status = Approved`, stamps `Approved By` and `Approval Date`. |
| 24 | `procedure Reject(var Buffer: Record "PR Action Buffer")` | Same structure, but with an extra guard before calling the management codeunit. |
| 28–29 | `if Buffer."Rejection Reason" = '' then Error(...)` | Pre-validates the rejection reason at this layer before even calling `CU50000`. This gives a cleaner, more specific error message than what the table-level validation would produce. |
| 30 | `PRMgmt.RejectRequest(PRHeader, Buffer."Rejection Reason")` | Passes the reason text as a second parameter. `CU50000` sets `Status = Rejected` and stores the reason in `T50000."Rejection Reason"`. |
| 32–38 | `procedure ResetToDraft(...)` | Calls `PRMgmt.ResetToDraft()`, which validates the status is `Submitted` or `Rejected`, then clears `Approved By`, `Approval Date`, `Rejection Reason`, and sets `Status = Draft`. |
| 40 | `local procedure GetHeader(RequestNo: Code[20]; var PRHeader: Record "Purchase Request Header")` | `local` means this procedure is private to this codeunit — it cannot be called from outside. It is a shared helper used by all four public procedures to avoid repeating the same lookup + error check in each one. |
| 42 | `if not PRHeader.Get(RequestNo) then Error(...)` | `Record.Get()` returns `false` if no record with that key exists. `Error()` immediately stops execution and sends a 400 response to the API caller with the message text. |

---

### Status Transition Rules (enforced by CU50000)

| Endpoint | Body fields | Required current status | New status |
|----------|-------------|------------------------|------------|
| `submitRequests` | `requestNo` | Draft | Submitted |
| `approveRequests` | `requestNo` | Submitted | Approved |
| `rejectRequests` | `requestNo`, `rejectionReason` | Submitted | Rejected |
| `resetDraftRequests` | `requestNo` | Submitted or Rejected | Draft |

Rule violations → AL `Error()` → BC returns HTTP 400 with the error message in the response body.

---

## Category 3 — Consume External API (AL: GET / POST / PUT)

### Goal
Call an external REST API from AL. Triggered automatically by `CU50000 PR Management` integration events. No Postman endpoint — this runs server-side inside BC.

### Files
```
src/Tables/T50010_PRAPISetup.Table.al
src/Pages/P50012_PRAPISetup.Page.al
src/CodeUnits/CU50004_PRExternalAPIClient.Codeunit.al
```

---

### T50010 — PR API Setup

```al
table 50010 "PR API Setup"
{
    Caption = 'PR API Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; "Base URL"; Text[250]) { Caption = 'Base URL'; }
        field(3; "API Key"; Text[250])
        {
            Caption = 'API Key';
            ExtendedDatatype = Masked;
        }
        field(4; "Enabled"; Boolean) { Caption = 'Enabled'; }
    }
    keys { key(PK; "Primary Key") { Clustered = true; } }
}
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `table 50010 "PR API Setup"` | A persistent configuration table. Unlike T50012, this one IS stored in the database permanently. It holds the URL and credentials for the external API. |
| 3 | `Caption = 'PR API Setup'` | The label shown in BC's UI (e.g. in search and on the setup page). |
| 4 | `DataClassification = CustomerContent` | Marks the whole table as containing customer data for GDPR compliance. The API Key field specifically contains sensitive credentials. |
| 7 | `field(1; "Primary Key"; Code[10])` | A `Code[10]` key that will always be stored as an empty string `''`. This makes the table a **singleton** — only one row can meaningfully exist, which is what you want for a configuration table. `CU50004` calls `Setup.Get('')` to retrieve it. |
| 8 | `field(2; "Base URL"; Text[250])` | The root URL of the external API (e.g. `https://external-erp.com/api`). `CU50004` appends `/purchaseRequests` or `/purchaseRequests/PR-0001` to this. |
| 9–12 | `field(3; "API Key"; Text[250]) { ExtendedDatatype = Masked; }` | Stores the API key or Bearer token for the external system. `ExtendedDatatype = Masked` tells BC to display this field as `••••••••` in all UI pages — it is never shown in plain text. |
| 13 | `field(4; "Enabled"; Boolean)` | A master on/off switch. `CU50004` checks this first in every procedure — if `false`, it exits silently without making any HTTP call. Useful during testing or maintenance. |
| 15 | `keys { key(PK; "Primary Key") { Clustered = true; } }` | Standard primary key definition. `Clustered = true` is required on every table's first key in BC. |

---

### CU50004 — PR External API Client

#### GET — Check if record exists externally
```al
procedure GetExternalRequest(RequestNo: Code[20]): Text
var
    Client: HttpClient;
    Response: HttpResponseMessage;
    ResponseText: Text;
    Setup: Record "PR API Setup";
begin
    if not Setup.Get('') or not Setup.Enabled then exit('DISABLED');

    Client.DefaultRequestHeaders().Add('X-API-Key', Setup."API Key");

    if not Client.Get(Setup."Base URL" + '/purchaseRequests/' + RequestNo, Response) then
        Error('GET failed: cannot reach %1', Setup."Base URL");

    if Response.HttpStatusCode() = 404 then exit('NOT_FOUND');

    if not Response.IsSuccessStatusCode() then
        Error('GET returned HTTP %1', Response.HttpStatusCode());

    Response.Content().ReadAs(ResponseText);
    exit(ResponseText);
end;
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `procedure GetExternalRequest(RequestNo: Code[20]): Text` | Returns a `Text` value so the caller can act on the result. Possible return values: `'DISABLED'` (integration off), `'NOT_FOUND'` (record does not exist externally), or the raw JSON body of the external record. |
| 3 | `Client: HttpClient` | AL's built-in HTTP client. Used to send outbound HTTP requests from BC to external systems. |
| 4 | `Response: HttpResponseMessage` | Holds the full HTTP response received from the external server — status code, headers, and body. |
| 5 | `ResponseText: Text` | Buffer to hold the response body as a plain text string after reading it. |
| 6 | `Setup: Record "PR API Setup"` | Local variable to load the singleton configuration row. |
| 8 | `if not Setup.Get('') or not Setup.Enabled then exit('DISABLED')` | Two checks in one line. `Setup.Get('')` tries to load the config row with key `''`. If no row exists (not configured yet) OR if `Enabled = false`, the procedure returns `'DISABLED'` immediately — no HTTP call is made. This prevents errors when the feature is not yet set up. |
| 10 | `Client.DefaultRequestHeaders().Add('X-API-Key', Setup."API Key")` | Adds an `X-API-Key` header to every request sent by this `Client` instance. The external API uses this to authenticate BC as a trusted caller. |
| 12–13 | `if not Client.Get(URL, Response) then Error(...)` | `HttpClient.Get()` sends the HTTP GET request and returns `false` if there was a network-level failure (e.g. server unreachable, DNS failure). Note: HTTP 4xx/5xx responses are NOT network failures — they still return `true` here. The `Error()` handles only transport failures. |
| 15 | `if Response.HttpStatusCode() = 404 then exit('NOT_FOUND')` | HTTP 404 means the external system does not have this record yet. This is a valid, expected condition (not an error). Returning `'NOT_FOUND'` lets the caller (`PostExternalRequest`) know it needs to create the record instead of updating it. |
| 17–18 | `if not Response.IsSuccessStatusCode() then Error(...)` | `IsSuccessStatusCode()` returns `true` for HTTP 200–299. Any other code (400, 401, 500, etc.) triggers this error, which surfaces to the BC user as an AL error message. |
| 20 | `Response.Content().ReadAs(ResponseText)` | Reads the HTTP response body into the `ResponseText` variable. `.Content()` returns an `HttpContent` object; `.ReadAs()` extracts it as a plain text string. |
| 21 | `exit(ResponseText)` | Returns the raw JSON body to the caller. |

---

#### POST — Push new request to external system
```al
procedure PostExternalRequest(var PRHeader: Record "Purchase Request Header")
var
    Client: HttpClient;
    Request: HttpRequestMessage;
    Response: HttpResponseMessage;
    Content: HttpContent;
    Headers: HttpHeaders;
    Setup: Record "PR API Setup";
    JsonBody: Text;
begin
    if not Setup.Get('') or not Setup.Enabled then exit;
    if GetExternalRequest(PRHeader."No.") <> 'NOT_FOUND' then exit; // already synced

    JsonBody := BuildHeaderJson(PRHeader);

    Content.WriteFrom(JsonBody);
    Content.GetHeaders(Headers);
    Headers.Remove('Content-Type');
    Headers.Add('Content-Type', 'application/json');

    Request.Method('POST');
    Request.SetRequestUri(Setup."Base URL" + '/purchaseRequests');
    Request.Content(Content);
    Client.DefaultRequestHeaders().Add('X-API-Key', Setup."API Key");

    if not Client.Send(Request, Response) then
        Error('POST failed: cannot reach external API.');
    if not Response.IsSuccessStatusCode() then
        Error('POST returned HTTP %1 for %2.', Response.HttpStatusCode(), PRHeader."No.");
end;
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `procedure PostExternalRequest(var PRHeader: Record "Purchase Request Header")` | Takes the PR header by reference. No return value needed — success is assumed if no error is raised. Called from the `OnAfterSubmitRequest` event subscriber. |
| 3 | `Request: HttpRequestMessage` | Unlike `HttpClient.Get()`, for POST/PUT you need to manually build the full request message — method, URL, headers, body — and pass it to `Client.Send()`. |
| 5 | `Content: HttpContent` | Represents the HTTP request body. You write the JSON string into this object. |
| 6 | `Headers: HttpHeaders` | A reference to the headers collection of the `Content` object. Needed to set `Content-Type`. |
| 11 | `if not Setup.Get('') or not Setup.Enabled then exit` | Same guard as in `GetExternalRequest`. `exit` with no value is valid here because the procedure returns nothing. |
| 12 | `if GetExternalRequest(PRHeader."No.") <> 'NOT_FOUND' then exit` | Calls the GET procedure first as an idempotency check. If the record already exists externally (returned something other than `'NOT_FOUND'`), there is no need to POST it again. This prevents duplicate creation if the event fires twice. |
| 14 | `JsonBody := BuildHeaderJson(PRHeader)` | Calls the local helper (explained below) to build a JSON string from the PR header fields. |
| 16 | `Content.WriteFrom(JsonBody)` | Writes the JSON string into the `HttpContent` body object. After this call, `Content` holds the raw bytes of the JSON. |
| 17 | `Content.GetHeaders(Headers)` | Retrieves a reference to the `Content` object's header collection so we can modify `Content-Type`. |
| 18 | `Headers.Remove('Content-Type')` | `HttpContent` defaults to `Content-Type: text/plain`. We must remove this default before adding our own. BC raises an error if you try to `Add` a header that already exists. |
| 19 | `Headers.Add('Content-Type', 'application/json')` | Sets the correct content type. Without this, the external API may reject the request or misparse the body. |
| 21 | `Request.Method('POST')` | Sets the HTTP verb to POST. This is how `HttpRequestMessage` knows to send a creation request rather than a retrieval. |
| 22 | `Request.SetRequestUri(Setup."Base URL" + '/purchaseRequests')` | Builds the full URL. `Setup."Base URL"` is `https://external-api.com/api`, resulting in `https://external-api.com/api/purchaseRequests`. |
| 23 | `Request.Content(Content)` | Attaches the body to the request message. Without this, the POST would be sent with an empty body. |
| 24 | `Client.DefaultRequestHeaders().Add('X-API-Key', ...)` | Adds the API key authentication header to the client (applies to all requests sent by this `Client` instance). |
| 26–27 | `if not Client.Send(Request, Response) then Error(...)` | `Client.Send()` is the generic method used for POST, PUT, PATCH, DELETE — unlike `Client.Get()` which is a convenience shortcut. Returns `false` only on transport failure. |
| 28–29 | `if not Response.IsSuccessStatusCode() then Error(...)` | Checks the HTTP status code. If the external API returns 400, 401, 409, 500, etc., this error surfaces to the BC user. |

---

#### PUT — Update status in external system
```al
procedure PutExternalRequestStatus(var PRHeader: Record "Purchase Request Header")
var
    Client: HttpClient;
    Request: HttpRequestMessage;
    Response: HttpResponseMessage;
    Content: HttpContent;
    Headers: HttpHeaders;
    Setup: Record "PR API Setup";
    JsonBody: Text;
begin
    if not Setup.Get('') or not Setup.Enabled then exit;

    JsonBody := StrSubstNo(
        '{"status":"%1","approvedBy":"%2","approvalDate":"%3","rejectionReason":"%4"}',
        Format(PRHeader.Status),
        PRHeader."Approved By",
        Format(PRHeader."Approval Date", 0, '<Year4>-<Month,2>-<Day,2>'),
        PRHeader."Rejection Reason"
    );

    Content.WriteFrom(JsonBody);
    Content.GetHeaders(Headers);
    Headers.Remove('Content-Type');
    Headers.Add('Content-Type', 'application/json');

    Request.Method('PUT');
    Request.SetRequestUri(Setup."Base URL" + '/purchaseRequests/' + PRHeader."No.");
    Request.Content(Content);
    Client.DefaultRequestHeaders().Add('X-API-Key', Setup."API Key");

    if not Client.Send(Request, Response) then
        Error('PUT failed: cannot reach external API.');
    if not Response.IsSuccessStatusCode() then
        Error('PUT returned HTTP %1 for %2.', Response.HttpStatusCode(), PRHeader."No.");
end;
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `procedure PutExternalRequestStatus(...)` | Called by both `OnAfterApproveRequest` and `OnAfterRejectRequest` events. The same procedure handles both because the JSON payload is built from `PRHeader` fields — BC has already updated `Status`, `Approved By`, `Approval Date`, and `Rejection Reason` on the record before the event fires. |
| 12–17 | `JsonBody := StrSubstNo(...)` | Builds the JSON string inline using `StrSubstNo`. `%1`–`%4` are positional placeholders replaced by the values that follow. This is simpler than creating a `JsonObject` for a small fixed-structure payload. |
| 13 | `Format(PRHeader.Status)` | Converts the `PR Status` enum value to its string caption (e.g. `Approved`, `Rejected`). Without `Format()`, AL would output the integer ordinal (0, 1, 2, 3). |
| 15 | `Format(PRHeader."Approval Date", 0, '<Year4>-<Month,2>-<Day,2>')` | Formats the BC `Date` field into ISO 8601 format (`2026-03-26`). The format string `<Year4>-<Month,2>-<Day,2>` pads month and day with leading zeros. Without a format string, BC would output locale-specific date formats like `26/03/26` which most external APIs cannot parse. |
| 24 | `Request.Method('PUT')` | Sets the HTTP verb to PUT. By REST convention, PUT **replaces** the entire resource at the target URL, which is correct here — we are updating the full status snapshot of the record in the external system. |
| 25 | `Request.SetRequestUri(... + '/purchaseRequests/' + PRHeader."No.")` | The URL includes the PR number (e.g. `.../purchaseRequests/PR-0001`). PUT targets a specific existing resource by its identifier — unlike POST which targets a collection. |

---

#### BuildHeaderJson (local helper)
```al
local procedure BuildHeaderJson(var PRHeader: Record "Purchase Request Header"): Text
var
    JObj: JsonObject;
    Result: Text;
begin
    JObj.Add('requestNo', PRHeader."No.");
    JObj.Add('description', PRHeader.Description);
    JObj.Add('requesterId', PRHeader."Requester ID");
    JObj.Add('requestDate', Format(PRHeader."Request Date", 0, '<Year4>-<Month,2>-<Day,2>'));
    JObj.Add('totalAmount', PRHeader."Total Amount");
    JObj.WriteTo(Result);
    exit(Result);
end;
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `local procedure BuildHeaderJson(...)` | `local` makes this procedure private — only callable within `CU50004`. It is a helper used only by `PostExternalRequest`. |
| 3 | `JObj: JsonObject` | AL's built-in JSON object type. It represents a `{ }` JSON object and handles proper JSON escaping of strings automatically — something `StrSubstNo` cannot do (special characters like `"` or `\` in field values would break the string). |
| 6–10 | `JObj.Add('key', value)` | Each call adds one key-value pair to the JSON object. AL's `JsonObject.Add()` accepts `Text`, `Decimal`, `Integer`, `Boolean`, and other types and serialises them correctly (strings get quotes, decimals become numbers, etc.). |
| 9 | `Format(PRHeader."Request Date", 0, '<Year4>-<Month,2>-<Day,2>')` | Converts the BC `Date` to ISO 8601 string format. `JsonObject.Add()` does not accept a `Date` type directly — it must be converted to `Text` first. |
| 11 | `JObj.WriteTo(Result)` | Serialises the entire `JsonObject` into the `Result` text variable as a valid JSON string: `{"requestNo":"PR-0001","description":"...","requesterId":"ADMIN","requestDate":"2026-03-26","totalAmount":1500}`. |
| 12 | `exit(Result)` | Returns the JSON string to the calling procedure (`PostExternalRequest`), which then writes it into the HTTP request body. |

---

### Event Wiring — Add to CU50001 PR Event Subscriber

```al
[EventSubscriber(ObjectType::Codeunit, Codeunit::"PR Management", 'OnAfterSubmitRequest', '', false, false)]
local procedure OnAfterSubmit_External(var PRHeader: Record "Purchase Request Header")
var
    APIClient: Codeunit "PR External API Client";
begin
    APIClient.PostExternalRequest(PRHeader); // POST → create in external system
end;

[EventSubscriber(ObjectType::Codeunit, Codeunit::"PR Management", 'OnAfterApproveRequest', '', false, false)]
local procedure OnAfterApprove_External(var PRHeader: Record "Purchase Request Header")
var
    APIClient: Codeunit "PR External API Client";
begin
    APIClient.PutExternalRequestStatus(PRHeader); // PUT → update status externally
end;

[EventSubscriber(ObjectType::Codeunit, Codeunit::"PR Management", 'OnAfterRejectRequest', '', false, false)]
local procedure OnAfterReject_External(var PRHeader: Record "Purchase Request Header")
var
    APIClient: Codeunit "PR External API Client";
begin
    APIClient.PutExternalRequestStatus(PRHeader); // PUT → update status externally
end;
```

**Line-by-line explanation:**

| Line | Code | Explanation |
|------|------|-------------|
| 1 | `[EventSubscriber(ObjectType::Codeunit, Codeunit::"PR Management", 'OnAfterSubmitRequest', '', false, false)]` | This attribute registers the procedure below as a listener for the `OnAfterSubmitRequest` event declared in `CU50000`. BC automatically calls this procedure every time `CU50000.SubmitRequest()` fires that event — no manual wiring needed. |
| — | `ObjectType::Codeunit` | Tells BC the event source is a Codeunit object (as opposed to a Table, Page, etc.). |
| — | `Codeunit::"PR Management"` | Identifies the specific codeunit that publishes the event (CU50000). |
| — | `'OnAfterSubmitRequest'` | The exact name of the `[IntegrationEvent]` procedure in CU50000. Must match exactly (case-sensitive). |
| — | `''` (4th parameter) | Element name — used for table/page event filtering. Empty string means "apply to all". |
| — | `false, false` | First `false`: do not skip the subscriber if the event publisher is missing. Second `false`: do not skip on missing return value. Both are standard defaults. |
| 2 | `local procedure OnAfterSubmit_External(...)` | `local` makes this subscriber private to `CU50001`. The procedure name can be anything — BC identifies subscribers by the attribute, not the name. The `_External` suffix distinguishes this from the existing `OnAfterSubmit` subscriber already in `CU50001`. |
| 5 | `APIClient.PostExternalRequest(PRHeader)` | Triggers the outbound POST to the external system. If the setup is disabled or missing, `CU50004` exits silently — no error propagates back to the user who just submitted the PR. |
| 9–15 | `OnAfterApprove_External` / `OnAfterReject_External` | Both call `PutExternalRequestStatus()` with the same procedure. By the time these events fire, `PRHeader.Status`, `Approved By`, `Approval Date`, and `Rejection Reason` have already been written to the database by `CU50000` — so `CU50004` always reads the latest, correct values. |

---

## Postman Collection — Full Reference

### Collection Variables
```
base_url  = http://localhost:7048/BC260/api/bslink/purchaserequest/v1.0
```

### Auth (all requests inherit from collection)
```
Type       : NTLM Authentication
Username   : ENNAKI
Password   : ••••••••••
Domain     : DESKTOP-8FCEQ15
Workstation: localhost
```

### Endpoints

| # | Category | Method | URL | Body |
|---|----------|--------|-----|------|
| 1 | Cat.1 | GET | `{{base_url}}/purchaseRequests` | — |
| 2 | Cat.1 | GET | `{{base_url}}/purchaseRequests({{systemId}})` | — |
| 3 | Cat.1 | POST | `{{base_url}}/purchaseRequests` | `{"description":"IT Equipment"}` |
| 4 | Cat.1 | PATCH | `{{base_url}}/purchaseRequests({{systemId}})` | `{"description":"Updated"}` + `If-Match: *` |
| 5 | Cat.1 | DELETE | `{{base_url}}/purchaseRequests({{systemId}})` | — + `If-Match: *` |
| 6 | Cat.1 | POST | `{{base_url}}/purchaseRequests({{id}})/purchaseRequestLines` | `{"itemNo":"ITEM001","quantity":3}` |
| 7 | Cat.2 | POST | `{{base_url}}/submitRequests` | `{"requestNo":"PR-0001"}` |
| 8 | Cat.2 | POST | `{{base_url}}/approveRequests` | `{"requestNo":"PR-0001"}` |
| 9 | Cat.2 | POST | `{{base_url}}/rejectRequests` | `{"requestNo":"PR-0001","rejectionReason":"Over budget"}` |
| 10 | Cat.2 | POST | `{{base_url}}/resetDraftRequests` | `{"requestNo":"PR-0001"}` |

> Cat.3 has no Postman endpoint — triggered internally by BC events on Submit/Approve/Reject.

---

## Complete File Structure

```
src/
├── APIs/                                              ← NEW folder
│   ├── AP50006_PurchaseRequestAPI.Page.al             Cat.1 Header CRUD
│   ├── AP50007_PurchaseRequestLineAPI.Page.al         Cat.1 Lines CRUD
│   ├── T50012_PRActionBuffer.Table.al                 Cat.2 Temp buffer
│   ├── AP50008_PRSubmitAPI.Page.al                    Cat.2 Submit action
│   ├── AP50009_PRApproveAPI.Page.al                   Cat.2 Approve action
│   ├── AP50010_PRRejectAPI.Page.al                    Cat.2 Reject action
│   └── AP50011_PRResetDraftAPI.Page.al                Cat.2 Reset action
├── Tables/
│   └── T50010_PRAPISetup.Table.al                     Cat.3 Config
├── Pages/
│   └── P50012_PRAPISetup.Page.al                      Cat.3 Config UI
└── CodeUnits/
    ├── CU50000_PRManagement.Codeunit.al               existing — unchanged
    ├── CU50001_PREventSubscriber.Codeunit.al          existing — add Cat.3 subscribers
    ├── CU50002_PRReadWriteLogic.Codeunit.al           Cat.1 validation logic
    ├── CU50003_PRStatusLogic.Codeunit.al              Cat.2 status transition logic
    └── CU50004_PRExternalAPIClient.Codeunit.al        Cat.3 HttpClient outbound
```

---

## Object ID Allocation (no conflicts)

| ID | Type | Name |
|----|------|------|
| 50002 | Codeunit | PR Read Write Logic |
| 50003 | Codeunit | PR Status Logic |
| 50004 | Codeunit | PR External API Client |
| 50006 | Page (API) | Purchase Request API |
| 50007 | Page (API) | Purchase Request Line API |
| 50008 | Page (API) | PR Submit API |
| 50009 | Page (API) | PR Approve API |
| 50010 | Page (API) | PR Reject API |
| 50011 | Page (API) | PR Reset Draft API |
| 50012 | Page | PR API Setup |
| 50010 | Table | PR API Setup |
| 50012 | Table | PR Action Buffer |

> **ID collision notice:** Tables 50010/50012 share IDs with Pages 50010/50012 — this is allowed in AL (different object types use separate ID spaces). No conflict exists.

---

## Implementation Order

1. `T50010_PRAPISetup` + `P50012_PRAPISetup` — config first, needed by Cat.3
2. `AP50006` + `AP50007` — Cat.1 pages, test GET immediately in Postman
3. `CU50002_PRReadWriteLogic` — add insert/delete validation to Cat.1 pages
4. `T50012_PRActionBuffer` — temp table needed by Cat.2 pages
5. `CU50003_PRStatusLogic` — Cat.2 business logic
6. `AP50008`–`AP50011` — Cat.2 action pages, test Submit→Approve lifecycle in Postman
7. `CU50004_PRExternalAPIClient` — Cat.3, use `https://httpbin.org/post` as mock external URL for testing
8. Add Cat.3 event subscribers to `CU50001`
