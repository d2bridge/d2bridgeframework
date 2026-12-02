{$IFDEF D2DOCKER}library{$ELSE}program{$ENDIF} DashboardLazarus;

{$mode delphi}{$H+}

{$IFDEF D2BRIDGE}
{$APPTYPE CONSOLE}
{$ENDIF}

uses
{$IFDEF UNIX}
  cthreads, clocale,
{$ENDIF}
{$IFDEF HASAMIGA}
  athreads,
{$ENDIF}
  Interfaces,
  Forms,
  D2Bridge.Instance,
  D2Bridge.API.D2Docker.Comm,
  D2Bridge.ServerControllerBase,
  Prism.SessionBase,
  Dashboard_Session,
  DashboardWebApp,
  Unit_D2Bridge_Server_Console,
  D2BridgeFormTemplate,
  Unit1;

{$R *.res}

{$IFNDEF D2BRIDGE}
var
  MainForm: TForm1;
{$ENDIF}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
{$IFDEF D2BRIDGE}
  TD2BridgeServerConsole.Run;
{$ELSE}
  Application.CreateForm(TForm1, MainForm);
  D2BridgeInstance.AddInstace(MainForm);
  Application.Run;
{$ENDIF}
end.
