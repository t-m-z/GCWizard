-- Selbst geschrieben für die Tests, in der Art von Urwigo.
-- Übersetzen: luac5.1 -s -o cartridge.luac cartridge.lua
require("Wherigo")
ZonePoint = Wherigo.ZonePoint
Distance = Wherigo.Distance
Player = Wherigo.Player
function _x1(str)
  local res = ""
  local dtable = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,!?:<>/"
  for i = 1, #str do
    local b = str:byte(i)
    if b > 0 and b <= 127 then
      res = res .. string.char(dtable:byte(b))
    else
      res = res .. string.char(b)
    end
  end
  return res
end
_Urwigo = {}
objSpiel = Wherigo.ZCartridge()
objBild = Wherigo.ZMedia(objSpiel)
objBild.Id = "id-1"
objBild.Name = "Wegweiser"
objBild.AltText = "Ein Schild"
objBild.Resources = {{Type = "png", Filename = "schild.png", Directives = {}}}
objTon = Wherigo.ZMedia(objSpiel)
objTon.Name = "Glocke"
objTon.Resources = {{Type = "wav", Filename = "schild.png", Directives = {}}}
objFehlt = Wherigo.ZMedia(objSpiel)
objFehlt.Name = "Fehlt"
objSpiel.Id = "guid-1"
objSpiel.Name = "Testspiel"
objSpiel.CreateDate = "6/21/2010 12:31:24 AM"
objSpiel.BuilderVersion = "URWIGO 1.22"
objSpiel.Media = objBild
objSpiel.ZVariables = {Punkte = 0, Loesung = "blau"}
zoneBruecke = Wherigo.Zone(objSpiel)
zoneBruecke.Name = _x1("\030\t\005?\028\018\195\188\003\v\005")
zoneBruecke.Description = "Hier <b>warten</b>.<BR>\nNicht springen!"
zoneBruecke.Visible = true
zoneBruecke.Media = objBild
zoneBruecke.Points = {
  ZonePoint(50, 8, 0),
  ZonePoint(50, 8.01, 0),
  ZonePoint(50.01, 8.01, 0)
}
itemStein = Wherigo.ZItem({Cartridge = objSpiel, Container = zoneBruecke})
itemStein.Name = "Stein"
itemStein.Visible = false
inpRichtung = Wherigo.ZInput(objSpiel)
inpRichtung.Name = "Richtung"
inpRichtung.InputType = "Text"
inpRichtung.Text = "Wohin?"
inpFarbe = Wherigo.ZInput(objSpiel)
inpFarbe.Name = "Farbe"
inpFarbe.InputType = "MultipleChoice"
inpFarbe.Choices = {"rot", "blau"}
inpZahl = Wherigo.ZInput(objSpiel)
inpZahl.Name = "Zahl"
function objSpiel:OnStart()
  _Urwigo.MessageBox({
    Text = "Los geht es",
    Media = objBild,
    Buttons = {"Weiter", "Ende"},
    Callback = function(action)
      if action == "Button1" then
        _Urwigo.MessageBox({Text = "Viel Erfolg"})
      end
    end
  })
end
-- Andere Reihenfolge als oben: Die Antworten gehören trotzdem zur Frage.
function inpZahl:OnGetInput(input)
  input = tonumber(input)
  if input == nil then
    _Urwigo.MessageBox({Text = "Bitte eine Zahl"})
    return
  end
  if input >= 10 then
    _Urwigo.MessageBox({Text = "Zu viel"})
  elseif input == Punkte then
    zoneBruecke.Active = true
  end
end
function inpFarbe:OnGetInput(input)
  if input == nil then
    input = ""
  end
  if _Urwigo.Hash(string.lower(input)) == 24815 then
    _Urwigo.MessageBox({Text = "Blau stimmt"})
  end
end
function inpRichtung:OnGetInput(input)
  if input == nil then
    input = ""
  end
  if _Urwigo.Hash(string.lower(input)) == 49001 or _Urwigo.Hash(string.lower(input)) == 44793 then
    Wherigo.PlayAudio(objTon)
    _Urwigo.MessageBox({Text = "Richtig"})
  elseif Wherigo.NoCaseEquals(input, "Süden") then
    _Urwigo.MessageBox({Text = "Fast"})
  else
    _Urwigo.MessageBox({Text = "Falsch"})
  end
end
return objSpiel
