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

unit Prism.Popup;

interface

uses
  Classes,
  Prism.ControlGeneric;

type
 TPrismPopupControl = class(TPrismControlGeneric)
  private
   FStoredTitle: String;
  protected
   procedure Initialize; override;
   procedure UpdateServerControls(var ScriptJS: TStrings; AForceUpdate: Boolean); override;
  public
   constructor Create(AOwner: TObject); override;
 end;

implementation

uses
  SysUtils, Prism.Util, D2Bridge.Item.HTML.Popup;

{ TPrismPopupControl }

constructor TPrismPopupControl.Create(AOwner: TObject);
begin
 inherited;

 FStoredTitle:= '';
end;

procedure TPrismPopupControl.Initialize;
var
 vPopupItem: TD2BridgeItemHTMLPopup;
begin
 inherited;

 if Assigned(D2BridgeItem) and ((D2BridgeItem as TObject) is TD2BridgeItemHTMLPopup) then
 begin
  vPopupItem:= (D2BridgeItem as TObject) as TD2BridgeItemHTMLPopup;
  FStoredTitle:= vPopupItem.Title;
 end;
end;

procedure TPrismPopupControl.UpdateServerControls(var ScriptJS: TStrings; AForceUpdate: Boolean);
var
 vPopupItem: TD2BridgeItemHTMLPopup;
 vNewTitle: string;
 vElementId: string;
begin
 inherited;

 if Assigned(D2BridgeItem) and ((D2BridgeItem as TObject) is TD2BridgeItemHTMLPopup) then
 begin
  vPopupItem:= (D2BridgeItem as TObject) as TD2BridgeItemHTMLPopup;
  vNewTitle:= vPopupItem.Title;

  if AForceUpdate or (vNewTitle <> FStoredTitle) then
  begin
   FStoredTitle:= vNewTitle;

   vElementId:= 'staticBackdropLabel' + vPopupItem.ItemID;

   ScriptJS.Add(
    '(() => { var el = document.getElementById(' + QuotedStr(vElementId) + '); ' +
    'if (el) { el.textContent = ' + FormatValueHTML(vNewTitle) + '; } })();'
   );
  end;
 end;
end;

end.
