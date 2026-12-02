unit Dashboard_Session;

{$IFDEF FPC}
{$mode delphi}{$H+}
{$ENDIF}

interface

uses
  SysUtils, Classes,
  Prism.Session, Prism.SessionBase;

type
  TDashboardSession = class(TPrismSessionBase)
  private
  public
    constructor Create(APrismSession: TPrismSession); override;
    destructor Destroy; override;
  end;

implementation

{$IFNDEF FPC}
{$R *.dfm}
{$ELSE}
{$R *.lfm}
{$ENDIF}

constructor TDashboardSession.Create(APrismSession: TPrismSession);
begin
  inherited;
end;

destructor TDashboardSession.Destroy;
begin
  inherited;
end;

end.
