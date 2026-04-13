codeunit 50000 "PR Management"
{
    trigger OnRun()
    var
    begin

    end;

    procedure SubmitRequest(var PRHeader: Record "Purchase Request Header")
    var
        PRLine: Record "Purchase Request Line";
    begin
        if PRHeader.Status <> PRHeader.Status::Draft then
            Error('Only Draft requests can be submitted. Current Status: %1', PRHeader.Status);

        PRLine.SetRange("Request No.", PRHeader."No.");
        if PRLine.IsEmpty() then
            Error('Cannot submit a request with no lines. Please add items first.');

        PRLine.SetRange("Item No.", '');
        if not PRLine.IsEmpty() then
            Error('All lines must have an Item No. before Submitting');

        PRHeader.Status := PRHeader.Status::Submitted;
        PRHeader.Modify(true);

        OnAfterSubmitRequest(PRHeader);

        Message('Purchase Request %1 has been submitted successfully!', PRHeader."No.");
    end;

    procedure ApproveRequest(var PRHeader: Record "Purchase Request Header")
    begin
        if PRHeader.Status <> PRHeader.Status::Submitted then
            Error('Only Submitted requests can be approved.');

        // if PRHeader."Requester ID" = CopyStr(UserId(), 1, 50) then
        //     Error('You cannot approve your own purchase request.');

        PRHeader.Status := PRHeader.Status::Approved;
        PRHeader."Approved By" := CopyStr(UserId(), 1, 50);
        PRHeader."Approval Date" := Today();
        PRHeader.Modify(true);

        OnAfterApproveRequest(PRHeader);

        Message('Purchase Request %1 has been approved!', PRHeader."No.");
    end;

    procedure RejectRequest(var PRHeader: Record "Purchase Request Header"; RejectReason: Text[250])
    begin
        if PRHeader.Status <> PRHeader.Status::Submitted then
            Error('Only Submitted requests can be rejected!');

        if RejectReason = '' then
            Error('Please provide a reason for rejection!');

        PRHeader.Status := PRHeader.Status::Rejected;
        PRHeader."Rejection Reason" := RejectReason;
        PRHeader.Modify(true);

        OnAfterRejectRequest(PRHeader);

        Message('Purchase Request %1 has been rejected!', PRHeader."No.");
    end;

    procedure ResetToDraft(var PRHeader: Record "Purchase Request Header")
    begin
        if not (PRHeader.Status in [PRHeader.Status::Submitted, PRHeader.Status::Rejected]) then
            Error('Can only reset Submitted or Rejected requests to Draft.');

        PRHeader.Status := PRHeader.Status::Draft;
        PRHeader."Approved By" := '';
        PRHeader."Approval Date" := 0D;
        PRHeader."Rejection Reason" := '';
        PRHeader.Modify(true);
    end;

    procedure GetRequestSummary(RequestNo: Code[20]): Text[500]
    var
        PRHeader: Record "Purchase Request Header";
        PRLine: Record "Purchase Request Line";
        LineCount: Integer;
        Summary: Text[500];
        SummaryTxt: Label 'Request: %1 | Status: %2 | Lines: %3 | Total: %4 | Requested By: %5';
    begin
        if not PRHeader.Get(RequestNo) then
            exit('Request not found!');

        PRLine.SetRange("Request No.", RequestNo);
        LineCount := PRLine.Count();

        Summary := CopyStr(StrSubstNo(
                SummaryTxt,
                PRHeader."No.",
                PRHeader.Status,
                LineCount,
                Format(PRHeader."Total Amount", 0, '<Precision,2:2><Standard Format, 0>'),
                PRHeader."Requester ID"
            ), 1, MaxStrLen(Summary));
        exit(Summary);
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterSubmitRequest(var PRHeader: Record "Purchase Request Header")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterApproveRequest(var PRHeader: Record "Purchase Request Header")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterRejectRequest(var PRHeader: Record "Purchase Request Header")
    begin
    end;
}
