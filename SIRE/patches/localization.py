"""Translate presentation labels only, never API identifiers or code."""
import re
from .common import once

def static(text, keys):
    # Explicit fixed UI captions, avoiding editable data/code and transient labels.
    rx=r'(?m)^(\s*)([a-zA-Z_]\w*(?:\.[a-zA-Z_]\w*)*)\.Text = "([^"\n]+)"(\s*)$'
    def sub(m):
        indent,obj,key,end=m.groups()
        if key not in keys or obj.split('.')[-1] in ('errorLabel','pathLabel','statusLabel','propNameBox','toggleAttributes'): return m[0]
        # Bind only known fixed text controls, not template/data paths.
        if obj.split('.')[-1] not in ('nameLabel','typeLabel','cancelButton','saveButton','save','copy','dumpbtn','execute','clear'): return m[0]
        return f'{indent}Main.BindUIText({obj},"{key}"){end}'
    return re.sub(rx,sub,text)

def explorer(text):
    text=once(text,'entry.Indent.EntryName.Text = tostring(node.Obj)','entry.Indent.EntryName.Text = Main.DisplayObjectName(node.Obj)')
    text=once(text,'local objName = tostring(n.Obj)','local objName = Main.DisplayObjectName(n.Obj)')
    # Width cache varies by language without walking the entire tree on each switch.
    text=once(text,'local nameWidth = n.NameWidth','local nameWidth = n.NameWidthLanguage == Main.GetUILanguage() and n.NameWidth or nil')
    text=once(text,'n.NameWidth = nameWidth','n.NameWidth = nameWidth\n\t\t\t\t\t\t n.NameWidthLanguage = Main.GetUILanguage()')
    return text

def properties(text):
    text=once(text,'propNameBox.Text = prop.CategoryName','propNameBox.Text = Main.DisplayPropertyName(prop.CategoryName)')
    text=once(text,'propNameBox.Text = prop.DisplayName or nameArr[#nameArr]','propNameBox.Text = prop.IsAttribute and (prop.DisplayName or nameArr[#nameArr]) or Main.DisplayPropertyName(prop.DisplayName or nameArr[#nameArr])')
    text=once(text,'toggleAttributes.Text = (showingAttrs and "[Setting: ON]" or "[Setting: OFF]")','toggleAttributes.Text = Main.UIText(showingAttrs and "[Setting: ON]" or "[Setting: OFF]")')
    text=once(text,'if find(lower(propName),searchText,1,true) then','if find(lower(propName),searchText,1,true) or (not prop.IsAttribute and find(lower(Main.DisplayPropertyName(propName)),searchText,1,true)) then')
    text=once(text,'local nameWidth = nameWidthCache[displayName]','if not prop.IsAttribute then displayName = Main.DisplayPropertyName(displayName) end\n\t\t\t\t\t\tlocal nameWidth = nameWidthCache[displayName]')
    text=once(text,'guiElems.RowButton.Visible = true','guiElems.RowButton.Visible = true\n\t\t\t\t\t\tguiElems.RowButton.Text = Main.UIText("Add Attribute")')
    return text

def library(text):
    text=once(text,'newEntry.EntryName.Text = item.Name','newEntry.EntryName.Text = item.Localize and Main.UIText(item.Name) or item.Name')
    text=once(text,'newDivider.DividerName.Text = item.Text','newDivider.DividerName.Text = Main.UIText(item.Text)')
    # Registered menus are labels; dynamic items are left alone unless marked explicitly.
    text=once(text,'self.Registered[name] = {\n\t\t\t\tName = item.Name or "Item",','self.Registered[name] = {\n\t\t\t\tLocalize = true,\n\t\t\t\tName = item.Name or "Item",')
    text=once(text,'local newItem = {\n\t\t\t\tName = item.Name or "Item",','local newItem = {\n\t\t\t\tLocalize = item.Localize,\n\t\t\t\tName = item.Name or "Item",')
    text=once(text,'if not self.Updated then\n\t\t\t\tself:Refresh()','if not self.Updated or self.LastUILanguage ~= Main.GetUILanguage() then\n\t\t\t\tself.LastUILanguage = Main.GetUILanguage()\n\t\t\t\tself:Refresh()')
    text=once(text,'find(lower(item.Name),searchText,1,true)','(find(lower(item.Name),searchText,1,true) or (item.Localize and find(lower(Main.UIText(item.Name)),searchText,1,true)))')
    return text

def saveinstance(text):
    text=once(text,'label.Gui.Text = title','Main.BindUIText(label.Gui,title)')
    text=once(text,'label.Text = title','Main.BindUIText(label.Gui or label,title)')
    text=once(text,'LabelButton.Gui.Text = "Save"','Main.BindUIText(LabelButton.Gui,"Save")')
    return text

def menu_literals(text):
    # Only literal Add entries. Registered entries are handled at rendering.
    return re.sub(r'(context:Add\(\{Name\s*=\s*"(?:Edit|Delete|Duplicate)")',r'\1, Localize = true',text)
