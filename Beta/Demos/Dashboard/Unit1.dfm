object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Dashboard Demo'
  ClientHeight = 201
  ClientWidth = 447
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = True
  PixelsPerInch = 96
  TextHeight = 13
  object LabelFiltro: TLabel
    Left = 16
    Top = 24
    Width = 97
    Height = 13
    Caption = 'Year (2025 or 2026)'
  end
  object EditFiltro: TEdit
    Left = 16
    Top = 48
    Width = 201
    Height = 21
    TabOrder = 0
    Text = '2026'
  end
  object ButtonFiltrar: TButton
    Left = 232
    Top = 46
    Width = 97
    Height = 25
    Caption = 'Filter'
    TabOrder = 1
    OnClick = ButtonFiltrarClick
  end
end
