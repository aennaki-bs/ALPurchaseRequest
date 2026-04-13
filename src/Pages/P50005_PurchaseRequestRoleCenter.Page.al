page 50005 "Purchase Request Role Center"
{
    PageType = RoleCenter;
    Caption = 'Purchase Request Manager';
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

                action(AllPRs)
                {
                    Caption = 'All Purchase Requests';
                    ApplicationArea = All;
                    Image = List;
                    ToolTip = 'View all purchase requests.';
                    RunObject = page "Purchase Request List";
                }
            }
        }
    }
}
