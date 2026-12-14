from .common import once
from . import clicks,editor,window

def patch(text,root):
    gesture=(root/'src/Integration/Input/TouchGesture.luau').read_text()
    text=once(text,'local Lib = {}','local Lib = {}\n\tLib.TouchGesture = (function()\n'+gesture+'\n\tend)()')
    mode=(root/'src/Integration/Input/GestureMode.luau').read_text()
    text=once(text,'local Lib = {}','local Lib = {}\n\tLib.GestureMode = (function()\n'+mode+'\n\tend)()')
    return window.patch(editor.patch(clicks.patch(text)))
