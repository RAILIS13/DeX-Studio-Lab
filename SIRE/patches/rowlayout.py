from .common import once

def patch(text):
    text=once(text,'Explorer.EntryIndent = 20','Explorer.EntryIndent = 20\n\tExplorer.RowHeight = service.UserInputService.TouchEnabled and 28 or 20')
    text=text.replace('treeFrame.AbsoluteSize.Y / 20','treeFrame.AbsoluteSize.Y / Explorer.RowHeight').replace('(treeFrame.AbsoluteSize.Y) / 20','(treeFrame.AbsoluteSize.Y) / Explorer.RowHeight')
    text=once(text,'0,20*(index-1)','0,Explorer.RowHeight*(index-1)')
    text=once(text,'UDim2.new(0,Explorer.ViewWidth,0,20)','UDim2.new(0,Explorer.ViewWidth,0,Explorer.RowHeight)')
    text=once(text,'entry.Size.X.Offset-entry.Indent.Position.X.Offset,0,20)','entry.Size.X.Offset-entry.Indent.Position.X.Offset,0,Explorer.RowHeight)')
    text=once(text,'math.round(dy/20)','math.round(dy/Explorer.RowHeight)')
    text=once(text,'Size=UDim2.new(0,250,0,20),Text="",TextSize=14','Size=UDim2.new(0,250,0,Explorer.RowHeight),Text="",TextSize=14')
    text=once(text,'Size=UDim2.new(0,20,0,20),Text="",TextSize=14','Size=UDim2.new(0,20,0,Explorer.RowHeight),Text="",TextSize=14')
    text=once(text,'Name="Icon",Parent={4},Position=UDim2.new(0,2,0,2)','Name="Icon",Parent={4},Position=UDim2.new(0,2,0,math.floor((Explorer.RowHeight-16)/2))')
    text=once(text,'Name="Icon",Parent={2},Position=UDim2.new(0,4,0,2)','Name="Icon",Parent={2},Position=UDim2.new(0,4,0,math.floor((Explorer.RowHeight-16)/2))')
    return text
