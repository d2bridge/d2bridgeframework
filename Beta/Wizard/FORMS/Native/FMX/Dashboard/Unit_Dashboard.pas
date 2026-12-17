unit Unit_Dashboard;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls,
  D2Bridge.Forms, Prism.Types;

type
  TForm_Dashboard = class(TD2BridgeForm)
  private
    procedure ApplySampleData;
    function StrArr(const AValues: array of string): TArray<string>;
    function DblArr(const AValues: array of Double): TArray<Double>;
  public
    procedure ExportD2Bridge; override;
    procedure BeginRender; override;
    procedure InitControlsD2Bridge(const PrismControl: TPrismControl); override;
    procedure RenderD2Bridge(const PrismControl: TPrismControl; var HTMLControl: string); override;
  end;

function Form_Dashboard: TForm_Dashboard;

implementation

uses
  {ProjectName}WebApp, D2BridgeFormTemplate;

{$R *.fmx}

function Form_Dashboard: TForm_Dashboard;
begin
  Result := TForm_Dashboard(TForm_Dashboard.GetInstance);
end;

function TForm_Dashboard.StrArr(const AValues: array of string): TArray<string>;
var
  I: Integer;
begin
  SetLength(Result, Length(AValues));
  for I := 0 to High(AValues) do
    Result[I] := AValues[I];
end;

function TForm_Dashboard.DblArr(const AValues: array of Double): TArray<Double>;
var
  I: Integer;
begin
  SetLength(Result, Length(AValues));
  for I := 0 to High(AValues) do
    Result[I] := AValues[I];
end;

procedure TForm_Dashboard.ExportD2Bridge;
begin
  inherited;

  Title := 'Dashboard';
  SubTitle := 'Native StatCard + Charts';

  D2Bridge.HTML.Render.BodyStyle := 'background-color:#f4f6f8;';
  TemplateClassForm:= TD2BridgeFormTemplate;
  D2Bridge.FrameworkExportType.TemplateMasterHTMLFile := '';
  D2Bridge.FrameworkExportType.TemplatePageHTMLFile := '';

  with D2Bridge.Items.Add do
  begin
    with Dashboard('homeDashboard').Items.Add do
    begin
      with Row.Items.Add do
      begin
        StatCard('Orders', '0', '', 'fa-solid fa-bag-shopping', CSSClass.Col.colsize3, 'statOrders');
        StatCard('Customers', '0', '', 'fa-solid fa-users', CSSClass.Col.colsize3, 'statCustomers');
        StatCard('Revenue', '0', '', 'fa-solid fa-chart-line', CSSClass.Col.colsize3, 'statRevenue');
        StatCard('Tickets', '0', '', 'fa-solid fa-headset', CSSClass.Col.colsize3, 'statTickets');
      end;

      with Row.Items.Add do
      begin
        ChartBar('Payables vs Receivables', CSSClass.Col.colsize6, 'chartBar');
        ChartPie('Distribution', CSSClass.Col.colsize6, 'chartPie', True);
      end;

      with Row.Items.Add do
      begin
        ChartLine('Trend', CSSClass.Col.colsize6, 'chartLine');
        ChartGauge('Goal', CSSClass.Col.colsize6, 'chartGauge');
      end;
    end;
  end;
end;

procedure TForm_Dashboard.ApplySampleData;
var
  vMeses: TArray<string>;
begin
  vMeses := StrArr(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']);

  with D2Bridge.PrismControlFromID('statOrders').AsStatCard do
  begin
    Value := '145';
    SubTitle := 'This year';
    Trend := '+12%';
  end;

  with D2Bridge.PrismControlFromID('statCustomers').AsStatCard do
  begin
    Value := '89';
    SubTitle := 'New';
    Trend := '+4%';
  end;

  with D2Bridge.PrismControlFromID('statRevenue').AsStatCard do
  begin
    Value := '$ 32k';
    SubTitle := 'Total';
    Trend := '+8%';
  end;

  with D2Bridge.PrismControlFromID('statTickets').AsStatCard do
  begin
    Value := '12';
    SubTitle := 'Open';
    Trend := '-2%';
  end;

  with D2Bridge.PrismControlFromID('chartBar').AsDashboardChart do
  begin
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('Payables', DblArr([12, 18, 9, 22, 15, 11]));
    AddSeries('Receivables', DblArr([20, 14, 16, 19, 21, 17]));
  end;

  with D2Bridge.PrismControlFromID('chartPie').AsDashboardChart do
  begin
    Donut := True;
    LegendPosition := DashboardLegendBottom;
    LegendFontSize := 11;
    ClearSlices;
    AddSlice('Open', 40, '#c97a2b');
    AddSlice('Completed', 35, '#2f6f98');
    AddSlice('Invoiced', 25, '#2d8a5a');
  end;

  with D2Bridge.PrismControlFromID('chartLine').AsDashboardChart do
  begin
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('2025', DblArr([14, 11, 13, 10, 12, 9]), DashboardChartSeriesLine);
    AddSeries('2026', DblArr([20, 14, 16, 19, 21, 17]), DashboardChartSeriesLine);
  end;

  with D2Bridge.PrismControlFromID('chartGauge').AsDashboardChart do
  begin
    GaugeMin := 0;
    GaugeMax := 100;
    GaugeValue := 72;
  end;
end;

procedure TForm_Dashboard.BeginRender;
begin
  inherited;
  ApplySampleData;
end;

procedure TForm_Dashboard.InitControlsD2Bridge(const PrismControl: TPrismControl);
begin
  inherited;
end;

procedure TForm_Dashboard.RenderD2Bridge(const PrismControl: TPrismControl; var HTMLControl: string);
begin
  inherited;
end;

end.
