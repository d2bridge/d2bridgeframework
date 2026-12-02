unit DashboardWebApp;

{$IFDEF FPC}
{$mode delphi}{$H+}
{$ENDIF}

interface

uses
  Classes, SysUtils,
  D2Bridge.ServerControllerBase, D2Bridge.Types,
  Prism.Session, Prism.Server.HTTP.Commom, Prism.Types, Prism.Interfaces,
  Dashboard_Session;

type
  IPrismSession = Prism.Interfaces.IPrismSession;
  TSessionChangeType = Prism.Types.TSessionChangeType;
  TD2BridgeLang = D2Bridge.Types.TD2BridgeLang;

type
  TDashboardWebAppGlobal = class(TD2BridgeServerControllerBase)
  private
    procedure OnNewSession(const Request: TPrismHTTPRequest; Response: TPrismHTTPResponse; Session: TPrismSession);
    procedure OnCloseSession(Session: TPrismSession);
    procedure OnException(Form: TObject; Sender: TObject; E: Exception; FormName: string; ComponentName: string; EventName: string; APrismSession: IPrismSession);
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  D2BridgeServerController: TDashboardWebAppGlobal;

function DashboardSession: TDashboardSession;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses
  D2Bridge.Instance;

{$IFNDEF FPC}
{$R *.dfm}
{$ELSE}
{$R *.lfm}
{$ENDIF}

function DashboardSession: TDashboardSession;
begin
  Result := TDashboardSession(D2BridgeInstance.PrismSession.Data);
end;

constructor TDashboardWebAppGlobal.Create(AOwner: TComponent);
begin
  inherited;
{$IFDEF D2BRIDGE}
  Prism.OnNewSession := OnNewSession;
  Prism.OnCloseSession := OnCloseSession;
  Prism.OnException := OnException;
{$ENDIF}

{$IFNDEF D2BRIDGE}
  OnNewSession(nil, nil, D2BridgeInstance.PrismSession as TPrismSession);
{$ENDIF}
end;

procedure TDashboardWebAppGlobal.OnException(Form, Sender: TObject; E: Exception;
  FormName, ComponentName, EventName: string; APrismSession: IPrismSession);
begin
  { Optional: APrismSession.ShowMessage(E.Message, TMsgDlgType.mtError); }
end;

procedure TDashboardWebAppGlobal.OnCloseSession(Session: TPrismSession);
begin
end;

procedure TDashboardWebAppGlobal.OnNewSession(const Request: TPrismHTTPRequest;
  Response: TPrismHTTPResponse; Session: TPrismSession);
begin
  D2BridgeInstance.PrismSession.Data := TDashboardSession.Create(Session);
end;

{$IFNDEF D2BRIDGE}
initialization
  D2BridgeServerController := TDashboardWebAppGlobal.Create(D2BridgeInstance.Owner);
{$ENDIF}

end.
