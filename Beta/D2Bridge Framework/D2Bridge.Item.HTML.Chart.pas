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

unit D2Bridge.Item.HTML.Chart;

{$IFDEF FPC}

{$ENDIF}

interface

uses
  Classes, SysUtils,
  Prism.Interfaces, Prism.Types,
  D2Bridge.Item, D2Bridge.BaseClass, D2Bridge.Interfaces;

type
  TD2BridgeItemHTMLDashboardChart = class(TD2BridgeItem, ID2BridgeItemHTMLDashboardChart)
  private
    FD2BridgeItem: TD2BridgeItem;
    FColSize: string;
    FChartTitle: string;
    procedure BeginReader;
    procedure EndReader;
    function GetColSize: string;
    procedure SetColSize(const Value: string);
    function GetChartTitle: string;
    procedure SetChartTitle(const Value: string);
  public
    constructor Create(AOwner: TD2BridgeClass; AChartType: TPrismDashboardChartType); reintroduce;
    destructor Destroy; override;

    function PrismChart: IPrismDashboardChart;

    procedure PreProcess; override;
    procedure Render; override;
    procedure RenderHTML; override;

    property ColSize: string read GetColSize write SetColSize;
    property ChartTitle: string read GetChartTitle write SetChartTitle;
    property BaseClass;
  end;

implementation

uses
  Prism.Forms.Controls, Prism.Dashboard.Chart, Prism.Forms, D2Bridge.Util;

{ TD2BridgeItemHTMLDashboardChart }

constructor TD2BridgeItemHTMLDashboardChart.Create(AOwner: TD2BridgeClass;
  AChartType: TPrismDashboardChartType);
begin
  FD2BridgeItem := inherited Create(AOwner);
  FPrismControl := TPrismDashboardChart.Create(BaseClass.PrismSession);
  FPrismControl.Name := ItemID;
  PrismChart.ChartType := AChartType;
  FD2BridgeItem.OnBeginReader := BeginReader;
  FD2BridgeItem.OnEndReader := EndReader;
end;

destructor TD2BridgeItemHTMLDashboardChart.Destroy;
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

procedure TD2BridgeItemHTMLDashboardChart.BeginReader;
begin
  (BaseClass.Form as TPrismForm).AddControl(FPrismControl);
end;

procedure TD2BridgeItemHTMLDashboardChart.EndReader;
begin
end;

function TD2BridgeItemHTMLDashboardChart.GetChartTitle: string;
begin
  Result := FChartTitle;
end;

function TD2BridgeItemHTMLDashboardChart.GetColSize: string;
begin
  Result := FColSize;
end;

procedure TD2BridgeItemHTMLDashboardChart.PreProcess;
begin
end;

function TD2BridgeItemHTMLDashboardChart.PrismChart: IPrismDashboardChart;
begin
  Result := GetPrismControl as IPrismDashboardChart;
end;

procedure TD2BridgeItemHTMLDashboardChart.Render;
begin
  if FChartTitle <> '' then
    PrismChart.ChartTitle := FChartTitle;
  BaseClass.HTML.Render.Body.Add(
    '{%' + TrataHTMLTag(
      ItemPrefixID + ' class="d2bridgechart ' + Trim(FColSize) + ' ' + Trim(CSSClasses) +
      '" style="' + GetHTMLStyle + '" ' + HTMLExtras
    ) + '%}'
  );
end;

procedure TD2BridgeItemHTMLDashboardChart.RenderHTML;
begin
end;

procedure TD2BridgeItemHTMLDashboardChart.SetChartTitle(const Value: string);
begin
  FChartTitle := Value;
  if Assigned(FPrismControl) then
    PrismChart.ChartTitle := Value;
end;

procedure TD2BridgeItemHTMLDashboardChart.SetColSize(const Value: string);
begin
  FColSize := Value;
end;

end.
