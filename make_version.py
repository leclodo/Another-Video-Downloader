"""Writes version_info.txt (Windows version resource for PyInstaller) from APP_VERSION in yt_downloader.py:
publisher and version then show in the Task Manager and in the file properties."""
import re

src = open("yt_downloader.py", encoding="utf-8").read()
ver = re.search(r'^APP_VERSION = "([\d.]+)"', src, re.M).group(1)
nums = (ver.split(".") + ["0"] * 4)[:4]
tup = ", ".join(nums)
dotted = ".".join(nums)

open("version_info.txt", "w", encoding="utf-8").write(f"""VSVersionInfo(
  ffi=FixedFileInfo(filevers=({tup}), prodvers=({tup}), mask=0x3f, flags=0x0, OS=0x40004,
                    fileType=0x1, subtype=0x0, date=(0, 0)),
  kids=[
    StringFileInfo([StringTable('040904B0', [
      StringStruct('CompanyName', 'leclodo'),
      StringStruct('FileDescription', 'Another Video Downloader'),
      StringStruct('FileVersion', '{dotted}'),
      StringStruct('InternalName', 'Another Video Downloader'),
      StringStruct('LegalCopyright', 'leclodo'),
      StringStruct('OriginalFilename', 'Another Video Downloader.exe'),
      StringStruct('ProductName', 'Another Video Downloader'),
      StringStruct('ProductVersion', '{ver}')])]),
    VarFileInfo([VarStruct('Translation', [1033, 1200])])
  ]
)
""")
print("version_info.txt:", ver)
