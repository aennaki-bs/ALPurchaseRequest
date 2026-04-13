reportextension 50001 "BS-Link Purchase Order Layout" extends "Order"
{
    dataset
    {
        add("Purchase Header")
        {
            column(BarcodeImage; GetBarcodeBase64("No.")) { }
        }
    }

    rendering
    {
        layout(BSLinkPurchaseOrder)
        {
            Type = RDLC;
            LayoutFile = 'src/Reports/Layouts/PurchaseOrder.rdlc';
            Caption = 'BS-Link Purchase Order';
        }
    }

    local procedure GetBarcodeBase64(OrderNo: Code[1024]): Text
    var
        TmpBlob: Codeunit "Temp Blob";
        BarcodeMgt: Codeunit "FM.Barcode Mgt.";
        InStr: InStream;
        Base64Convert: Codeunit "Base64 Convert";
    begin
        BarcodeMgt.EncodeCode128(OrderNo, 1, false, TmpBlob);
        TmpBlob.CreateInStream(InStr);
        exit(Base64Convert.ToBase64(InStr));
    end;
}
