codeunit 50002 "PR Read Write Logic"
{
    procedure ValidateInsert(var PRHeader: Record "Purchase Request Header")
    begin
        if PRHeader.Status <> PRHeader.Status::Draft then
            Error('New requests must have status Draft.');
    end;

    procedure ValidateDelete(var PRHeader: Record "Purchase Request Header")
    begin
        if PRHeader.Status <> PRHeader.Status::Draft then
            Error('Only Draft requests can be deleted. Current status: %1', PRHeader.Status);
    end;
}