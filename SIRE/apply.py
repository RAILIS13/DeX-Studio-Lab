"""Install the manual-source Rename workspace into the supplied upstream Notepad.
No changes to extraction, inspection, execution, or permission mechanisms.
"""
from pathlib import Path
import argparse
import hashlib
import shutil
import subprocess
import sys

ROOT=Path(__file__).resolve().parent
MARK='-- SIRE V6 MANUAL WORKSPACE START'
END='-- SIRE V6 MANUAL WORKSPACE END'

def replace_once(text, old, new):
    if text.count(old)!=1:
        raise ValueError('Expected exactly one upstream anchor: '+repr(old[:100]))
    return text.replace(old,new,1)

def patch(text, addon):
    if MARK in text:
        raise ValueError('Already patched. Restore backup before reapplying.')
    text=replace_once(text,'local function main()\n',MARK+'\n'+addon+'\n'+END+'\n\nlocal function main()\n')
    text=replace_once(text,'local window, codeFrame','local window, codeFrame\n\tlocal sireWindow')
    text=replace_once(text,'codeFrame.Frame.Size = UDim2.new(1,0,1,-40)','codeFrame.Frame.Size = UDim2.new(1,0,1,-52)')
    text=replace_once(text,'execute.Size = UDim2.new(0.5,0,0,20)','execute.Size = UDim2.new(1/3,0,0,32)')
    text=replace_once(text,'execute.Position = UDim2.new(0,0,1,-20)','execute.Position = UDim2.new(0,0,1,-32)')
    text=replace_once(text,'clear.Size = UDim2.new(0.5,0,0,20)','clear.Size = UDim2.new(1/3,0,0,32)')
    text=replace_once(text,'clear.Position = UDim2.new(0.5,0,1,-20)','clear.Position = UDim2.new(1/3,0,1,-32)')
    anchor='\t\tclear.MouseButton1Click:Connect(function()\n\t\t\tcodeFrame:SetText("")\n\t\tend)'
    extra='''

		-- Independent manually supplied text. Do not pass the current game script.
		local renameButton = Instance.new("TextButton", window.GuiElems.Content)
		renameButton.Name = "SIREManualWorkspace"
		renameButton.BackgroundTransparency = 1
		renameButton.Position = UDim2.new(2/3,0,1,-32)
		renameButton.Size = UDim2.new(1/3,0,0,32)
		renameButton.Text = "Rename"
		renameButton.TextColor3 = Color3.fromRGB(135,190,255)
		renameButton.Activated:Connect(function()
			local ok, message = pcall(function()
				if not sireWindow then sireWindow = createSIREWindow(Lib) end
				sireWindow:Show()
			end)
			if not ok then warn("SIRE workspace: " .. tostring(message)) end
		end)
'''
    return replace_once(text,anchor,anchor+extra)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('dex',type=Path,help='Extracted original DeX-Explorer-main directory')
    parser.add_argument('--restore',action='store_true')
    args=parser.parse_args()
    target=args.dex.resolve()/'modules'/'ScriptViewer.lua'
    backup=args.dex.resolve()/'.sire-backup'/'ScriptViewer.lua.original'
    if not target.is_file(): raise SystemExit('Missing original modules/ScriptViewer.lua')
    if args.restore:
        if not backup.is_file(): raise SystemExit('No original backup')
        shutil.copyfile(backup,target); backup.unlink(); print('Restored ScriptViewer.lua'); return
    if backup.exists(): raise SystemExit('Backup already exists. Use --restore before reapplying.')
    old=target.read_bytes()
    if hashlib.sha256(old).hexdigest()!=ORIGINAL_HASH:
        raise SystemExit('Original file does not match the tested ZIP; no files changed.')
    subprocess.run([sys.executable,str(ROOT/'build.py')],check=True)
    source=old.decode('utf-8')
    # Preserve original newline style.
    normalized=source.replace('\r\n','\n')
    new=patch(normalized,(ROOT/'dist'/'ScriptViewerAddon.lua').read_text(encoding='utf-8'))
    if '\r\n' in source: new=new.replace('\n','\r\n')
    backup.parent.mkdir(parents=True,exist_ok=True); backup.write_bytes(old)
    target.write_bytes(new.encode('utf-8'))
    print('Patched only:',target)
    print('Original saved:',backup)

ORIGINAL_HASH='9837740729f012d5ede61f9531808c404185f09b389b5a6d2a8f5f31d0a7b48f'
if __name__=='__main__': main()
