# D2Bridge Native Dashboard — API

Practical guide: **where to declare** the layout and **where to fill** the data.

Introduced in **Beta 2.5.93**.

| When | What to do |
|---|---|
| `ExportD2Bridge` | Build layout: `Dashboard`, `Row`, `StatCard`, `Chart*`, `ContentCard` (fixed ItemIDs) |
| `BeginRender` | Load/update initial values (queries, arrays, captions) |
| Button / filter event | Refresh again via `PrismControlFromID(...).AsStatCard` / `.AsDashboardChart` |

Live reference: `Beta/Demos/Dashboard` (Delphi + Lazarus) and Wizard template `Unit_Dashboard.pas`.

Chart engine: **Apache ECharts 5** (CDN). Data changes push via `UpdateServerControls` (call `Rebuild` only if you need a forced redraw).

---

## 1. Layout in `ExportD2Bridge`

```pascal
procedure TForm_Dashboard.ExportD2Bridge;
begin
  inherited;
  Title := 'Dashboard';
  TemplateClassForm := TD2BridgeFormTemplate; // inherit Form1 menu when present

  with D2Bridge.Items.Add do
    with Dashboard('homeDashboard').Items.Add do
    begin
      with Row.Items.Add do
      begin
        StatCard('Orders', '0', '', 'fa-solid fa-bag-shopping',
          CSSClass.Col.colsize3, 'statOrders');
        StatCard('Revenue', '0', '', 'fa-solid fa-dollar-sign',
          CSSClass.Col.colsize3, 'statRevenue');
      end;

      with Row.Items.Add do
      begin
        ChartBar('Payables vs Receivables', CSSClass.Col.colsize6, 'chartBar');
        ChartPie('Distribution', CSSClass.Col.colsize6, 'chartPie', True); // Donut
      end;

      with Row.Items.Add do
        with ContentCard(CSSClass.Col.colsize6, 'cardFilters').Items.Add do
        begin
          VCLObj(LabelFilter);
          VCLObj(EditFilter);
          VCLObj(ButtonFilter);
        end;
    end;
end;
```

**Important:** the StatCard 6th parameter and chart `AItemID` (`'statOrders'`, `'chartBar'`, …) are the keys used later in `PrismControlFromID`.

---

## 2. Data in `BeginRender` (or filter click)

```pascal
procedure TForm_Dashboard.BeginRender;
begin
  inherited;
  ApplyDashboardData; // same routine can run from a filter OnClick
end;

procedure TForm_Dashboard.ButtonFilterClick(Sender: TObject);
begin
  ApplyDashboardData;
end;

procedure TForm_Dashboard.ApplyDashboardData;
begin
  with D2Bridge.PrismControlFromID('statOrders').AsStatCard do
  begin
    Value := '145';
    SubTitle := 'Last 60 days';
    Trend := '+12%';
    AccentColor := '#c97a2b';
    BackgroundColor := '#fff7ed';
  end;

  with D2Bridge.PrismControlFromID('chartBar').AsDashboardChart do
  begin
    ChartTitle := 'Payables vs Receivables';
    SetCategories(['Jan', 'Feb', 'Mar']);
    ClearSeries;
    AddSeries('Payables', [12, 18, 9]);
    AddSeries('Receivables', [20, 14, 16]);
  end;
end;
```

Optional helpers (as in the Wizard template):

```pascal
function StrArr(const AValues: array of string): TArray<string>;
function DblArr(const AValues: array of Double): TArray<Double>;
```

---

## 3. Layout helpers (`D2Bridge.Items.Add` / `Row.Items.Add`)

Signatures live in `D2Bridge.ItemCommon.Add` / `D2Bridge.Interfaces`.

| Helper | Role |
|---|---|
| `Dashboard(AItemID, AColSize, …)` | Root dashboard container |
| `StatCard(ATitle, AValue, ATrend, AIconClass, AColSize, AItemID, …)` | KPI tile |
| `ContentCard(AColSize, AItemID, …)` | Card with `Items` + `VCLObj` |
| `ChartBar` / `ChartStackedBar` | Bars |
| `ChartPie(..., ADonut: Boolean = False, …)` | Pie / Donut |
| `ChartLine` / `ChartArea` | Line / Area |
| `ChartCombo` | Bar + Line per series |
| `ChartGauge` | Gauge |
| `ChartRadar` | Radar |
| `ChartScatter` | Scatter |
| `ChartFunnel` | Funnel |
| `ChartHeatmap` | Heatmap |

Dashboard object also exposes `AddStatCard`, `AddContentCard`, `AddChartBar`, `AddChartPie`, …

---

## 4. StatCard properties (`AsStatCard`)

```pascal
D2Bridge.PrismControlFromID('statOrders').AsStatCard
```

| Property | Type | Description |
|---|---|---|
| `Title` | string | Card title |
| `Value` | string | Main value (free text: `'145'`, `'$ 32k'`) |
| `Trend` | string | e.g. `'+12%'`, `'-2%'` (sign drives style) |
| `SubTitle` | string | Secondary line under the value |
| `IconClass` | string | Font Awesome class, e.g. `'fa-solid fa-users'` |
| `ColSize` | string | Bootstrap col (usually set in Export) |
| `AccentColor` | string | Accent color (e.g. `'#c97a2b'`) |
| `BackgroundColor` | string | Card background (e.g. `'#fff7ed'`) |

---

## 5. DashboardChart API (`AsDashboardChart`)

```pascal
D2Bridge.PrismControlFromID('chartBar').AsDashboardChart
```

### Properties

| Property | Type | Default | Notes |
|---|---|---|---|
| `ChartType` | `TPrismDashboardChartType` | from helper | Rarely changed after Export |
| `ChartTitle` | string | Export title | Title shown on the chart |
| `Donut` | Boolean | `False` | Pie only |
| `Horizontal` | Boolean | `False` | Horizontal bars (`containLabel` reserves space for long category labels) |
| `Height` | Integer | `320` | Height in px |
| `LegendPosition` | `TPrismDashboardLegendPosition` | `DashboardLegendDefault` | Keeps current defaults (pie: left/vertical; others with legend: bottom). Explicit values: Left, Right, Top, Bottom, Hidden |
| `LegendFontSize` | Integer | `0` | `0` = ECharts default font size |
| `GaugeValue` / `GaugeMin` / `GaugeMax` | Double | 0 / 0 / 100 | Gauge only |

### Data methods

| Method | Used by |
|---|---|
| `SetCategories(TArray<string>)` | Bar, StackedBar, Line, Area, Combo, Radar |
| `ClearSeries` / `AddSeries(Name, Values, Kind)` | Bar, StackedBar, Line, Area, Combo, Radar |
| `ClearSlices` / `AddSlice(Label, Value, Color='')` | Pie, Funnel |
| `ClearPoints` / `AddPoint(X, Y, SeriesName='')` | Scatter |
| `ClearHeatmap` / `SetHeatmapCategories(X, Y)` / `AddHeatmapValue(XIdx, YIdx, Value)` | Heatmap |
| `Rebuild` | Force redraw |

`AddSeries` 3rd parameter (`TPrismDashboardChartSeriesKind`):

- `DashboardChartSeriesBar` (default)
- `DashboardChartSeriesLine` — typical for Line / Area / Combo

Enums (`Prism.Types`):

```pascal
TPrismDashboardChartType =
  (DashboardChartBar, DashboardChartStackedBar, DashboardChartPie,
   DashboardChartLine, DashboardChartArea, DashboardChartCombo,
   DashboardChartGauge, DashboardChartRadar, DashboardChartScatter,
   DashboardChartFunnel, DashboardChartHeatmap);

TPrismDashboardLegendPosition =
  (DashboardLegendDefault, DashboardLegendLeft, DashboardLegendRight,
   DashboardLegendTop, DashboardLegendBottom, DashboardLegendHidden);

TPrismDashboardChartSeriesKind =
  (DashboardChartSeriesBar, DashboardChartSeriesLine);
```

`DashboardLegendDefault` keeps the previous built-in layout (pie/donut: left/vertical; other charts with legend: bottom). Funnel, gauge and heatmap have no legend.

---

## 6. Examples by chart type

### Bar / StackedBar

```pascal
with D2Bridge.PrismControlFromID('chartBar').AsDashboardChart do
begin
  ChartTitle := 'Payables vs Receivables';
  SetCategories(['Jan', 'Feb', 'Mar', 'Apr']);
  ClearSeries;
  AddSeries('Payables', [12, 18, 9, 22]);
  AddSeries('Receivables', [20, 14, 16, 19]);
end;
```

### Pie / Donut

```pascal
with D2Bridge.PrismControlFromID('chartPie').AsDashboardChart do
begin
  Donut := True;
  LegendPosition := DashboardLegendBottom; // avoid overlap with long slice labels
  LegendFontSize := 11;                    // 0 = ECharts default
  ClearSlices;
  AddSlice('Open', 40, '#c97a2b');
  AddSlice('Done', 35, '#2f6f98');
  AddSlice('Invoiced', 25, '#2d8a5a');
end;
```

### Line / Area

```pascal
with D2Bridge.PrismControlFromID('chartLine').AsDashboardChart do
begin
  SetCategories(['Jan', 'Feb', 'Mar']);
  ClearSeries;
  AddSeries('2025', [14, 11, 13], DashboardChartSeriesLine);
  AddSeries('2026', [20, 14, 16], DashboardChartSeriesLine);
end;
```

### Combo

```pascal
with D2Bridge.PrismControlFromID('chartCombo').AsDashboardChart do
begin
  SetCategories(['Jan', 'Feb', 'Mar']);
  ClearSeries;
  AddSeries('Value', [10, 12, 15], DashboardChartSeriesBar);
  AddSeries('Goal', [11, 11, 14], DashboardChartSeriesLine);
end;
```

### Gauge

```pascal
with D2Bridge.PrismControlFromID('chartGauge').AsDashboardChart do
begin
  GaugeMin := 0;
  GaugeMax := 100;
  GaugeValue := 72;
end;
```

### Radar

```pascal
with D2Bridge.PrismControlFromID('chartRadar').AsDashboardChart do
begin
  SetCategories(['Quality', 'Deadline', 'Cost', 'NPS']);
  ClearSeries;
  AddSeries('Current', [80, 70, 60, 90]);
  AddSeries('Goal', [90, 85, 75, 95]);
end;
```

### Scatter

```pascal
with D2Bridge.PrismControlFromID('chartScatter').AsDashboardChart do
begin
  ClearPoints;
  AddPoint(10, 20, 'Group A');
  AddPoint(15, 18, 'Group A');
  AddPoint(8, 25, 'Group B');
end;
```

### Funnel

```pascal
with D2Bridge.PrismControlFromID('chartFunnel').AsDashboardChart do
begin
  ClearSlices;
  AddSlice('Leads', 100);
  AddSlice('Qualified', 60);
  AddSlice('Proposal', 30);
  AddSlice('Closed', 12);
end;
```

### Heatmap

```pascal
with D2Bridge.PrismControlFromID('chartHeatmap').AsDashboardChart do
begin
  ClearHeatmap;
  SetHeatmapCategories(
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    ['Morning', 'Afternoon', 'Night']);
  AddHeatmapValue(0, 0, 12); // Mon / Morning
  AddHeatmapValue(1, 0, 8);
  AddHeatmapValue(0, 1, 5);  // Mon / Afternoon
end;
```

---

## 7. ContentCard (filters / VCL)

Declare in Export; keep business logic in VCL events:

```pascal
with ContentCard(CSSClass.Col.colsize12, 'cardFilters').Items.Add do
begin
  VCLObj(ComboPeriod);
  VCLObj(ButtonSearch);
end;

procedure TForm_Dashboard.ButtonSearchClick(Sender: TObject);
begin
  ApplyDashboardData;
end;
```

---

## 8. Quick checklist

1. In `ExportD2Bridge`: `Dashboard` → `Row` → `StatCard` / `Chart*` / `ContentCard` with unique **ItemID**.  
2. In `BeginRender` (and filters): `PrismControlFromID(id).AsStatCard` / `.AsDashboardChart`.  
3. Always `ClearSeries` / `ClearSlices` / `ClearPoints` / `ClearHeatmap` before repopulating.  
4. Keep `AddSeries` length aligned with `SetCategories`.  
5. Full sample: `Beta/Demos/Dashboard` (Delphi `.dpr` / Lazarus `.lpi`).

---

## 9. Units

| Piece | File |
|---|---|
| Interfaces | `D2Bridge.Interfaces.pas`, `Prism.Interfaces.pas`, `Prism.Types.pas` |
| StatCard | `Prism.StatCard.pas`, `D2Bridge.Item.HTML.Dashboard.pas` |
| Charts | `Prism.Dashboard.Chart.pas`, `D2Bridge.Item.HTML.Chart.pas` |
| Add helpers | `D2Bridge.ItemCommon.Add.pas` |
| Demo | `Beta/Demos/Dashboard` |
| Wizard | `Beta/Wizard/FORMS/Native/Dashboard/` (VCL / FMX / Lazarus) |

---

## 10. Out of scope for this release

- Automatic DataSource → series binding  
- DeuxCommercesWeb cream theme as framework default  
