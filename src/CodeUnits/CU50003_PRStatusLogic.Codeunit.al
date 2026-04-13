codeunit 50003 "PR Status Logic"
{
    //http://localhost:7048/BC260/ODataV4/PRStatusLogic_Submit2?company=CRONUS%20France%20S.A.


    procedure Submit2(RequestNo: code[20]): text
    var
        PRHeader: Record "Purchase Request Header";
        PRMgmt: Codeunit "PR Management";
    begin
        GetHeader(RequestNo, PRHeader);
        PRMgmt.SubmitRequest(PRHeader);
        exit(CopyStr(
            StrSubstNo('Purchase Request %1 submitted successfully.', RequestNo), 1, 500));
    end;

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