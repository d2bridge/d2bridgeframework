{
 +--------------------------------------------------------------------------+
  D2Bridge Framework Content

  Author: Talis Jonatas Gomes
  Email: talisjonatas@me.com

  This source code is distributed under the terms of the
  GNU Lesser General Public License (LGPL) version 2.1.

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Lesser General Public License as published by
  the Free Software Foundation; either version 2.1 of the License, or
  (at your option) any later version.

  This library is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
  GNU Lesser General Public License for more details.

  You should have received a copy of the GNU Lesser General Public License
  along with this library; if not, see <https://www.gnu.org/licenses/>.

  If you use this software in a product, an acknowledgment in the product
  documentation would be appreciated but is not required.

  God bless you
 +--------------------------------------------------------------------------+
}

{$I ..\D2Bridge.inc}

unit Prism.StatCard;

{$IFDEF FPC}

{$ENDIF}

interface

uses
  Classes, SysUtils, Types, D2Bridge.JSON,
  Prism.Forms.Controls, Prism.Interfaces, Prism.Types;

type
  TPrismStatCard = class(TPrismControl, IPrismStatCard)
  private
    FTitle: string;
    FValue: string;
    FTrend: string;
    FSubTitle: string;
    FIconClass: string;
    FColSize: string;
    FAccentColor: string;
    FBackgroundColor: string;
    FStoredTitle: string;
    FStoredValue: string;
    FStoredTrend: string;
    FStoredSubTitle: string;
    FStoredIconClass: string;
    FStoredAccentColor: string;
    FStoredBackgroundColor: string;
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
    function TrendCSSClass(const ATrend: string): string;
    function EffectiveSubTitle: string;
  protected
    procedure Initialize; override;
    procedure ProcessHTML; override;
    procedure UpdateServerControls(var ScriptJS: TStrings; AForceUpdate: Boolean); override;
    procedure ProcessEventParameters(Event: IPrismControlEvent; Parameters: TStrings); override;
    procedure ProcessComponentState(const ComponentStateInfo: TJSONObject); override;
    function GetEnableComponentState: Boolean; override;
    function IsStatCard: Boolean; override;
  public
    constructor Create(AOwner: TObject); override;

    property Title: string read GetTitle write SetTitle;
    property Value: string read GetValue write SetValue;
    property Trend: string read GetTrend write SetTrend;
    property SubTitle: string read GetSubTitle write SetSubTitle;
    property IconClass: string read GetIconClass write SetIconClass;
    property ColSize: string read GetColSize write SetColSize;
    property AccentColor: string read GetAccentColor write SetAccentColor;
    property BackgroundColor: string read GetBackgroundColor write SetBackgroundColor;
  end;

implementation

uses
  Prism.Util;

{ TPrismStatCard }

constructor TPrismStatCard.Create(AOwner: TObject);
begin
  inherited;
  FTitle := '';
  FValue := '';
  FTrend := '';
  FSubTitle := '';
  FIconClass := '';
  FColSize := '';
  FAccentColor := '';
  FBackgroundColor := '';
end;

function TPrismStatCard.EffectiveSubTitle: string;
begin
  if Trim(FSubTitle) <> '' then
    Result := FSubTitle
  else
    Result := FTrend;
end;

function TPrismStatCard.GetAccentColor: string;
begin
  Result := FAccentColor;
end;

function TPrismStatCard.GetBackgroundColor: string;
begin
  Result := FBackgroundColor;
end;

function TPrismStatCard.GetColSize: string;
begin
  Result := FColSize;
end;

function TPrismStatCard.GetIconClass: string;
begin
  Result := FIconClass;
end;

function TPrismStatCard.GetSubTitle: string;
begin
  Result := FSubTitle;
end;

function TPrismStatCard.GetTitle: string;
begin
  Result := FTitle;
end;

function TPrismStatCard.GetTrend: string;
begin
  Result := FTrend;
end;

function TPrismStatCard.GetValue: string;
begin
  Result := FValue;
end;

procedure TPrismStatCard.Initialize;
begin
  inherited;
  FStoredTitle := FTitle;
  FStoredValue := FValue;
  FStoredTrend := FTrend;
  FStoredSubTitle := FSubTitle;
  FStoredIconClass := FIconClass;
  FStoredAccentColor := FAccentColor;
  FStoredBackgroundColor := FBackgroundColor;
end;

function TPrismStatCard.IsStatCard: Boolean;
begin
  Result := True;
end;

function TPrismStatCard.GetEnableComponentState: Boolean;
begin
  Result := False;
end;

procedure TPrismStatCard.ProcessComponentState(const ComponentStateInfo: TJSONObject);
begin
  { StatCard is display-only; no client state to apply. }
end;

procedure TPrismStatCard.ProcessEventParameters(Event: IPrismControlEvent;
  Parameters: TStrings);
begin
  { No event parameters. }
end;

procedure TPrismStatCard.ProcessHTML;
var
  vIcon: string;
  vTrendClass: string;
  vSub: string;
  vCardStyle: string;
  vIconStyle: string;
  vTitleStyle: string;
begin
  inherited;

  vSub := EffectiveSubTitle;
  vTrendClass := TrendCSSClass(FStoredTrend);
  if (Trim(FStoredSubTitle) <> '') and (Trim(FStoredTrend) <> '') and
     (not SameText(FStoredSubTitle, FStoredTrend)) then
    vTrendClass := 'text-muted';

  vCardStyle := '';
  if Trim(FStoredBackgroundColor) <> '' then
    vCardStyle := vCardStyle + 'background:' + FStoredBackgroundColor + ';';
  if Trim(FStoredAccentColor) <> '' then
    vCardStyle := vCardStyle + 'border:1px solid ' + FStoredAccentColor + ';';

  vTitleStyle := '';
  vIconStyle := '';
  if Trim(FStoredAccentColor) <> '' then
  begin
    vTitleStyle := ' style="color:' + FStoredAccentColor + ';"';
    vIconStyle := ' style="color:' + FStoredAccentColor + ';"';
  end;

  if Trim(FStoredIconClass) <> '' then
    vIcon := '<i class="' + FStoredIconClass + ' fa-2x"' + vIconStyle + '></i>'
  else
    vIcon := '';

  HTMLControl :=
    '<div ' + HTMLCore + '>' +
    '<div class="card h-100 shadow-sm border-0" style="' + vCardStyle + '">' +
    '<div class="card-body">' +
    '<div class="d-flex align-items-start justify-content-between">' +
    '<div class="me-2">' +
    '<div class="text-muted small" id="' + AnsiUpperCase(NamePrefix) + '_TITLE"' + vTitleStyle + '>' +
    FormatTextHTML(FStoredTitle) + '</div>' +
    '<div class="fs-4 fw-semibold" id="' + AnsiUpperCase(NamePrefix) + '_VALUE"' + vTitleStyle + '>' +
    FormatTextHTML(FStoredValue) + '</div>' +
    '<div class="small ' + vTrendClass + '" id="' + AnsiUpperCase(NamePrefix) + '_TREND">' +
    FormatTextHTML(vSub) + '</div>' +
    '</div>' +
    '<div class="ms-auto" id="' + AnsiUpperCase(NamePrefix) + '_ICON">' + vIcon + '</div>' +
    '</div>' +
    '</div>' +
    '</div>' +
    '</div>';
end;

procedure TPrismStatCard.SetAccentColor(const Value: string);
begin
  FAccentColor := Value;
end;

procedure TPrismStatCard.SetBackgroundColor(const Value: string);
begin
  FBackgroundColor := Value;
end;

procedure TPrismStatCard.SetColSize(const Value: string);
begin
  FColSize := Value;
end;

procedure TPrismStatCard.SetIconClass(const Value: string);
begin
  FIconClass := Value;
end;

procedure TPrismStatCard.SetSubTitle(const Value: string);
begin
  FSubTitle := Value;
end;

procedure TPrismStatCard.SetTitle(const Value: string);
begin
  FTitle := Value;
end;

procedure TPrismStatCard.SetTrend(const Value: string);
begin
  FTrend := Value;
end;

procedure TPrismStatCard.SetValue(const Value: string);
begin
  FValue := Value;
end;

function TPrismStatCard.TrendCSSClass(const ATrend: string): string;
var
  vTrim: string;
begin
  vTrim := Trim(ATrend);
  if vTrim = '' then
    Result := 'text-muted'
  else if vTrim[1] = '-' then
    Result := 'text-danger'
  else if vTrim[1] = '+' then
    Result := 'text-success'
  else
    Result := 'text-muted';
end;

procedure TPrismStatCard.UpdateServerControls(var ScriptJS: TStrings; AForceUpdate: Boolean);
var
  vId: string;
  vTrendClass: string;
  vSub: string;
begin
  inherited;

  vId := AnsiUpperCase(NamePrefix);

  if AForceUpdate or (FStoredTitle <> FTitle) then
  begin
    FStoredTitle := FTitle;
    ScriptJS.Add('var _d2bTitle=document.querySelector("[id=' + vId + '_TITLE i]");' +
      'if(_d2bTitle)_d2bTitle.textContent=' + FormatValueHTML(FStoredTitle) + ';');
  end;

  if AForceUpdate or (FStoredValue <> FValue) then
  begin
    FStoredValue := FValue;
    ScriptJS.Add('var _d2bValue=document.querySelector("[id=' + vId + '_VALUE i]");' +
      'if(_d2bValue)_d2bValue.textContent=' + FormatValueHTML(FStoredValue) + ';');
  end;

  if AForceUpdate or (FStoredTrend <> FTrend) or (FStoredSubTitle <> FSubTitle) then
  begin
    FStoredTrend := FTrend;
    FStoredSubTitle := FSubTitle;
    vSub := EffectiveSubTitle;
    vTrendClass := TrendCSSClass(FStoredTrend);
    if (Trim(FStoredSubTitle) <> '') and (Trim(FStoredTrend) <> '') and
       (not SameText(FStoredSubTitle, FStoredTrend)) then
      vTrendClass := 'text-muted';
    ScriptJS.Add('var _d2bTrend=document.querySelector("[id=' + vId + '_TREND i]");' +
      'if(_d2bTrend){_d2bTrend.textContent=' + FormatValueHTML(vSub) + ';' +
      '_d2bTrend.className="small ' + vTrendClass + '";}');
  end;

  if AForceUpdate or (FStoredIconClass <> FIconClass) or
     (FStoredAccentColor <> FAccentColor) or (FStoredBackgroundColor <> FBackgroundColor) then
  begin
    FStoredIconClass := FIconClass;
    FStoredAccentColor := FAccentColor;
    FStoredBackgroundColor := FBackgroundColor;
  end;
end;

end.
