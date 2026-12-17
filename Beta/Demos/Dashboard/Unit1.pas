unit Unit1;

{$IFDEF FPC}
{$mode delphi}{$H+}
{$ENDIF}

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, Types, Controls, Graphics, Forms, StdCtrls,
{$ELSE}
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  System.Types, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
{$ENDIF}
  D2Bridge.Forms, Prism.Types;

type
  TForm1 = class(TD2BridgeForm)
    LabelFiltro: TLabel;
    EditFiltro: TEdit;
    ButtonFiltrar: TButton;
    procedure ButtonFiltrarClick(Sender: TObject);
  private
    function YearFilter: Integer;
    procedure ApplyDataToDashboard(AYear: Integer);
    function StrArr(const AValues: array of string): TArray<string>;
    function DblArr(const AValues: array of Double): TArray<Double>;
  public
  protected
    procedure ExportD2Bridge; override;
    procedure BeginRender; override;
    procedure InitControlsD2Bridge(const PrismControl: TPrismControl); override;
    procedure RenderD2Bridge(const PrismControl: TPrismControl; var HTMLControl: string); override;
  end;

function Form1: TForm1;

implementation

{$IFNDEF FPC}
{$R *.dfm}
{$ELSE}
{$R *.lfm}
{$ENDIF}

function Form1: TForm1;
begin
  Result := TForm1(TForm1.GetInstance);
end;

function TForm1.StrArr(const AValues: array of string): TArray<string>;
var
  I: Integer;
begin
  SetLength(Result, Length(AValues));
  for I := 0 to High(AValues) do
    Result[I] := AValues[I];
end;

function TForm1.DblArr(const AValues: array of Double): TArray<Double>;
var
  I: Integer;
begin
  SetLength(Result, Length(AValues));
  for I := 0 to High(AValues) do
    Result[I] := AValues[I];
end;

function TForm1.YearFilter: Integer;
begin
  Result := StrToIntDef(Trim(EditFiltro.Text), 2026);
  if (Result <> 2025) and (Result <> 2026) then
    Result := 2026;
end;

procedure TForm1.ButtonFiltrarClick(Sender: TObject);
var
  vYear: Integer;
begin
  { Do not use ShowMessage here: sync toast uses PrismSession.Lock and
    keeps the "Aguarde" loader until a client callback that never completes
    in the middle of a button event / UpdateServerControls cycle. }
  vYear := StrToIntDef(Trim(EditFiltro.Text), 0);
  if (vYear <> 2025) and (vYear <> 2026) then
  begin
    EditFiltro.Text := '2026';
    vYear := 2026;
  end;

  { Only feed new data. Framework unlocks after the event and
    TimerObserver pushes diffs via UpdateServerControls. }
  ApplyDataToDashboard(vYear);
end;

procedure TForm1.ExportD2Bridge;
begin
  inherited;

  Title := 'Native Dashboard Demo';
  SubTitle := 'StatCard + Charts + ContentCard';

  D2Bridge.HTML.Render.BodyStyle := 'background-color:#f4f6f8;';
  D2Bridge.FrameworkExportType.TemplateMasterHTMLFile := '';
  D2Bridge.FrameworkExportType.TemplatePageHTMLFile := '';

  with D2Bridge.Items.Add do
  begin
    with Row.Items.Add do
      with ContentCard(CSSClass.Col.colsize6, 'cardFiltros').Items.Add do
      begin
        VCLObj(LabelFiltro);
        VCLObj(EditFiltro);
        VCLObj(ButtonFiltrar);
      end;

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
        ChartLine('Trend 2025 vs 2026', CSSClass.Col.colsize4, 'chartLine');
        ChartArea('Accumulated 2025 vs 2026', CSSClass.Col.colsize4, 'chartArea');
        ChartGauge('Goal', CSSClass.Col.colsize4, 'chartGauge');
      end;

      with Row.Items.Add do
      begin
        ChartStackedBar('Composition', CSSClass.Col.colsize4, 'chartStacked');
        ChartCombo('Value + Goal', CSSClass.Col.colsize4, 'chartCombo');
        ChartRadar('Indicators', CSSClass.Col.colsize4, 'chartRadar');
      end;

      with Row.Items.Add do
      begin
        ChartScatter('Correlation', CSSClass.Col.colsize4, 'chartScatter');
        ChartFunnel('Funnel', CSSClass.Col.colsize4, 'chartFunnel');
        ChartHeatmap('Heatmap', CSSClass.Col.colsize4, 'chartHeatmap');
      end;
    end;
  end;
end;

procedure TForm1.ApplyDataToDashboard(AYear: Integer);
var
  vMeses: TArray<string>;
  vPagar, vReceber, vMeta: TArray<Double>;
  vPedidos2025, vPedidos2026: TArray<Double>;
  vReceita2025, vReceita2026: TArray<Double>;
  vAnoRef: string;
begin
  vMeses := StrArr(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']);
  vAnoRef := IntToStr(AYear);

  vPedidos2025 := DblArr([14, 11, 13, 10, 12, 9]);
  vPedidos2026 := DblArr([20, 14, 16, 19, 21, 17]);
  vReceita2025 := DblArr([8, 10, 7, 11, 9, 6]);
  vReceita2026 := DblArr([12, 18, 9, 22, 15, 11]);

  if AYear = 2025 then
  begin
    vPagar := DblArr([8, 10, 7, 11, 9, 6]);
    vReceber := DblArr([14, 11, 13, 10, 12, 9]);
    vMeta := DblArr([10, 10, 10, 12, 12, 12]);

    with D2Bridge.PrismControlFromID('statOrders').AsStatCard do
    begin
      Value := '98';
      SubTitle := 'Year ' + vAnoRef;
      Trend := '-5%';
      AccentColor := '#c97a2b';
      BackgroundColor := '#fff7ed';
    end;

    with D2Bridge.PrismControlFromID('statCustomers').AsStatCard do
    begin
      Value := '64';
      SubTitle := 'New in ' + vAnoRef;
      Trend := '+2%';
      AccentColor := '#2f6f98';
      BackgroundColor := '#eef6fb';
    end;

    with D2Bridge.PrismControlFromID('statRevenue').AsStatCard do
    begin
      Value := '$ 21k';
      SubTitle := 'Total ' + vAnoRef;
      Trend := '+3%';
      AccentColor := '#2d8a5a';
      BackgroundColor := '#edf8f1';
    end;

    with D2Bridge.PrismControlFromID('statTickets').AsStatCard do
    begin
      Value := '19';
      SubTitle := 'Open in ' + vAnoRef;
      Trend := '+6%';
      AccentColor := '#7a3ea1';
      BackgroundColor := '#f6effb';
    end;

    with D2Bridge.PrismControlFromID('chartPie').AsDashboardChart do
    begin
      ChartTitle := 'Distribution ' + vAnoRef;
      Donut := True;
      LegendPosition := DashboardLegendBottom;
      LegendFontSize := 11;
      ClearSlices;
      AddSlice('Open', 28, '#c97a2b');
      AddSlice('Completed', 42, '#2f6f98');
      AddSlice('Invoiced', 18, '#2d8a5a');
    end;

    with D2Bridge.PrismControlFromID('chartGauge').AsDashboardChart do
    begin
      ChartTitle := 'Goal ' + vAnoRef;
      GaugeMin := 0;
      GaugeMax := 100;
      GaugeValue := 58;
    end;

    with D2Bridge.PrismControlFromID('chartRadar').AsDashboardChart do
    begin
      ChartTitle := 'Indicators ' + vAnoRef;
      SetCategories(StrArr(['Sales', 'Support', 'Finance', 'Inventory', 'CRM']));
      ClearSeries;
      AddSeries(vAnoRef, DblArr([55, 70, 48, 62, 40]));
    end;

    with D2Bridge.PrismControlFromID('chartScatter').AsDashboardChart do
    begin
      ChartTitle := 'Correlation ' + vAnoRef;
      ClearPoints;
      AddPoint(8, 12, 'A');
      AddPoint(12, 18, 'A');
      AddPoint(16, 14, 'B');
      AddPoint(20, 22, 'B');
      AddPoint(24, 19, 'A');
    end;

    with D2Bridge.PrismControlFromID('chartFunnel').AsDashboardChart do
    begin
      ChartTitle := 'Funnel ' + vAnoRef;
      ClearSlices;
      AddSlice('Leads', 70);
      AddSlice('Quotes', 40);
      AddSlice('Orders', 22);
      AddSlice('Invoiced', 12);
    end;

    with D2Bridge.PrismControlFromID('chartHeatmap').AsDashboardChart do
    begin
      ChartTitle := 'Heatmap ' + vAnoRef;
      ClearHeatmap;
      SetHeatmapCategories(
        StrArr(['Mon', 'Tue', 'Wed', 'Thu', 'Fri']),
        StrArr(['Morning', 'Afternoon', 'Night'])
      );
      AddHeatmapValue(0, 0, 2);
      AddHeatmapValue(1, 0, 3);
      AddHeatmapValue(2, 1, 4);
      AddHeatmapValue(3, 1, 2);
      AddHeatmapValue(4, 2, 5);
    end;
  end
  else
  begin
    vPagar := DblArr([12, 18, 9, 22, 15, 11]);
    vReceber := DblArr([20, 14, 16, 19, 21, 17]);
    vMeta := DblArr([15, 15, 15, 18, 18, 20]);

    with D2Bridge.PrismControlFromID('statOrders').AsStatCard do
    begin
      Value := '145';
      SubTitle := 'Year ' + vAnoRef;
      Trend := '+12%';
      AccentColor := '#c97a2b';
      BackgroundColor := '#fff7ed';
    end;

    with D2Bridge.PrismControlFromID('statCustomers').AsStatCard do
    begin
      Value := '89';
      SubTitle := 'New in ' + vAnoRef;
      Trend := '+4%';
      AccentColor := '#2f6f98';
      BackgroundColor := '#eef6fb';
    end;

    with D2Bridge.PrismControlFromID('statRevenue').AsStatCard do
    begin
      Value := '$ 32k';
      SubTitle := 'Total ' + vAnoRef;
      Trend := '+8%';
      AccentColor := '#2d8a5a';
      BackgroundColor := '#edf8f1';
    end;

    with D2Bridge.PrismControlFromID('statTickets').AsStatCard do
    begin
      Value := '12';
      SubTitle := 'Open in ' + vAnoRef;
      Trend := '-2%';
      AccentColor := '#7a3ea1';
      BackgroundColor := '#f6effb';
    end;

    with D2Bridge.PrismControlFromID('chartPie').AsDashboardChart do
    begin
      ChartTitle := 'Distribution ' + vAnoRef;
      Donut := True;
      LegendPosition := DashboardLegendBottom;
      LegendFontSize := 11;
      ClearSlices;
      AddSlice('Open', 40, '#c97a2b');
      AddSlice('Completed', 35, '#2f6f98');
      AddSlice('Invoiced', 25, '#2d8a5a');
    end;

    with D2Bridge.PrismControlFromID('chartGauge').AsDashboardChart do
    begin
      ChartTitle := 'Goal ' + vAnoRef;
      GaugeMin := 0;
      GaugeMax := 100;
      GaugeValue := 72;
    end;

    with D2Bridge.PrismControlFromID('chartRadar').AsDashboardChart do
    begin
      ChartTitle := 'Indicators ' + vAnoRef;
      SetCategories(StrArr(['Sales', 'Support', 'Finance', 'Inventory', 'CRM']));
      ClearSeries;
      AddSeries(vAnoRef, DblArr([80, 65, 70, 55, 90]));
    end;

    with D2Bridge.PrismControlFromID('chartScatter').AsDashboardChart do
    begin
      ChartTitle := 'Correlation ' + vAnoRef;
      ClearPoints;
      AddPoint(10, 20, 'A');
      AddPoint(15, 35, 'A');
      AddPoint(20, 28, 'B');
      AddPoint(25, 40, 'B');
      AddPoint(30, 32, 'A');
    end;

    with D2Bridge.PrismControlFromID('chartFunnel').AsDashboardChart do
    begin
      ChartTitle := 'Funnel ' + vAnoRef;
      ClearSlices;
      AddSlice('Leads', 100);
      AddSlice('Quotes', 60);
      AddSlice('Orders', 30);
      AddSlice('Invoiced', 18);
    end;

    with D2Bridge.PrismControlFromID('chartHeatmap').AsDashboardChart do
    begin
      ChartTitle := 'Heatmap ' + vAnoRef;
      ClearHeatmap;
      SetHeatmapCategories(
        StrArr(['Mon', 'Tue', 'Wed', 'Thu', 'Fri']),
        StrArr(['Morning', 'Afternoon', 'Night'])
      );
      AddHeatmapValue(0, 0, 3);
      AddHeatmapValue(1, 0, 5);
      AddHeatmapValue(2, 1, 8);
      AddHeatmapValue(3, 1, 4);
      AddHeatmapValue(4, 2, 6);
    end;
  end;

  with D2Bridge.PrismControlFromID('chartBar').AsDashboardChart do
  begin
    ChartTitle := 'Payables vs Receivables ' + vAnoRef;
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('Payables', vPagar);
    AddSeries('Receivables', vReceber);
  end;

  with D2Bridge.PrismControlFromID('chartStacked').AsDashboardChart do
  begin
    ChartTitle := 'Composition ' + vAnoRef;
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('Payables', vPagar);
    AddSeries('Receivables', vReceber);
  end;

  with D2Bridge.PrismControlFromID('chartCombo').AsDashboardChart do
  begin
    ChartTitle := 'Value + Goal ' + vAnoRef;
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('Value', vReceber, DashboardChartSeriesBar);
    AddSeries('Goal', vMeta, DashboardChartSeriesLine);
  end;

  with D2Bridge.PrismControlFromID('chartLine').AsDashboardChart do
  begin
    ChartTitle := 'Trend 2025 vs 2026';
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('2025', vPedidos2025, DashboardChartSeriesLine);
    AddSeries('2026', vPedidos2026, DashboardChartSeriesLine);
  end;

  with D2Bridge.PrismControlFromID('chartArea').AsDashboardChart do
  begin
    ChartTitle := 'Accumulated 2025 vs 2026';
    SetCategories(vMeses);
    ClearSeries;
    AddSeries('2025', vReceita2025, DashboardChartSeriesLine);
    AddSeries('2026', vReceita2026, DashboardChartSeriesLine);
  end;
end;

procedure TForm1.BeginRender;
begin
  inherited;
  ApplyDataToDashboard(YearFilter);
end;

procedure TForm1.InitControlsD2Bridge(const PrismControl: TPrismControl);
begin
  inherited;
end;

procedure TForm1.RenderD2Bridge(const PrismControl: TPrismControl; var HTMLControl: string);
begin
  inherited;
end;

end.
