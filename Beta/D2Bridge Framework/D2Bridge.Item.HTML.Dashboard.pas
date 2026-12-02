{
 +--------------------------------------------------------------------------+
  D2Bridge Framework Content

  Author: Talis Jonatas Gomes
  Email: talisjonatas@me.com

  This source code is distributed under the terms of the
  GNU Lesser General Public License (LGPL) version 2.1.
 +--------------------------------------------------------------------------+
}

{$I D2Bridge.inc}

unit D2Bridge.Item.HTML.Dashboard;

{$IFDEF FPC}

{$ENDIF}

interface

uses
  Classes, SysUtils, Generics.Collections,
  Prism.Interfaces,
  D2Bridge.ItemCommon, D2Bridge.Item, D2Bridge.BaseClass, D2Bridge.Item.VCLObj,
  D2Bridge.Interfaces;

type
  TD2BridgeItemHTMLStatCard = class(TD2BridgeItem, ID2BridgeItemHTMLStatCard)
  private
    FD2BridgeItem: TD2BridgeItem;
    FTitle: string;
    FValue: string;
    FTrend: string;
    FSubTitle: string;
    FIconClass: string;
    FColSize: string;
    FAccentColor: string;
    FBackgroundColor: string;
    procedure BeginReader;
    procedure EndReader;
    function GetTitle: string;
    procedure SetTitle(const Value: string);
    function GetValue: string;
    procedure SetValue(const Value: string);
    function GetTrend: string;
    procedure SetTrend(const Value: string);
    function GetSubTitle: string;
    procedure SetSubTitle(const Value: string);
    function GetIconClass: string;
    procedure SetIconClass(const Value: string);
    function GetColSize: string;
    procedure SetColSize(const Value: string);
    function GetAccentColor: string;
    procedure SetAccentColor(const Value: string);
    function GetBackgroundColor: string;
    procedure SetBackgroundColor(const Value: string);
    procedure SyncPrism;
  public
    constructor Create(AOwner: TD2BridgeClass); override;
    destructor Destroy; override;

    function PrismStatCard: IPrismStatCard;

    procedure PreProcess; override;
    procedure Render; override;
    procedure RenderHTML; override;

    property Title: string read GetTitle write SetTitle;
    property Value: string read GetValue write SetValue;
    property Trend: string read GetTrend write SetTrend;
    property SubTitle: string read GetSubTitle write SetSubTitle;
    property IconClass: string read GetIconClass write SetIconClass;
    property ColSize: string read GetColSize write SetColSize;
    property AccentColor: string read GetAccentColor write SetAccentColor;
    property BackgroundColor: string read GetBackgroundColor write SetBackgroundColor;
    property BaseClass;
  end;

  TD2BridgeItemHTMLDashboard = class(TD2BridgeItem, ID2BridgeItemHTMLDashboard)
  private
    FD2BridgeItem: TD2BridgeItem;
    FD2BridgeItems: TD2BridgeItems;
    FTitle: string;
    FColSize: string;
    procedure BeginReader;
    procedure EndReader;
    function GetTitle: string;
    procedure SetTitle(const Value: string);
    function GetColSize: string;
    procedure SetColSize(const Value: string);
  public
    constructor Create(AOwner: TD2BridgeClass); override;
    destructor Destroy; override;

    function Items: ID2BridgeAddItems;
    function AddStatCard(
      ATitle: string;
      AValue: string = '';
      ATrend: string = '';
      AIconClass: string = '';
      AColSize: string = '';
      AItemID: string = '';
      ACSSClass: string = '';
      AHTMLExtras: string = '';
      AHTMLStyle: string = ''
    ): ID2BridgeItemHTMLStatCard;
    function AddContentCard(AColSize: string = ''; AItemID: string = ''; ACSSClass: string = ''; AHTMLExtras: string = ''; AHTMLStyle: string = ''): ID2BridgeItemHTMLCard;
    function AddChartBar(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartStackedBar(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartPie(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''; ADonut: Boolean = False): ID2BridgeItemHTMLDashboardChart;
    function AddChartLine(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartArea(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartCombo(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartGauge(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartRadar(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartScatter(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartFunnel(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;
    function AddChartHeatmap(ATitle: string = ''; AColSize: string = ''; AItemID: string = ''): ID2BridgeItemHTMLDashboardChart;

    procedure PreProcess; override;
    procedure Render; override;
    procedure RenderHTML; override;

    property Title: string read GetTitle write SetTitle;
    property ColSize: string read GetColSize write SetColSize;
    property BaseClass;
  end;

implementation

uses
  Prism.Forms.Controls, Prism.StatCard, Prism.Forms, Prism.Util, D2Bridge.Util;

{ TD2BridgeItemHTMLStatCard }

constructor TD2BridgeItemHTMLStatCard.Create(AOwner: TD2BridgeClass);
begin
  FD2BridgeItem := inherited Create(AOwner);
  FPrismControl := TPrismStatCard.Create(BaseClass.PrismSession);
  FPrismControl.Name := ItemID;
  FD2BridgeItem.OnBeginReader := BeginReader;
  FD2BridgeItem.OnEndReader := EndReader;
end;

destructor TD2BridgeItemHTMLStatCard.Destroy;
var
  vPrismControl: TPrismControl;
begin
  try
    if Assigned(FPrismControl) then
      if not Assigned(FPrismControl.Form) then
      begin
        vPrismControl := (FPrismControl as TPrismControl);
        FPrismControl := nil;
        vPrismControl.Free;
      end;
  except
  end;
  inherited;
end;

procedure TD2BridgeItemHTMLStatCard.BeginReader;
begin
  (BaseClass.Form as TPrismForm).AddControl(FPrismControl);
end;

procedure TD2BridgeItemHTMLStatCard.EndReader;
begin
end;

function TD2BridgeItemHTMLStatCard.GetAccentColor: string;
begin
  Result := FAccentColor;
end;

function TD2BridgeItemHTMLStatCard.GetBackgroundColor: string;
begin
  Result := FBackgroundColor;
end;

function TD2BridgeItemHTMLStatCard.GetColSize: string;
begin
  Result := FColSize;
end;

function TD2BridgeItemHTMLStatCard.GetIconClass: string;
begin
  Result := FIconClass;
end;

function TD2BridgeItemHTMLStatCard.GetSubTitle: string;
begin
  Result := FSubTitle;
end;

function TD2BridgeItemHTMLStatCard.GetTitle: string;
begin
  Result := FTitle;
end;

function TD2BridgeItemHTMLStatCard.GetTrend: string;
begin
  Result := FTrend;
end;

function TD2BridgeItemHTMLStatCard.GetValue: string;
begin
  Result := FValue;
end;

procedure TD2BridgeItemHTMLStatCard.PreProcess;
begin
end;

function TD2BridgeItemHTMLStatCard.PrismStatCard: IPrismStatCard;
begin
  Result := GetPrismControl as IPrismStatCard;
end;

procedure TD2BridgeItemHTMLStatCard.Render;
begin
  BaseClass.HTML.Render.Body.Add(
    '{%' + TrataHTMLTag(
      ItemPrefixID + ' class="d2bridgestatcard ' + Trim(FColSize) + ' ' + Trim(CSSClasses) +
      '" style="' + GetHTMLStyle + '" ' + HTMLExtras
    ) + '%}'
  );
end;

procedure TD2BridgeItemHTMLStatCard.RenderHTML;
begin
end;

procedure TD2BridgeItemHTMLStatCard.SetAccentColor(const Value: string);
begin
  FAccentColor := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetBackgroundColor(const Value: string);
begin
  FBackgroundColor := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetColSize(const Value: string);
begin
  FColSize := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetIconClass(const Value: string);
begin
  FIconClass := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetSubTitle(const Value: string);
begin
  FSubTitle := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetTitle(const Value: string);
begin
  FTitle := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetTrend(const Value: string);
begin
  FTrend := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SetValue(const Value: string);
begin
  FValue := Value;
  SyncPrism;
end;

procedure TD2BridgeItemHTMLStatCard.SyncPrism;
begin
  if Assigned(FPrismControl) then
    with PrismStatCard do
    begin
      Title := FTitle;
      Value := FValue;
      Trend := FTrend;
      SubTitle := FSubTitle;
      IconClass := FIconClass;
      ColSize := FColSize;
      AccentColor := FAccentColor;
      BackgroundColor := FBackgroundColor;
    end;
end;

{ TD2BridgeItemHTMLDashboard }

constructor TD2BridgeItemHTMLDashboard.Create(AOwner: TD2BridgeClass);
begin
  FD2BridgeItem := inherited Create(AOwner);
  FD2BridgeItems := TD2BridgeItems.Create(AOwner);
  FD2BridgeItem.OnBeginReader := BeginReader;
  FD2BridgeItem.OnEndReader := EndReader;
end;

destructor TD2BridgeItemHTMLDashboard.Destroy;
begin
  FreeAndNil(FD2BridgeItems);
  inherited;
end;

function TD2BridgeItemHTMLDashboard.AddStatCard(
  ATitle, AValue, ATrend, AIconClass, AColSize, AItemID, ACSSClass, AHTMLExtras, AHTMLStyle: string
): ID2BridgeItemHTMLStatCard;
begin
  Result := FD2BridgeItems.Add.StatCard(ATitle, AValue, ATrend, AIconClass, AColSize, AItemID, ACSSClass, AHTMLExtras, AHTMLStyle);
end;

function TD2BridgeItemHTMLDashboard.AddContentCard(AColSize, AItemID, ACSSClass, AHTMLExtras, AHTMLStyle: string): ID2BridgeItemHTMLCard;
begin
  Result := FD2BridgeItems.Add.ContentCard(AColSize, AItemID, ACSSClass, AHTMLExtras, AHTMLStyle);
end;

function TD2BridgeItemHTMLDashboard.AddChartBar(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartBar(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartStackedBar(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartStackedBar(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartPie(ATitle, AColSize, AItemID: string; ADonut: Boolean): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartPie(ATitle, AColSize, AItemID, ADonut);
end;

function TD2BridgeItemHTMLDashboard.AddChartLine(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartLine(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartArea(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartArea(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartCombo(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartCombo(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartGauge(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartGauge(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartRadar(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartRadar(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartScatter(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartScatter(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartFunnel(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartFunnel(ATitle, AColSize, AItemID);
end;

function TD2BridgeItemHTMLDashboard.AddChartHeatmap(ATitle, AColSize, AItemID: string): ID2BridgeItemHTMLDashboardChart;
begin
  Result := FD2BridgeItems.Add.ChartHeatmap(ATitle, AColSize, AItemID);
end;

procedure TD2BridgeItemHTMLDashboard.BeginReader;
begin
end;

procedure TD2BridgeItemHTMLDashboard.EndReader;
begin
end;

function TD2BridgeItemHTMLDashboard.GetColSize: string;
begin
  Result := FColSize;
end;

function TD2BridgeItemHTMLDashboard.GetTitle: string;
begin
  Result := FTitle;
end;

function TD2BridgeItemHTMLDashboard.Items: ID2BridgeAddItems;
begin
  Result := FD2BridgeItems;
end;

procedure TD2BridgeItemHTMLDashboard.PreProcess;
begin
end;

procedure TD2BridgeItemHTMLDashboard.Render;
begin
  with BaseClass.HTML.Render.Body do
    Add(
      '<div id="' + AnsiUpperCase(ItemPrefixID) + '" class="d2bridgedashboard ' +
      Trim(FColSize) + ' ' + Trim(CSSClasses) + '" style="' + HtmlStyle + '" ' + HtmlExtras + '>'
    );

  if FTitle <> '' then
    with BaseClass.HTML.Render.Body do
      Add('<h4 class="mb-3">' + FormatTextHTML(FTitle) + '</h4>');

  if FD2BridgeItems.Items.Count > 0 then
    BaseClass.RenderD2Bridge(FD2BridgeItems.Items);

  with BaseClass.HTML.Render.Body do
    Add('</div>');
end;

procedure TD2BridgeItemHTMLDashboard.RenderHTML;
begin
end;

procedure TD2BridgeItemHTMLDashboard.SetColSize(const Value: string);
begin
  FColSize := Value;
end;

procedure TD2BridgeItemHTMLDashboard.SetTitle(const Value: string);
begin
  FTitle := Value;
end;

end.
