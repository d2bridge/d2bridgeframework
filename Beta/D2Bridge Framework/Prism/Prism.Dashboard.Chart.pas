{
 +--------------------------------------------------------------------------+
  D2Bridge Framework Content

  Author: Talis Jonatas Gomes
  Email: talisjonatas@me.com

  This source code is distributed under the terms of the
  GNU Lesser General Public License (LGPL) version 2.1.
 +--------------------------------------------------------------------------+
}

{$I ..\D2Bridge.inc}

unit Prism.Dashboard.Chart;

{$IFDEF FPC}

{$ENDIF}

interface

uses
  Classes, SysUtils, Types, StrUtils, Generics.Collections, D2Bridge.JSON,
  Prism.Forms.Controls, Prism.Interfaces, Prism.Types;

type
  TPrismDashboardChartSeries = class
  public
    Name: string;
    Values: TArray<Double>;
    Kind: TPrismDashboardChartSeriesKind;
  end;

  TPrismDashboardChartSlice = class
  public
    LabelText: string;
    Value: Double;
    Color: string;
  end;

  TPrismDashboardChartPoint = class
  public
    X: Double;
    Y: Double;
    SeriesName: string;
  end;

  TPrismDashboardChart = class(TPrismControl, IPrismDashboardChart)
  private
    FChartType: TPrismDashboardChartType;
    FChartTitle: string;
    FDonut: Boolean;
    FHorizontal: Boolean;
    FHeight: Integer;
    FLegendPosition: TPrismDashboardLegendPosition;
    FLegendFontSize: Integer;
    FGaugeValue: Double;
    FGaugeMin: Double;
    FGaugeMax: Double;
    FCategories: TArray<string>;
    FSeries: TObjectList<TPrismDashboardChartSeries>;
    FSlices: TObjectList<TPrismDashboardChartSlice>;
    FPoints: TObjectList<TPrismDashboardChartPoint>;
    FXHeat: TArray<string>;
    FYHeat: TArray<string>;
    FHeatValues: TList<string>;
    FDataVersion: Integer;
    FStoredDataVersion: Integer;
    function GetChartType: TPrismDashboardChartType;
    procedure SetChartType(const Value: TPrismDashboardChartType);
    function GetChartTitle: string;
    procedure SetChartTitle(const Value: string);
    function GetDonut: Boolean;
    procedure SetDonut(const Value: Boolean);
    function GetHorizontal: Boolean;
    procedure SetHorizontal(const Value: Boolean);
    function GetHeight: Integer;
    procedure SetHeight(const Value: Integer);
    function GetLegendPosition: TPrismDashboardLegendPosition;
    procedure SetLegendPosition(const Value: TPrismDashboardLegendPosition);
    function GetLegendFontSize: Integer;
    procedure SetLegendFontSize(const Value: Integer);
    function BuildLegendJSON: string;
    function GetGaugeValue: Double;
    procedure SetGaugeValue(const Value: Double);
    function GetGaugeMin: Double;
    procedure SetGaugeMin(const Value: Double);
    function GetGaugeMax: Double;
    procedure SetGaugeMax(const Value: Double);
    function JsonString(const AText: string): string;
    function JsonNumber(const AValue: Double): string;
    function BuildOptionJSON: string;
    function EnsureScriptLoader: string;
  protected
    procedure Initialize; override;
    procedure ProcessHTML; override;
    procedure UpdateServerControls(var ScriptJS: TStrings; AForceUpdate: Boolean); override;
    procedure ProcessEventParameters(Event: IPrismControlEvent; Parameters: TStrings); override;
    procedure ProcessComponentState(const ComponentStateInfo: TJSONObject); override;
    function GetEnableComponentState: Boolean; override;
    function IsDashboardChart: Boolean; override;
  public
    constructor Create(AOwner: TObject); override;
    destructor Destroy; override;

    procedure SetCategories(const ACategories: TArray<string>);
    procedure ClearSeries;
    procedure AddSeries(const AName: string; const AValues: TArray<Double>;
      AKind: TPrismDashboardChartSeriesKind = DashboardChartSeriesBar);
    procedure ClearSlices;
    procedure AddSlice(const ALabel: string; AValue: Double; const AColor: string = '');
    procedure ClearPoints;
    procedure AddPoint(AX, AY: Double; const ASeriesName: string = '');
    procedure ClearHeatmap;
    procedure SetHeatmapCategories(const AXCategories, AYCategories: TArray<string>);
    procedure AddHeatmapValue(AXIndex, AYIndex: Integer; AValue: Double);
    procedure Rebuild;

    property ChartType: TPrismDashboardChartType read GetChartType write SetChartType;
    property ChartTitle: string read GetChartTitle write SetChartTitle;
    property Donut: Boolean read GetDonut write SetDonut;
    property Horizontal: Boolean read GetHorizontal write SetHorizontal;
    property Height: Integer read GetHeight write SetHeight;
    property LegendPosition: TPrismDashboardLegendPosition read GetLegendPosition write SetLegendPosition;
    property LegendFontSize: Integer read GetLegendFontSize write SetLegendFontSize;
    property GaugeValue: Double read GetGaugeValue write SetGaugeValue;
    property GaugeMin: Double read GetGaugeMin write SetGaugeMin;
    property GaugeMax: Double read GetGaugeMax write SetGaugeMax;
  end;

implementation

uses
  Prism.Util;

{ TPrismDashboardChart }

constructor TPrismDashboardChart.Create(AOwner: TObject);
begin
  inherited;
  FChartType := DashboardChartBar;
  FChartTitle := '';
  FDonut := False;
  FHorizontal := False;
  FHeight := 320;
  FLegendPosition := DashboardLegendDefault;
  FLegendFontSize := 0;
  FGaugeValue := 0;
  FGaugeMin := 0;
  FGaugeMax := 100;
  FSeries := TObjectList<TPrismDashboardChartSeries>.Create(True);
  FSlices := TObjectList<TPrismDashboardChartSlice>.Create(True);
  FPoints := TObjectList<TPrismDashboardChartPoint>.Create(True);
  FHeatValues := TList<string>.Create;
  FDataVersion := 0;
  FStoredDataVersion := -1;
end;

destructor TPrismDashboardChart.Destroy;
begin
  FreeAndNil(FSeries);
  FreeAndNil(FSlices);
  FreeAndNil(FPoints);
  FreeAndNil(FHeatValues);
  inherited;
end;

procedure TPrismDashboardChart.AddHeatmapValue(AXIndex, AYIndex: Integer; AValue: Double);
begin
  FHeatValues.Add('[' + IntToStr(AXIndex) + ',' + IntToStr(AYIndex) + ',' + JsonNumber(AValue) + ']');
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.AddPoint(AX, AY: Double; const ASeriesName: string);
var
  vPoint: TPrismDashboardChartPoint;
begin
  vPoint := TPrismDashboardChartPoint.Create;
  vPoint.X := AX;
  vPoint.Y := AY;
  vPoint.SeriesName := ASeriesName;
  FPoints.Add(vPoint);
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.AddSeries(const AName: string; const AValues: TArray<Double>;
  AKind: TPrismDashboardChartSeriesKind);
var
  vSeries: TPrismDashboardChartSeries;
begin
  vSeries := TPrismDashboardChartSeries.Create;
  vSeries.Name := AName;
  vSeries.Values := AValues;
  vSeries.Kind := AKind;
  FSeries.Add(vSeries);
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.AddSlice(const ALabel: string; AValue: Double; const AColor: string);
var
  vSlice: TPrismDashboardChartSlice;
begin
  vSlice := TPrismDashboardChartSlice.Create;
  vSlice.LabelText := ALabel;
  vSlice.Value := AValue;
  vSlice.Color := AColor;
  FSlices.Add(vSlice);
  Inc(FDataVersion);
end;

function TPrismDashboardChart.BuildOptionJSON: string;
var
  I, J: Integer;
  vCats, vSeries, vData, vItem, vColors, vScatterGroups: string;
  vSeriesObj: TPrismDashboardChartSeries;
  vSlice: TPrismDashboardChartSlice;
  vPoint: TPrismDashboardChartPoint;
  vNames: TStringList;
  vGroup: string;
begin
  case FChartType of
    DashboardChartPie:
      begin
        vData := '';
        vColors := '';
        for I := 0 to FSlices.Count - 1 do
        begin
          vSlice := FSlices[I];
          if vData <> '' then
            vData := vData + ',';
          vData := vData + '{name:' + JsonString(vSlice.LabelText) + ',value:' + JsonNumber(vSlice.Value) + '}';
          if vSlice.Color <> '' then
          begin
            if vColors <> '' then
              vColors := vColors + ',';
            vColors := vColors + JsonString(vSlice.Color);
          end;
        end;
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'tooltip:{trigger:"item"},' +
          BuildLegendJSON + ',';
        if vColors <> '' then
          Result := Result + 'color:[' + vColors + '],';
        Result := Result +
          'series:[{type:"pie",radius:' +
          IfThen(FDonut, '["45%","70%"]', '"65%"') +
          ',data:[' + vData + ']}]}';
      end;

    DashboardChartGauge:
      begin
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'series:[{type:"gauge",min:' + JsonNumber(FGaugeMin) + ',max:' + JsonNumber(FGaugeMax) +
          ',progress:{show:true},detail:{formatter:"{value}"},data:[{value:' +
          JsonNumber(FGaugeValue) + ',name:' + JsonString(FChartTitle) + '}]}]}';
      end;

    DashboardChartRadar:
      begin
        vCats := '';
        for I := 0 to High(FCategories) do
        begin
          if vCats <> '' then
            vCats := vCats + ',';
          vCats := vCats + '{name:' + JsonString(FCategories[I]) + '}';
        end;
        vSeries := '';
        for I := 0 to FSeries.Count - 1 do
        begin
          vSeriesObj := FSeries[I];
          vData := '';
          for J := 0 to High(vSeriesObj.Values) do
          begin
            if vData <> '' then
              vData := vData + ',';
            vData := vData + JsonNumber(vSeriesObj.Values[J]);
          end;
          if vSeries <> '' then
            vSeries := vSeries + ',';
          vSeries := vSeries + '{name:' + JsonString(vSeriesObj.Name) + ',value:[' + vData + ']}';
        end;
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'tooltip:{},' + BuildLegendJSON + ',radar:{indicator:[' + vCats + ']},' +
          'series:[{type:"radar",data:[' + vSeries + ']}]}';
      end;

    DashboardChartFunnel:
      begin
        vData := '';
        for I := 0 to FSlices.Count - 1 do
        begin
          vSlice := FSlices[I];
          if vData <> '' then
            vData := vData + ',';
          vData := vData + '{name:' + JsonString(vSlice.LabelText) + ',value:' + JsonNumber(vSlice.Value) + '}';
        end;
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'tooltip:{trigger:"item"},' +
          'series:[{type:"funnel",left:"10%",width:"80%",data:[' + vData + ']}]}';
      end;

    DashboardChartScatter:
      begin
        vNames := TStringList.Create;
        try
          vNames.Sorted := True;
          vNames.Duplicates := dupIgnore;
          for I := 0 to FPoints.Count - 1 do
            if Trim(FPoints[I].SeriesName) <> '' then
              vNames.Add(FPoints[I].SeriesName)
            else
              vNames.Add('Series');
          vSeries := '';
          for I := 0 to vNames.Count - 1 do
          begin
            vGroup := vNames[I];
            vData := '';
            for J := 0 to FPoints.Count - 1 do
            begin
              vPoint := FPoints[J];
              if SameText(IfThen(Trim(vPoint.SeriesName) = '', 'Series', vPoint.SeriesName), vGroup) then
              begin
                if vData <> '' then
                  vData := vData + ',';
                vData := vData + '[' + JsonNumber(vPoint.X) + ',' + JsonNumber(vPoint.Y) + ']';
              end;
            end;
            if vSeries <> '' then
              vSeries := vSeries + ',';
            vSeries := vSeries + '{name:' + JsonString(vGroup) + ',type:"scatter",data:[' + vData + ']}';
          end;
          Result :=
            '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
            'tooltip:{trigger:"item"},xAxis:{},yAxis:{},' + BuildLegendJSON + ',series:[' + vSeries + ']}';
        finally
          vNames.Free;
        end;
      end;

    DashboardChartHeatmap:
      begin
        vCats := '';
        for I := 0 to High(FXHeat) do
        begin
          if vCats <> '' then
            vCats := vCats + ',';
          vCats := vCats + JsonString(FXHeat[I]);
        end;
        vData := '';
        for I := 0 to High(FYHeat) do
        begin
          if vData <> '' then
            vData := vData + ',';
          vData := vData + JsonString(FYHeat[I]);
        end;
        vItem := '';
        for I := 0 to FHeatValues.Count - 1 do
        begin
          if vItem <> '' then
            vItem := vItem + ',';
          vItem := vItem + FHeatValues[I];
        end;
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'tooltip:{position:"top"},' +
          'grid:{height:"60%",top:"15%"},' +
          'xAxis:{type:"category",data:[' + vCats + '],splitArea:{show:true}},' +
          'yAxis:{type:"category",data:[' + vData + '],splitArea:{show:true}},' +
          'visualMap:{min:0,max:10,calculable:true,orient:"horizontal",left:"center",bottom:"2%"},' +
          'series:[{type:"heatmap",data:[' + vItem + '],label:{show:true}}]}';
      end;

  else
    begin
      { Bar, StackedBar, Line, Area, Combo }
      vCats := '';
      for I := 0 to High(FCategories) do
      begin
        if vCats <> '' then
          vCats := vCats + ',';
        vCats := vCats + JsonString(FCategories[I]);
      end;

      vSeries := '';
      for I := 0 to FSeries.Count - 1 do
      begin
        vSeriesObj := FSeries[I];
        vData := '';
        for J := 0 to High(vSeriesObj.Values) do
        begin
          if vData <> '' then
            vData := vData + ',';
          vData := vData + JsonNumber(vSeriesObj.Values[J]);
        end;

        case FChartType of
          DashboardChartLine:
            vItem := '{name:' + JsonString(vSeriesObj.Name) + ',type:"line",data:[' + vData + ']}';
          DashboardChartArea:
            vItem := '{name:' + JsonString(vSeriesObj.Name) + ',type:"line",areaStyle:{},data:[' + vData + ']}';
          DashboardChartStackedBar:
            vItem := '{name:' + JsonString(vSeriesObj.Name) + ',type:"bar",stack:"total",data:[' + vData + ']}';
          DashboardChartCombo:
            if vSeriesObj.Kind = DashboardChartSeriesLine then
              vItem := '{name:' + JsonString(vSeriesObj.Name) + ',type:"line",data:[' + vData + ']}'
            else
              vItem := '{name:' + JsonString(vSeriesObj.Name) + ',type:"bar",data:[' + vData + ']}';
        else
          vItem := '{name:' + JsonString(vSeriesObj.Name) + ',type:"bar",data:[' + vData + ']}';
        end;

        if vSeries <> '' then
          vSeries := vSeries + ',';
        vSeries := vSeries + vItem;
      end;

      if FHorizontal then
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'tooltip:{trigger:"axis"},' + BuildLegendJSON + ',' +
          'grid:{left:8,right:24,containLabel:true},' +
          'yAxis:{type:"category",data:[' + vCats + ']},xAxis:{type:"value"},' +
          'series:[' + vSeries + ']}'
      else
        Result :=
          '{title:{text:' + JsonString(FChartTitle) + ',left:"center"},' +
          'tooltip:{trigger:"axis"},' + BuildLegendJSON + ',' +
          'xAxis:{type:"category",data:[' + vCats + ']},yAxis:{type:"value"},' +
          'series:[' + vSeries + ']}';
    end;
  end;
end;

procedure TPrismDashboardChart.ClearHeatmap;
begin
  SetLength(FXHeat, 0);
  SetLength(FYHeat, 0);
  FHeatValues.Clear;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.ClearPoints;
begin
  FPoints.Clear;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.ClearSeries;
begin
  FSeries.Clear;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.ClearSlices;
begin
  FSlices.Clear;
  Inc(FDataVersion);
end;

function TPrismDashboardChart.EnsureScriptLoader: string;
begin
  Result :=
    '(function(cb){' +
    'if(window.echarts){cb();return;}' +
    'if(window.__d2bEchartsLoading){window.__d2bEchartsLoading.push(cb);return;}' +
    'window.__d2bEchartsLoading=[cb];' +
    'var s=document.createElement("script");' +
    's.src="https://cdn.jsdelivr.net/npm/echarts@5.5.1/dist/echarts.min.js";' +
    's.onload=function(){var q=window.__d2bEchartsLoading||[];window.__d2bEchartsLoading=null;for(var i=0;i<q.length;i++)q[i]();};' +
    'document.head.appendChild(s);' +
    '})';
end;

function TPrismDashboardChart.GetChartTitle: string;
begin
  Result := FChartTitle;
end;

function TPrismDashboardChart.GetChartType: TPrismDashboardChartType;
begin
  Result := FChartType;
end;

function TPrismDashboardChart.GetDonut: Boolean;
begin
  Result := FDonut;
end;

function TPrismDashboardChart.GetGaugeMax: Double;
begin
  Result := FGaugeMax;
end;

function TPrismDashboardChart.GetGaugeMin: Double;
begin
  Result := FGaugeMin;
end;

function TPrismDashboardChart.GetGaugeValue: Double;
begin
  Result := FGaugeValue;
end;

function TPrismDashboardChart.GetHeight: Integer;
begin
  Result := FHeight;
end;

function TPrismDashboardChart.GetHorizontal: Boolean;
begin
  Result := FHorizontal;
end;

function TPrismDashboardChart.GetLegendPosition: TPrismDashboardLegendPosition;
begin
  Result := FLegendPosition;
end;

function TPrismDashboardChart.GetLegendFontSize: Integer;
begin
  Result := FLegendFontSize;
end;

procedure TPrismDashboardChart.SetLegendPosition(const Value: TPrismDashboardLegendPosition);
begin
  FLegendPosition := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetLegendFontSize(const Value: Integer);
begin
  if Value >= 0 then
  begin
    FLegendFontSize := Value;
    Inc(FDataVersion);
  end;
end;

{ Builds the ECharts "legend" option. Default position keeps the previous behavior
  of each chart type (pie: left/vertical, others: bottom), so existing apps do not change. }
function TPrismDashboardChart.BuildLegendJSON: string;
var
  vPos: TPrismDashboardLegendPosition;
begin
  vPos := FLegendPosition;
  if vPos = DashboardLegendDefault then
    if FChartType = DashboardChartPie then
      vPos := DashboardLegendLeft
    else
      vPos := DashboardLegendBottom;

  case vPos of
    DashboardLegendLeft:   Result := 'orient:"vertical",left:"left"';
    DashboardLegendRight:  Result := 'orient:"vertical",right:0';
    DashboardLegendTop:    Result := 'top:28';
    DashboardLegendHidden: Result := 'show:false';
  else
    Result := 'bottom:0';
  end;

  if (FLegendFontSize > 0) and (vPos <> DashboardLegendHidden) then
    Result := Result + ',textStyle:{fontSize:' + IntToStr(FLegendFontSize) + '}';

  { Explicit position: "scroll" legend never wraps into several rows (a wrapped bottom legend grows
    upward and overlaps the chart on narrow screens); it pages with arrows when it does not fit. }
  if (FLegendPosition <> DashboardLegendDefault) and (vPos <> DashboardLegendHidden) then
    Result := 'type:"scroll",' + Result;

  Result := 'legend:{' + Result + '}';
end;

procedure TPrismDashboardChart.Initialize;
begin
  inherited;
  FStoredDataVersion := FDataVersion;
end;

function TPrismDashboardChart.IsDashboardChart: Boolean;
begin
  Result := True;
end;

function TPrismDashboardChart.GetEnableComponentState: Boolean;
begin
  Result := False;
end;

procedure TPrismDashboardChart.ProcessComponentState(const ComponentStateInfo: TJSONObject);
begin
  { Chart is display-only; no client state to apply. }
end;

procedure TPrismDashboardChart.ProcessEventParameters(Event: IPrismControlEvent;
  Parameters: TStrings);
begin
  { No event parameters. }
end;

function TPrismDashboardChart.JsonNumber(const AValue: Double): string;
begin
  Result := StringReplace(FloatToStr(AValue), ',', '.', [rfReplaceAll]);
end;

function TPrismDashboardChart.JsonString(const AText: string): string;
begin
  Result := FormatValueHTML(AText);
end;

procedure TPrismDashboardChart.ProcessHTML;
var
  vId: string;
  vOpt: string;
begin
  inherited;
  vId := AnsiUpperCase(NamePrefix);
  vOpt := BuildOptionJSON;
  HTMLControl :=
    '<div ' + HTMLCore + '>' +
    '<div class="card h-100 shadow-sm border-0"><div class="card-body p-2">' +
    '<div id="' + vId + '_CHART" style="width:100%;height:' + IntToStr(FHeight) + 'px;"></div>' +
    '</div></div></div>' +
    '<script>' +
    EnsureScriptLoader + '(function(){' +
    'var el=document.getElementById("' + vId + '_CHART");' +
    'if(!el)return;' +
    'var c=echarts.getInstanceByDom(el)||echarts.init(el);' +
    'c.setOption(' + vOpt + ',true);' +
    'window.addEventListener("resize",function(){c.resize();});' +
    '});' +
    '</script>';
end;

procedure TPrismDashboardChart.Rebuild;
begin
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetCategories(const ACategories: TArray<string>);
begin
  FCategories := ACategories;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetChartTitle(const Value: string);
begin
  FChartTitle := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetChartType(const Value: TPrismDashboardChartType);
begin
  FChartType := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetDonut(const Value: Boolean);
begin
  FDonut := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetGaugeMax(const Value: Double);
begin
  FGaugeMax := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetGaugeMin(const Value: Double);
begin
  FGaugeMin := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetGaugeValue(const Value: Double);
begin
  FGaugeValue := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetHeatmapCategories(const AXCategories, AYCategories: TArray<string>);
begin
  FXHeat := AXCategories;
  FYHeat := AYCategories;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.SetHeight(const Value: Integer);
begin
  if Value > 0 then
    FHeight := Value;
end;

procedure TPrismDashboardChart.SetHorizontal(const Value: Boolean);
begin
  FHorizontal := Value;
  Inc(FDataVersion);
end;

procedure TPrismDashboardChart.UpdateServerControls(var ScriptJS: TStrings; AForceUpdate: Boolean);
var
  vId: string;
  vOpt: string;
begin
  inherited;
  if AForceUpdate or (FStoredDataVersion <> FDataVersion) then
  begin
    FStoredDataVersion := FDataVersion;
    vId := AnsiUpperCase(NamePrefix);
    vOpt := BuildOptionJSON;
    { Prefer direct setOption when ECharts is already on the page.
      Avoid nesting EnsureScriptLoader IIFEs inside UpdateServerControls
      (joined with spaces by TPrismForm) which can break eval and leave the loader up. }
    ScriptJS.Add(
      'try{' +
      'var _el=document.getElementById("' + vId + '_CHART");' +
      'if(_el&&window.echarts){' +
      'var _c=echarts.getInstanceByDom(_el)||echarts.init(_el);' +
      '_c.setOption(' + vOpt + ',true);' +
      '}' +
      '}catch(_e){}'
    );
  end;
end;

end.
