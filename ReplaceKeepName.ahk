#Requires AutoHotkey v2.0
; ReplaceKeepName.ahk — Explorer tabs safe (Copy-as-Path), XYplorer supported
; Alt+V       → Replace selected target file(s) (B) with first FILE on clipboard (A), keep B's name
; Shift+Alt+V → Show SRC and resolved targets (debug)

; -------- options --------
SHOW_SUMMARY  := false     ; true = show completion popup; false = silent
BACKUP_BEFORE := false     ; true = make "target.bak" before replacing
KEEP_MTIME    := false     ; true = preserve target's Modified time

!v::  ; replace
{
    src := Canon(GetFirstClipboardFile())
    if !IsFile(src) {
        MsgBox("Clipboard doesn't contain a FILE. Copy the source with Ctrl+C in XY/Explorer.")
        return
    }

    tgts := GetActiveTargetFiles(src)    ; array of target paths (active tab only)
    if (tgts.Length = 0) {
        MsgBox("No valid target files. Activate the target tab/window and select one or more files.")
        return
    }

    successes := 0
    fails := []
    for t in tgts {
        r := ReplaceOne(src, t)
        if (r.ok)
            successes += 1
        else
            fails.Push(Format("{}  —  {}", t, r.msg))
    }

    if (SHOW_SUMMARY) {
        sum := Format("Replaced: {}   Failed: {}", successes, fails.Length)
        if (fails.Length)
            sum .= "`n`nFailures:`n" . StrJoin(fails, "`n")
        MsgBox(sum)   ; <— popup line, gated by SHOW_SUMMARY
    }
}

+!v::  ; debug
{
    src  := Canon(GetFirstClipboardFile())
    tgts := GetActiveTargetFiles(src)
    out  := "SRC: " . (src ? src : "<none>") . "`n" . "TGTs (" . tgts.Length . "):"
    for t in tgts
        out .= "`n - " . t
    MsgBox(out)
}

; ---------------- core ----------------

ReplaceOne(src, tgt) {
    sC := Canon(src)
    tC := Canon(tgt)

    if !IsFile(tC)
        return { ok:false, msg:"Target not found or not a file." }
    if (StrLower(sC) = StrLower(tC))
        return { ok:false, msg:"Source and target are the same file." }

    if (BACKUP_BEFORE) {
        try {
            FileCopy(tC, tC ".bak", true)
        } catch as e {
            return { ok:false, msg:"Backup failed. " . ReadableError(A_LastError) }
        }
    }

    mtime := ""
    if (KEEP_MTIME) {
        try {
            mtime := FileGetTime(tC, "M")
        } catch as e {
            mtime := ""
        }
    }

    wasRO := InStr(FileGetAttrib(tC), "R")
    if (wasRO) {
        FileSetAttrib("-R", tC)
    }

    ok  := DllCall("CopyFileW", "WStr", sC, "WStr", tC, "Int", 0)  ; overwrite, keep name
    err := A_LastError

    ; One retry for Explorer sharing lock (preview/details panes)
    if (!ok && err == 32 && (WinActive("ahk_class CabinetWClass") || WinActive("ahk_exe explorer.exe"))) {
        Send("!p")     ; toggle Preview pane
        Send("!+p")    ; toggle Details pane
        Sleep(250)
        ok  := DllCall("CopyFileW", "WStr", sC, "WStr", tC, "Int", 0)
        err := A_LastError
    }

    if (wasRO) {
        FileSetAttrib("+R", tC)
    }

    if (ok && KEEP_MTIME && mtime != "") {
        try {
            FileSetTime(mtime, tC, "M")
        } catch as e {
            ; ignore
        }
    }

    if !ok
        return { ok:false, msg:ReadableError(err) }

    return { ok:true, msg:"OK" }
}

ReadableError(err) {
    msg := ""
    if (err == 32) {
        msg := "File in use (sharing violation). Close apps using/previewing the target."
    } else if (err == 5) {
        msg := "Access denied. Target may be read-only/protected or needs admin."
    } else if (err == 2) {
        msg := "File not found (path changed)."
    } else {
        msg := "Windows error " . err
    }
    return msg
}

; -------------- target resolution (tabs-safe) --------------

GetActiveTargetFiles(src := "") {
    list := []
    if WinActive("ahk_exe XYplorer.exe") {
        list := GetXYSelection()
    } else if WinActive("ahk_class CabinetWClass") || WinActive("ahk_exe explorer.exe") {
        list := GetExplorerSelectionByCopyAsPath()
    }

    outArr := []
    seen := Map()
    srcC := src ? StrLower(Canon(src)) : ""
    for p in list {
        if IsFile(p) {
            pC := StrLower(Canon(p))
            if (pC != srcC) && !seen.Has(pC) {
                seen[pC] := true
                outArr.Push(p)
            }
        }
    }
    return outArr
}

GetXYSelection() {
    clipSaved := ClipboardAll()
    A_Clipboard := ""
    Send("^p")
    ok := ClipWait(1)
    s := ok ? A_Clipboard : ""
    A_Clipboard := clipSaved

    arr := []
    if !ok
        return arr
    s := StrReplace(s, "`r")
    for line in StrSplit(s, "`n") {
        if (line = "")
            continue
        if (SubStr(line,1,1) = '"' && SubStr(line,-1) = '"')
            line := SubStr(line, 2, -1)
        if IsFile(line)
            arr.Push(line)
    }
    return arr
}

GetExplorerSelectionByCopyAsPath() {
    clipSaved := ClipboardAll()
    A_Clipboard := ""
    Send("^+c")                       ; active tab only
    ok := ClipWait(1)
    txt := ok ? A_Clipboard : ""
    A_Clipboard := clipSaved

    arr := []
    if !ok || (txt = "")
        return arr
    txt := StrReplace(txt, "`r")
    for line in StrSplit(txt, "`n") {
        line := Trim(line, " `t`n`r")
        if (line = "")
            continue
        if (SubStr(line,1,1) = '"' && SubStr(line,-1) = '"')
            line := SubStr(line, 2, -1)
        if IsFile(line)
            arr.Push(line)
    }
    return arr
}

; -------------- clipboard + utils --------------

GetFirstClipboardFile() {
    static CF_HDROP := 15
    if !DllCall("OpenClipboard", "ptr", 0)
        return ""
    hDrop := DllCall("GetClipboardData", "uint", CF_HDROP, "ptr")
    if !hDrop {
        DllCall("CloseClipboard")
        return ""
    }
    p := DllCall("GlobalLock", "ptr", hDrop, "ptr")
    if !p {
        DllCall("CloseClipboard")
        return ""
    }
    pFiles := NumGet(p, 0, "UInt")
    fWide  := NumGet(p, 16, "UInt")
    file   := fWide ? StrGet(p + pFiles, "UTF-16") : StrGet(p + pFiles, "CP0")
    DllCall("GlobalUnlock", "ptr", hDrop)
    DllCall("CloseClipboard")
    return file
}

Canon(p) {
    if !IsFile(p)
        return ""
    try {
        Loop Files, p
            return A_LoopFileFullPath
    } catch as e {
        return p
    }
}

IsFile(p) => (p != "" && FileExist(p) && !DirExist(p))

StrJoin(arr, sep := ", ") {
    out := ""
    for i, v in arr
        out .= (i=1 ? "" : sep) . v
    return out
}
