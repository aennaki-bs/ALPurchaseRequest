# 📘 Learning Dynamics 365 Business Central Development From Scratch
### Complete Study Guide — AL Language & BC Extension Development

> **Based on:** Steve Endow's YouTube Series "Learning Dynamics 365 Business Central Development From Scratch"  
> **Author of Series:** Steve Endow (Microsoft MVP)  
> **Level:** Absolute Beginner → Intermediate  
> **Language:** AL (Application Language)  
> **Tool:** Visual Studio Code + AL Extension  

---

## 🗺️ Table of Contents

1. [What is Dynamics 365 Business Central?](#1-what-is-dynamics-365-business-central)
2. [Setting Up the Development Environment](#2-setting-up-the-development-environment)
3. [Understanding the AL Language](#3-understanding-the-al-language)
4. [Your First Extension](#4-your-first-extension)
5. [Project Settings and Structure](#5-project-settings-and-structure)
6. [Tables — The Foundation of Data](#6-tables--the-foundation-of-data)
7. [Pages — The User Interface](#7-pages--the-user-interface)
8. [Codeunits — Business Logic](#8-codeunits--business-logic)
9. [Reports — Data Output](#9-reports--data-output)
10. [Extending Existing Objects](#10-extending-existing-objects)
11. [Variables, Data Types & Operators](#11-variables-data-types--operators)
12. [Control Structures (IF, CASE, Loops)](#12-control-structures-if-case-loops)
13. [Procedures and Functions](#13-procedures-and-functions)
14. [Working with Records](#14-working-with-records)
15. [Events and Subscribers](#15-events-and-subscribers)
16. [Docker & BC Containers](#16-docker--bc-containers)
17. [Publishing & Deploying Extensions](#17-publishing--deploying-extensions)
18. [Key AL Concepts Cheat Sheet](#18-key-al-concepts-cheat-sheet)
19. [Glossary](#19-glossary)
20. [Practice Exercises](#20-practice-exercises)

---

## 1. What is Dynamics 365 Business Central?

### Overview
**Microsoft Dynamics 365 Business Central (BC)** is an all-in-one ERP (Enterprise Resource Planning) solution for small and medium businesses. It handles:

- 📊 **Finance & Accounting** — General Ledger, Accounts Payable/Receivable
- 🛒 **Sales & Purchasing** — Orders, Invoices, Quotes
- 📦 **Inventory & Warehouse** — Stock management, locations
- 🏭 **Manufacturing** — Production orders, BOM
- 🚚 **Supply Chain** — Requisitions, transfers

### History (Important Context)
```
Navision → Dynamics NAV → Dynamics 365 Business Central
```
- The language was **C/AL** (C-like Application Language) in Dynamics NAV
- In Business Central, the language became **AL** (Application Language)
- The old development was done in the **Classic Client / RTC** (Role Tailored Client)
- Now everything is developed as **Extensions** using **VS Code + AL**

### Cloud vs. On-Premise
| Feature | Cloud (SaaS) | On-Premise |
|--------|--------------|------------|
| Hosting | Microsoft servers | Your servers |
| Updates | Automatic | Manual |
| Extensions | Required (no base code changes) | More flexibility |
| Cost | Subscription | License + infrastructure |

> 💡 **Key Takeaway:** As a developer, you CANNOT modify BC's base code. Instead, you write **Extensions** that customize and add to the base application.

---

## 2. Setting Up the Development Environment

### What You Need
1. **Visual Studio Code** — Free code editor from Microsoft
2. **AL Language Extension** — Install from VS Code marketplace
3. **Business Central Sandbox** — A test environment
4. **Docker** (optional but recommended) — Run BC locally in containers

### Step-by-Step Setup

#### Step 1 — Install VS Code
Download from: https://code.visualstudio.com/

#### Step 2 — Install the AL Extension
1. Open VS Code
2. Press `Ctrl+Shift+X` to open Extensions
3. Search for **"AL Language"** by Microsoft
4. Click Install

#### Step 3 — Get a BC Sandbox
**Option A: Online Sandbox (Easiest)**
- Go to https://businesscentral.dynamics.com
- Sign in with a Microsoft account
- Click the gear icon → Select **Start Sandbox**

**Option B: Docker Container (Local)**
```powershell
# Install BcContainerHelper PowerShell module
Install-Module BcContainerHelper -Force

# Create a BC container
New-BcContainer `
  -accept_eula `
  -containerName "myBCContainer" `
  -imageName "mcr.microsoft.com/businesscentral/sandbox" `
  -auth NavUserPassword `
  -updateHosts
```

#### Step 4 — Connect VS Code to BC
When you create a new AL project, VS Code asks you to set up a `launch.json` file. This file tells VS Code where to deploy your extension:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "al",
      "request": "launch",
      "name": "Your own server",
      "server": "https://businesscentral.dynamics.com",
      "serverInstance": "BC",
      "authentication": "AAD",
      "startupObjectId": 22,
      "startupObjectType": "Page",
      "tenant": "your-tenant-id"
    }
  ]
}
```

---

## 3. Understanding the AL Language

### What is AL?
AL is a **domain-specific programming language** created by Microsoft specifically for Business Central. It's similar to Pascal in syntax.

### Key Characteristics
- **Strongly typed** — every variable has a declared type
- **Object-based** — code is organized in objects (Tables, Pages, Codeunits, etc.)
- **Event-driven** — you respond to things happening in the system
- **Extension-based** — you extend, not modify, existing objects

### Basic Syntax Rules
```al
// Single-line comment
/* Multi-line
   comment */

// Statements end with semicolon (sometimes optional)
MyVariable := 'Hello';

// String literals use single quotes
Name := 'Marwan';

// Comparison uses = (not ==)
if Name = 'Marwan' then
    Message('Hello, Marwan!');
```

### AL vs Other Languages Comparison

| Concept | AL | C# | JavaScript |
|---------|----|----|------------|
| Assign | `:=` | `=` | `=` |
| Compare | `=` | `==` | `===` |
| Not equal | `<>` | `!=` | `!==` |
| String | Single quotes `'` | Double quotes `"` | Both |
| Null | `''` or `0` | `null` | `null` |
| Boolean | `true` / `false` | `true` / `false` | `true` / `false` |

---

## 4. Your First Extension

### Creating a New AL Project
1. In VS Code, press `Ctrl+Shift+P`
2. Type: `AL: Go!`
3. Choose your BC version
4. Choose your server

This creates a sample `HelloWorld.al` file.

### Anatomy of a Basic AL File
```al
pageextension 50100 CustomerListExt extends "Customer List"
{
    trigger OnOpenPage()
    begin
        Message('Hello, Business Central!');
    end;
}
```

Let's break this down:
- `pageextension` — the **object type**
- `50100` — a unique **object ID** (50000-99999 range is for custom objects)
- `CustomerListExt` — the **name** you give your object
- `extends "Customer List"` — which BC object you are extending
- `trigger OnOpenPage()` — a **trigger** that fires when the page opens
- `begin...end` — code block (like `{ }` in other languages)
- `Message(...)` — a built-in function to show a popup message

### Deploying Your Extension
Press `F5` in VS Code (or `Ctrl+F5` to deploy without debugging). This publishes your extension to the BC environment.

> ⚠️ **Common Error:** If you get "Download Symbols" error, go to `Ctrl+Shift+P` → `AL: Download Symbols` first.

---

## 5. Project Settings and Structure

### The `app.json` File
Every AL project has an `app.json` that defines the extension:

```json
{
  "id": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "name": "My First Extension",
  "publisher": "Marwan",
  "version": "1.0.0.0",
  "brief": "Short description",
  "description": "Full description",
  "privacyStatement": "",
  "EULA": "",
  "help": "",
  "url": "",
  "logo": "",
  "dependencies": [
    {
      "id": "63ca2fa4-4f03-4f2b-a480-172fef340d3f",
      "publisher": "Microsoft",
      "name": "System Application",
      "version": "20.0.0.0"
    }
  ],
  "platform": "20.0.0.0",
  "application": "20.0.0.0",
  "idRanges": [
    {
      "from": 50100,
      "to": 50149
    }
  ],
  "runtime": "10.0"
}
```

### Project Folder Structure (Best Practice)
```
MyExtension/
├── app.json              ← Extension metadata
├── launch.json           ← Server connection settings
├── .vscode/
├── src/
│   ├── Tables/
│   │   └── MyTable.Table.al
│   ├── Pages/
│   │   └── MyPage.Page.al
│   ├── Codeunits/
│   │   └── MyCodeunit.Codeunit.al
│   ├── Reports/
│   │   └── MyReport.Report.al
│   └── TableExtensions/
│       └── CustomerExt.TableExt.al
└── Translations/
    └── MyExtension.g.xlf
```

### Object ID Ranges
- `1 - 49,999` — Microsoft reserved (base app)
- `50,000 - 99,999` — Custom/partner objects ✅ Use these!
- `100,000+` — AppSource apps (need a license range from Microsoft)

---

## 6. Tables — The Foundation of Data

### What is a Table?
A **Table** is where data is stored in Business Central. Every piece of data (customers, items, orders) lives in a table. Tables correspond directly to database tables in SQL Server.

### Creating a Table
```al
table 50100 "My Student Table"
{
    Caption = 'Student';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            DataClassification = CustomerContent;
        }
        field(3; Age; Integer)
        {
            Caption = 'Age';
            DataClassification = CustomerContent;
            MinValue = 0;
            MaxValue = 150;
        }
        field(4; "Birth Date"; Date)
        {
            Caption = 'Birth Date';
            DataClassification = CustomerContent;
        }
        field(5; Active; Boolean)
        {
            Caption = 'Active';
            DataClassification = CustomerContent;
            InitValue = true;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;  // Primary key
        }
        key(NameKey; Name)
        {
            // Secondary key (index)
        }
    }

    trigger OnInsert()
    begin
        // Runs before a new record is inserted
    end;

    trigger OnModify()
    begin
        // Runs before a record is modified
    end;

    trigger OnDelete()
    begin
        // Runs before a record is deleted
    end;
}
```

### Important Field Types

| Type | Description | Example |
|------|-------------|---------|
| `Code[n]` | Uppercase string, max n chars | `Code[20]` for IDs |
| `Text[n]` | Any string, max n chars | `Text[100]` for names |
| `Integer` | Whole number | Age, Quantity |
| `Decimal` | Decimal number | Price, Amount |
| `Boolean` | True or False | Active, Posted |
| `Date` | Calendar date | Posting Date |
| `DateTime` | Date + time | Creation DateTime |
| `Option` | Enumerated values | Status: Open,Closed |
| `Enum` | Modern option type | Better than Option |
| `Blob` | Binary data | Images, files |
| `RecordId` | Reference to a record | Links |

### DataClassification — REQUIRED!
Every field MUST have a `DataClassification`. This is for GDPR compliance:

| Value | Meaning |
|-------|---------|
| `CustomerContent` | Content entered by the customer (most common) |
| `SystemMetadata` | System-generated data |
| `EndUserIdentifiableInformation` | Personal data (name, email) |
| `AccountData` | Account-level data |
| `OrganizationIdentifiableInformation` | Company info |
| `ToBeClassified` | Placeholder (don't use in production!) |

### Table Extensions
You cannot modify Microsoft's tables. Instead, you **extend** them:

```al
tableextension 50100 "Customer Table Ext" extends Customer
{
    fields
    {
        field(50100; "Customer Category"; Code[20])
        {
            Caption = 'Category';
            DataClassification = CustomerContent;
            TableRelation = "My Category Table";
        }
    }
}
```

---

## 7. Pages — The User Interface

### What is a Page?
A **Page** is what users see and interact with. BC has no traditional "forms" — everything is a Page. Pages are rendered in the Web Client, Windows Client, Mobile apps, etc.

### Page Types

| Type | Description | When to Use |
|------|-------------|-------------|
| `Card` | Single record view | Customer Card, Item Card |
| `List` | Multiple records in rows | Customer List, Item List |
| `ListPart` | A list embedded in another page | Subpage on a card |
| `CardPart` | A card embedded in another page | FactBox |
| `Document` | Header + Lines | Sales Order, Purchase Order |
| `Worksheet` | Grid-like entry | Journal lines |
| `RoleCenter` | Dashboard/Home page | User's home page |
| `ConfirmationDialog` | Yes/No prompt | Confirmation |
| `NavigatePage` | Wizard | Multi-step form |

### Creating a Card Page
```al
page 50100 "Student Card"
{
    PageType = Card;
    SourceTable = "My Student Table";
    Caption = 'Student Card';
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the student number.';
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the student name.';
                }
                field(Age; Rec.Age)
                {
                    ApplicationArea = All;
                }
                field(Active; Rec.Active)
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            // Add FactBoxes here
        }
    }

    actions
    {
        area(Processing)
        {
            action(SendEmail)
            {
                Caption = 'Send Email';
                ApplicationArea = All;
                Image = Email;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    Message('Email sent to %1!', Rec.Name);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        // Runs when a new record is started
    end;
}
```

### Creating a List Page
```al
page 50101 "Student List"
{
    PageType = List;
    SourceTable = "My Student Table";
    Caption = 'Students';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Student Card";  // Links to Card page

    layout
    {
        area(Content)
        {
            repeater(Students)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(Age; Rec.Age)
                {
                    ApplicationArea = All;
                }
                field(Active; Rec.Active)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}
```

### Page Extensions
```al
pageextension 50100 "Customer Card Ext" extends "Customer Card"
{
    layout
    {
        addafter(Name)
        {
            field("Customer Category"; Rec."Customer Category")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addafter("&Customer")
        {
            action(MyAction)
            {
                Caption = 'My Custom Action';
                ApplicationArea = All;
                Image = Sparkle;
                trigger OnAction()
                begin
                    Message('Custom action triggered!');
                end;
            }
        }
    }
}
```

---

## 8. Codeunits — Business Logic

### What is a Codeunit?
A **Codeunit** is a container for business logic — functions, procedures, and code that don't belong to a specific table or page. Think of it like a **class** in C# or a **service** in other frameworks.

### Creating a Codeunit
```al
codeunit 50100 "Student Management"
{
    // Procedure accessible from outside
    procedure EnrollStudent(StudentNo: Code[20]; CourseName: Text[100])
    var
        Student: Record "My Student Table";
    begin
        if not Student.Get(StudentNo) then
            Error('Student %1 not found!', StudentNo);

        if not Student.Active then
            Error('Student %1 is not active!', StudentNo);

        // Enrollment logic here
        Message('Student %1 enrolled in %2!', Student.Name, CourseName);
    end;

    // Local procedure - only callable within this codeunit
    local procedure ValidateAge(Age: Integer): Boolean
    begin
        exit(Age >= 18);
    end;

    // Function that returns a value
    procedure GetStudentCount(): Integer
    var
        Student: Record "My Student Table";
    begin
        Student.SetRange(Active, true);
        exit(Student.Count());
    end;
}
```

### Calling a Codeunit
```al
// From a page trigger or another codeunit:
var
    StudentMgmt: Codeunit "Student Management";
begin
    StudentMgmt.EnrollStudent('S001', 'AL Programming 101');
end;
```

### Codeunit Triggers
```al
codeunit 50101 "My Startup Codeunit"
{
    // This trigger fires when the codeunit is called directly
    trigger OnRun()
    begin
        Message('Codeunit is running!');
    end;
}

// To run it:
// Codeunit.Run(Codeunit::"My Startup Codeunit");
```

---

## 9. Reports — Data Output

### What is a Report?
A **Report** in BC is used to display and print data. It can generate PDFs, Word documents, or Excel files. Reports have a **data model** (what data to fetch) and a **layout** (how to display it).

### Creating a Basic Report
```al
report 50100 "Student List Report"
{
    Caption = 'Student List';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Student; "My Student Table")
        {
            DataItemTableView = sorting("No.") where(Active = const(true));
            RequestFilterFields = "No.", Name;

            column(StudentNo; "No.") { }
            column(StudentName; Name) { }
            column(StudentAge; Age) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(ShowInactive; ShowInactive)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Inactive';
                    }
                }
            }
        }
    }

    var
        ShowInactive: Boolean;
}
```

### Report Layout Types
- **RDLC** — SQL Server Reporting Services layout (for complex reports with images, charts)
- **Word** — Microsoft Word layout (easier to design, end-users can modify)
- **Excel** — Excel layout (data analysis)

---

## 10. Extending Existing Objects

### The Extension Model Philosophy
> In Business Central, the golden rule is: **Never touch base code. Always extend.**

This means when you want to add functionality to a standard Customer Card, you don't modify the Customer Card — you create a `pageextension` that adds to it.

### Types of Extensions

```al
// 1. Extend a Table
tableextension 50100 "Customer Ext" extends Customer { }

// 2. Extend a Page
pageextension 50100 "Customer Card Ext" extends "Customer Card" { }

// 3. Extend a Report
reportextension 50100 "Sales Report Ext" extends "Standard Sales - Invoice" { }

// 4. Extend an Enum
enumextension 50100 "My Status Ext" extends "Item Status"
{
    value(50100; "On Order") { }
    value(50101; "Discontinued") { }
}
```

### Layout Modification Keywords
When extending pages, you can position your new fields:

```al
// Add after a field
addafter(Name) { field(...) { } }

// Add before a field
addbefore(Name) { field(...) { } }

// Add after a group
addafter(General) { group(...) { } }

// Modify an existing field property
modify(Name)
{
    Visible = false;
}

// Move a field
movefirst(group; FieldName);
movelast(group; FieldName);
```

---

## 11. Variables, Data Types & Operators

### Declaring Variables
```al
var
    // Simple types
    MyText: Text[100];
    MyCode: Code[20];
    MyInt: Integer;
    MyDecimal: Decimal;
    MyBool: Boolean;
    MyDate: Date;
    MyDateTime: DateTime;

    // Record variable (points to a table)
    CustomerRec: Record Customer;

    // Codeunit variable
    MyCodeunit: Codeunit "My Codeunit";

    // List / Array
    MyList: List of [Text[100]];
    MyArray: array[10] of Integer;
```

### Variable Scope
```al
// Global variables: declared at the top of the object, accessible everywhere
// Local variables: declared inside a procedure, accessible only there

procedure MyProcedure()
var
    LocalVar: Text[50];  // Local - only in this procedure
begin
    LocalVar := 'Local scope only';
end;
```

### Operators
```al
// Arithmetic
x := 10 + 5;    // Addition = 15
x := 10 - 5;    // Subtraction = 5
x := 10 * 5;    // Multiplication = 50
x := 10 / 5;    // Division = 2
x := 10 mod 3;  // Modulo = 1
x := 10 div 3;  // Integer division = 3

// Comparison
if x = y then ...        // Equal
if x <> y then ...       // Not equal
if x > y then ...        // Greater than
if x < y then ...        // Less than
if x >= y then ...       // Greater or equal
if x <= y then ...       // Less or equal

// Logical
if (x > 0) and (y > 0) then ...   // AND
if (x > 0) or (y > 0) then ...    // OR
if not Active then ...              // NOT

// String concatenation
FullName := FirstName + ' ' + LastName;

// StrSubstNo — Format strings
Message(StrSubstNo('Hello, %1! You are %2 years old.', Name, Age));
```

---

## 12. Control Structures (IF, CASE, Loops)

### IF Statement
```al
// Simple IF
if Age >= 18 then
    Message('Adult')
else
    Message('Minor');

// Multi-line IF (requires begin...end)
if Active then begin
    EnrollStudent();
    SendWelcomeEmail();
end else begin
    Message('Student is inactive');
end;

// IF with multiple conditions
if (Age >= 18) and (Active) and (Name <> '') then
    Message('Valid student');
```

### CASE Statement
```al
case Status of
    'OPEN':
        Message('Status is Open');
    'CLOSED':
        Message('Status is Closed');
    'PENDING':
        Message('Status is Pending');
    else
        Message('Unknown status: %1', Status);
end;
```

### Loops

#### FOR Loop
```al
// Count up
for i := 1 to 10 do
    Message('Number: %1', i);

// Count down
for i := 10 downto 1 do
    Message('Countdown: %1', i);
```

#### WHILE Loop
```al
i := 0;
while i < 10 do begin
    i += 1;
    Message('Count: %1', i);
end;
```

#### REPEAT...UNTIL Loop
```al
i := 0;
repeat
    i += 1;
until i >= 10;
// Runs at least once (checks condition AFTER each iteration)
```

---

## 13. Procedures and Functions

### Defining Procedures
```al
// Procedure — no return value
procedure GreetStudent(StudentName: Text[100])
begin
    Message('Hello, %1!', StudentName);
end;

// Function — returns a value (use exit())
procedure CalculateGrade(Score: Decimal): Text[10]
begin
    if Score >= 90 then
        exit('A')
    else if Score >= 80 then
        exit('B')
    else if Score >= 70 then
        exit('C')
    else
        exit('F');
end;

// Procedure with VAR parameter (pass by reference)
procedure IncrementAge(var Age: Integer)
begin
    Age += 1;
end;
```

### Access Modifiers
```al
// Public - can be called from anywhere
procedure PublicProcedure()
begin
end;

// Local - only within this object
local procedure LocalProcedure()
begin
end;

// Internal - within same extension
internal procedure InternalProcedure()
begin
end;
```

---

## 14. Working with Records

### The Record Variable
A `Record` variable in AL is like a cursor — it points to a table and lets you read/write data.

```al
var
    Customer: Record Customer;
    Item: Record Item;
begin
    // The Record variable always points to "the current record"
end;
```

### Basic CRUD Operations

#### READ — Get a Single Record
```al
// Get by primary key
if Customer.Get('C0001') then
    Message('Found: %1', Customer.Name)
else
    Message('Customer not found');
```

#### READ — Find Records with Filters
```al
var
    Customer: Record Customer;
begin
    // SetRange: exact match
    Customer.SetRange("Country/Region Code", 'MA');

    // SetFilter: flexible filter
    Customer.SetFilter(Name, 'A*');  // Names starting with A
    Customer.SetFilter(Balance, '>%1', 1000);  // Balance > 1000

    // Find first record
    if Customer.FindFirst() then begin
        repeat
            Message('Customer: %1', Customer.Name);
        until Customer.Next() = 0;
    end;

    // Count records
    Message('Count: %1', Customer.Count());
end;
```

#### CREATE — Insert a Record
```al
var
    Student: Record "My Student Table";
begin
    Student.Init();                    // Initialize with defaults
    Student."No." := 'S001';
    Student.Name := 'Marwan';
    Student.Age := 25;
    Student.Active := true;
    Student.Insert(true);              // true = run triggers
end;
```

#### UPDATE — Modify a Record
```al
var
    Student: Record "My Student Table";
begin
    if Student.Get('S001') then begin
        Student.Name := 'Marwan Updated';
        Student.Modify(true);          // true = run triggers
    end;
end;
```

#### DELETE — Remove a Record
```al
var
    Student: Record "My Student Table";
begin
    if Student.Get('S001') then
        Student.Delete(true);
end;
```

### Working with Rec and xRec
In page triggers and table triggers:
- `Rec` = the current record (with new values)
- `xRec` = the previous record (before changes)

```al
trigger OnModify()
begin
    // Check if Name changed
    if Rec.Name <> xRec.Name then
        Message('Name changed from %1 to %2', xRec.Name, Rec.Name);
end;
```

---

## 15. Events and Subscribers

### Why Events?
Events are the backbone of the extension model. Instead of modifying base code, you **subscribe** to events that fire at certain moments (e.g., "before posting a sales order").

### Types of Events
- **Integration Events** — Designed for external extensions to subscribe to
- **Business Events** — Significant business actions (post, ship, etc.)
- **Global Triggers** — System-level events (OnBeforeInsert, OnAfterModify, etc.)

### Publishing an Event (Creating your own)
```al
codeunit 50100 "Student Events"
{
    [IntegrationEvent(false, false)]
    procedure OnBeforeStudentEnroll(var Student: Record "My Student Table"; var IsHandled: Boolean)
    begin
        // Empty body - this is just the declaration
    end;

    [BusinessEvent(false)]
    procedure OnStudentEnrolled(StudentNo: Code[20]; CourseName: Text[100])
    begin
        // Empty body
    end;
}
```

### Subscribing to an Event
```al
codeunit 50101 "Student Event Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Student Events", 'OnBeforeStudentEnroll', '', false, false)]
    local procedure OnBeforeEnroll(var Student: Record "My Student Table"; var IsHandled: Boolean)
    begin
        if Student.Age < 16 then begin
            Error('Student must be at least 16 to enroll!');
            IsHandled := true;
        end;
    end;
}
```

### Subscribing to Base App Events (Common Use Case)
```al
codeunit 50102 "Sales Order Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostSalesDoc', '', false, false)]
    local procedure OnBeforePostSales(var SalesHeader: Record "Sales Header")
    begin
        // Run custom validation before every sales order is posted
        if SalesHeader."Your Custom Field" = '' then
            Error('Custom field must be filled before posting!');
    end;
}
```

---

## 16. Docker & BC Containers

### Why Docker for BC Development?
Docker lets you run a **local copy of Business Central** on your PC. This means:
- No need for an internet connection to test
- Faster publish/debug cycles
- Can create "clean" environments instantly
- Free for development use

### Key Concepts
- **Image** — A snapshot/template of BC (like an ISO file)
- **Container** — A running instance of an image
- **BcContainerHelper** — Microsoft's PowerShell module to manage BC containers

### Common BcContainerHelper Commands
```powershell
# Install/update BcContainerHelper
Install-Module BcContainerHelper -Force -AllowClobber

# List available BC images
Get-BcArtifactUrl -type sandbox -country us -version "" | Select-Object -Last 5

# Create a BC container
New-BcContainer `
  -accept_eula `
  -containerName "mydev" `
  -artifactUrl (Get-BcArtifactUrl -type sandbox -country us) `
  -auth NavUserPassword `
  -credential (Get-Credential) `
  -updateHosts `
  -includeAL

# Get container info
Get-BcContainerNavVersion -containerName "mydev"

# Remove a container
Remove-BcContainer -containerName "mydev"

# Publish extension to container
Publish-BcContainerApp `
  -containerName "mydev" `
  -appFile ".\MyExtension.app" `
  -skipVerification
```

---

## 17. Publishing & Deploying Extensions

### Building Your Extension
In VS Code: `Ctrl+Shift+B` or `Terminal → Run Build Task`

This creates an `.app` file (e.g., `Publisher_Name_1.0.0.0.app`)

### Deployment Methods

#### Method 1 — F5 (Debug Mode)
- Publishes directly to your sandbox
- Extension is unpublished when you stop debugging
- Best for: development and testing

#### Method 2 — Ctrl+F5 (Publish without debug)
- Installs extension permanently in sandbox
- Persists after VS Code closes

#### Method 3 — Upload via BC Admin Center
1. Go to BC → Settings (gear icon) → Extension Management
2. Click "Upload Extension"
3. Choose your `.app` file

#### Method 4 — PowerShell (for containers)
```powershell
Publish-BcContainerApp -containerName "mydev" -appFile ".\MyApp.app"
```

### AppSource Publishing (Going to Market)
If you want to sell your extension:
1. Register as a Microsoft Partner
2. Get an object ID range from Microsoft
3. Pass technical validation
4. Submit to Microsoft Partner Center

---

## 18. Key AL Concepts Cheat Sheet

### Object ID Quick Reference
| Object Type | Prefix in Name | ID Range (Custom) |
|-------------|---------------|-------------------|
| Table | `table` | 50000–99999 |
| Page | `page` | 50000–99999 |
| Codeunit | `codeunit` | 50000–99999 |
| Report | `report` | 50000–99999 |
| Enum | `enum` | 50000–99999 |
| TableExt | `tableextension` | 50000–99999 |
| PageExt | `pageextension` | 50000–99999 |
| EnumExt | `enumextension` | 50000–99999 |

### Most Used Built-in Functions
```al
// Messages
Message('Simple message');
Message('Formatted: %1 and %2', Value1, Value2);
Error('This stops execution!');
Error('Error: %1', ErrorMessage);

// Confirmations
if Confirm('Are you sure?') then
    // User clicked Yes

// String Functions
StrSubstNo('Hello %1', Name)    // Format string
CopyStr(Text, 1, 5)             // Substring
StrLen(Text)                    // String length
DelChr(Text, '<>', ' ')         // Remove spaces
UpperCase(Text)                 // UPPERCASE
LowerCase(Text)                 // lowercase
PadStr(Text, 10, '0')          // Pad string

// Date Functions
Today()                         // Current date
CurrentDateTime()               // Current datetime
CalcDate('<+1M>', Today())      // Add 1 month to today
Format(Date, 0, '<Day,2>/<Month,2>/<Year4>')  // Format date

// Math Functions
Round(3.456, 0.01)             // = 3.46
Abs(-5)                        // = 5
Maximum(x, y)                  // Larger of two values
Minimum(x, y)                  // Smaller of two values
```

### Common Table Filters
```al
// Exact match
Rec.SetRange(Status, 'Open');

// Range (from-to)
Rec.SetRange("Posting Date", StartDate, EndDate);

// Filter expression
Rec.SetFilter(Amount, '>%1&<%2', 100, 1000);
Rec.SetFilter(Name, 'A*|B*');   // Starts with A or B

// Reset all filters
Rec.Reset();

// Find functions
Rec.FindFirst()    // First record
Rec.FindLast()     // Last record
Rec.FindSet()      // All records (for looping)
Rec.Find('-')      // First record
Rec.Find('+')      // Last record
Rec.Next()         // Move to next (returns 1 if success, 0 if no more)
```

---

## 19. Glossary

| Term | Definition |
|------|-----------|
| **AL** | Application Language — the programming language for Business Central |
| **Extension** | A package of AL code that adds/modifies BC functionality without changing base code |
| **App** | Another word for Extension; compiled into an `.app` file |
| **Table** | AL object that defines a database table |
| **Page** | AL object that defines the user interface |
| **Codeunit** | AL object that contains reusable business logic |
| **Report** | AL object for generating printable/exportable outputs |
| **Enum** | Enumeration — a set of named values (modern replacement for Option) |
| **Trigger** | Code that automatically runs when an event happens (OnInsert, OnOpenPage, etc.) |
| **Procedure** | A named block of code you can call; like a function |
| **Record** | A variable that represents a row in a table |
| **Rec** | Reserved keyword in pages — refers to the current record |
| **xRec** | The previous version of the current record (before changes) |
| **RDLC** | Report Definition Language Client — a report layout format |
| **Docker** | Tool for running BC in local containers |
| **BcContainerHelper** | PowerShell module for managing BC Docker containers |
| **Sandbox** | A test environment for BC — safe to experiment |
| **Symbol** | Metadata for BC objects, needed to write extensions |
| **AppSource** | Microsoft's marketplace for BC extensions |
| **Publisher** | Your company name in `app.json` — used to identify your extensions |
| **KeyVault** | Secure storage for secrets in AppSource extensions |
| **EventSubscriber** | Code that listens for and reacts to events |
| **IntegrationEvent** | An event you declare and others can subscribe to |
| **DataClassification** | GDPR label required on every table field |
| **FactBox** | Info panel on the right side of a Card page |
| **FastTab** | Collapsible group on a Card page |
| **Promoted Action** | An action visible in the top ribbon of a page |

---

## 20. Practice Exercises

### 🟢 Beginner Level

**Exercise 1 — Hello World**
Create a page extension on the Customer List that shows a message when the page opens. The message should say: "Welcome to the Customer List, [today's date]!"

**Exercise 2 — New Table**
Create a table called `Book` with fields: `No.` (Code[20]), `Title` (Text[100]), `Author` (Text[100]), `Price` (Decimal), `Published` (Boolean). Create both a Card and List page for it.

**Exercise 3 — Add a Field**
Add a field called `Customer Type` (Code[20]) to the Customer table via a table extension. Show it on the Customer Card page extension.

### 🟡 Intermediate Level

**Exercise 4 — Business Logic**
Create a codeunit that:
- Takes a `Book No.` as input
- Finds the book record
- If price is 0, shows an error "Price must be set"
- Otherwise shows "Book ready for sale: [Title] at [Price]"

**Exercise 5 — Filtered List**
Create a page that only shows Customers from Morocco (`"Country/Region Code" = 'MA'`). Add a button to "Reset Filter" that shows all customers again.

**Exercise 6 — Event Subscriber**
Subscribe to the `OnBeforeInsert` event of your `Book` table. If the Title is empty, prevent the insert and show an error: "Title is required."

### 🔴 Advanced Level

**Exercise 7 — Document Page**
Create a `Sales Quotation` custom document with:
- Header table (Quotation No., Customer, Date)
- Lines table (Item No., Description, Qty, Unit Price, Line Amount)
- A document page showing header + lines
- Calculate `Line Amount = Qty × Unit Price` automatically

**Exercise 8 — Report**
Create a report that lists all Books with `Published = true`, grouped by Author, showing total count and average price per author.

**Exercise 9 — Integration**
Extend the standard Sales Order posting process to send a notification (Message) every time a Sales Order is posted, showing the order number and total amount.

---

## 📚 Recommended Resources

| Resource | URL / Info |
|----------|-----------|
| **Microsoft AL Docs** | https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/ |
| **BC Developer Blog** | https://blog.steveendow.com |
| **Programming in AL Workbook** | https://github.com/mynavblog/ALForBeginners |
| **BC Community Forum** | https://community.dynamics.com/business/ |
| **BC YouTube Channel** | Search: "Business Central AL Development" |
| **AL Language Reference** | VS Code → AL: Open AL Reference Docs |

---

## 🏁 Learning Roadmap

```
Week 1: Setup + Hello World + First Extension
  └── Episodes 1-2: Environment, First Extension

Week 2: Tables & Pages
  └── Episodes 3-4: Project Structure, Tables & Pages

Week 3: Codeunits & Logic
  └── AL Variables, Control Structures, Procedures

Week 4: Records & Data
  └── CRUD operations, Filters, FindSet loops

Week 5: Events & Extensions
  └── EventSubscribers, Extending base app

Week 6: Reports & Advanced
  └── RDLC Reports, Publishing, Docker

Week 7+: Real Project
  └── Build a full custom extension from scratch
```

---

> 💬 **Final Note from the Instructor's Philosophy (Steve Endow):**
> *"I don't know what I'm doing, but I'm going to give it a try and learn along the way."*
> 
> That's the best approach to learning BC development. Don't wait until you feel "ready." Start building, make mistakes, read errors carefully, and Google everything. The BC community is very helpful.

---

*Guide compiled by Claude · Based on Steve Endow's YouTube Series · February 2026*
