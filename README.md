# ReplaceKeepName

An AutoHotkey v2 script that allows you to quickly replace file contents while preserving the original filename. Perfect for situations where you need to update files but keep their names intact.

## 🚀 Features

- **Replace files while keeping original names** - Copy a source file's content to target file(s) while maintaining the target's filename
- **Multiple file selection support** - Replace multiple target files at once
- **Explorer integration** - Works seamlessly with Windows Explorer and XYplorer
- **Tab-safe operations** - Only affects files in the currently active tab/window
- **Backup option** - Optionally create `.bak` files before replacement
- **Timestamp preservation** - Option to keep original modification times
- **Handle file locks** - Automatically attempts to resolve Explorer preview pane conflicts
- **Debug mode** - View source and target files before operation

## 📋 Requirements

- AutoHotkey v2.0 or later
- Windows operating system
- Compatible with Windows Explorer and XYplorer

## ⌨️ Hotkeys

| Hotkey | Action |
|--------|--------|
| `Alt + V` | Replace selected target file(s) with clipboard source file |
| `Shift + Alt + V` | Debug mode - show source and target files without replacing |

## 🔧 Usage

1. **Copy source file**: In Explorer/XYplorer, select the file you want to use as source and copy it (`Ctrl+C`)
2. **Select target file(s)**: Navigate to the target location and select one or more files you want to replace
3. **Execute replacement**: Press `Alt+V` to replace the selected files with the source file content

### Example Workflow

```
1. Copy "new_version.exe" in Explorer
2. Navigate to target folder
3. Select "old_version.exe" (or multiple files)
4. Press Alt+V
→ Result: "old_version.exe" now contains "new_version.exe" content but keeps its original name
```

## ⚙️ Configuration

Edit the following variables at the top of the script to customize behavior:

```autohotkey
SHOW_SUMMARY  := false     ; Show completion popup (true/false)
BACKUP_BEFORE := false     ; Create .bak files before replacing (true/false)
KEEP_MTIME    := false     ; Preserve original modification times (true/false)
```

### Configuration Options

- **SHOW_SUMMARY**: When `true`, displays a popup showing success/failure count after operation
- **BACKUP_BEFORE**: When `true`, creates a backup copy (filename.bak) before replacing
- **KEEP_MTIME**: When `true`, preserves the target file's original modification timestamp

## 🛡️ Safety Features

- **Same file detection**: Prevents replacing a file with itself
- **File validation**: Ensures source exists and targets are valid files
- **Read-only handling**: Temporarily removes read-only attributes during replacement
- **Sharing violation retry**: Automatically attempts to resolve Explorer file locks
- **Error reporting**: Clear error messages for common failure scenarios

## 🔧 Installation

1. Install [AutoHotkey v2.0+](https://www.autohotkey.com/v2/)
2. Download `ReplaceKeepName.ahk`
3. Run the script by double-clicking it
4. The hotkeys will be active while the script is running

### Auto-start (Optional)

To run automatically with Windows:
1. Press `Win+R`, type `shell:startup`, press Enter
2. Copy `ReplaceKeepName.ahk` to the Startup folder
3. The script will run automatically when Windows starts

## 📁 Supported File Managers

- ✅ Windows Explorer (File Explorer)
- ✅ XYplorer
- ❓ Other file managers may work if they support standard clipboard operations

## 🚨 Common Use Cases

- **Software deployment**: Replace executable files while keeping original names
- **Configuration updates**: Update config files across multiple locations
- **Template replacement**: Replace document templates with updated versions
- **Batch file updates**: Update multiple files of the same type simultaneously

## ⚠️ Error Handling

The script handles common error scenarios:

| Error | Description | Solution |
|-------|-------------|----------|
| Sharing violation (Error 32) | File is in use | Close applications using the file or disable Explorer preview |
| Access denied (Error 5) | Permission issues | Run as administrator or check file permissions |
| File not found (Error 2) | Target moved/deleted | Verify target file still exists |

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is open source. Feel free to use, modify, and distribute as needed.

## 🐛 Issues

If you encounter any problems or have suggestions, please open an issue on GitHub.

---

**Note**: Always test with non-critical files first. While the script includes safety measures, it's good practice to backup important files before bulk operations.