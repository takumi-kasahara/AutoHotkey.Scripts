#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn
#WinActivateForce
#ClipboardTimeout -1
#NoTrayIcon
#Include "..\Sources\Lib.ahk"
SetWorkingDir(A_ScriptDir "\..\Sources")
OnError(HandleError)
OnExit(HandleExit)

class Url_Tests extends Test
{
  Url_Split_FileScheme_1()
  {
    Url_Split("file:///C:/日本語.txt", &protocol, &host, &port, &pathname, &search, &hash)
    Assert_AreEqual(protocol, "file")
    Assert_AreEqual(host, "")
    Assert_AreEqual(port, "")
    Assert_AreEqual(pathname, "/C:/日本語.txt")
    Assert_AreEqual(search, "")
    Assert_AreEqual(hash, "")
  }
  Url_Split_FileScheme_2()
  {
    Url_Split("file:///C:/%E6%97%A5%E6%9C%AC%E8%AA%9E.txt", &protocol, &host, &port, &pathname, &search, &hash)
    Assert_AreEqual(protocol, "file")
    Assert_AreEqual(host, "")
    Assert_AreEqual(port, "")
    Assert_AreEqual(pathname, "/C:/%E6%97%A5%E6%9C%AC%E8%AA%9E.txt")
    Assert_AreEqual(search, "")
    Assert_AreEqual(hash, "")
  }
  Url_Split_FileScheme_3()
  {
    Url_Split("file://server/share/日本語.txt", &protocol, &host, &port, &pathname, &search, &hash)
    Assert_AreEqual(protocol, "file")
    Assert_AreEqual(host, "server")
    Assert_AreEqual(port, "")
    Assert_AreEqual(pathname, "/share/日本語.txt")
    Assert_AreEqual(search, "")
    Assert_AreEqual(hash, "")
  }
  Url_Split_HttpScheme_1()
  {
    Url_Split("https://example.com/path", &protocol, &host, &port, &pathname, &search, &hash)
    Assert_AreEqual(protocol, "https")
    Assert_AreEqual(host, "example.com")
    Assert_AreEqual(port, "")
    Assert_AreEqual(pathname, "/path")
    Assert_AreEqual(search, "")
    Assert_AreEqual(hash, "")
  }
  Url_Split_HttpScheme_2()
  {
    Url_Split("https://example.com:8080/path?query#hash", &protocol, &host, &port, &pathname, &search, &hash)
    Assert_AreEqual(protocol, "https")
    Assert_AreEqual(host, "example.com")
    Assert_AreEqual(port, "8080")
    Assert_AreEqual(pathname, "/path")
    Assert_AreEqual(search, "query")
    Assert_AreEqual(hash, "hash")
  }
  Url_Compare()
  {
    Assert_IsNegative(Url_Compare("file:///C:/", "file:///C:/path/to/file.txt"))
    Assert_IsNegative(Url_Compare("https://example.com", "https://example.com/path"))
    Assert_IsNegative(Url_Compare("https://example.com", "https://example.co.jp"))
    Assert_IsNegative(Url_Compare("https://example.com", "https://www.example.com"))
    Assert_IsNegative(Url_Compare("https://example.com/p1?k=v", "https://example.com/p1/p2"))
  }
  Url_Download_HttpScheme_1()
  {
    folder := Reg_FolderDescriptions("Downloads")
    name := "example_" A_Now ".html"
    path := Path_Combine(folder, name)
    try
    {
      Url_Download("https://www.example.com/", folder, name)
      Assert_IsTrue(FileExist(path) !== "")
    }
    finally
      if FileExist(path)
        FileDelete(path)
  }
  Url_Download_HttpScheme_2()
  {
    folder := Reg_FolderDescriptions("Downloads")
    name := "jsonplaceholder_" A_Now ".json"
    path := Path_Combine(folder, name)
    try
    {
      Url_Download("https://jsonplaceholder.typicode.com/posts/1", folder, name)
      Assert_IsTrue(FileExist(path) !== "")
    }
    finally
      if FileExist(path)
        FileDelete(path)
  }
  Url_Download_FileScheme()
  {
    Assert_Throws(() => Url_Download(Path_ToURL(A_ScriptFullPath), Reg_FolderDescriptions("Downloads"), "example.txt"), Error)
  }
  Url_GetTitle_HttpScheme()
  {
    result := Url_GetTitle("https://www.example.com/")
    Assert_AreEqual(result.href, "https://www.example.com/")
    Assert_AreEqual(result.text, "Example Domain")
  }
  Url_GetTitle_FileScheme()
  {
    result := Url_GetTitle(Path_ToURL(A_ScriptFullPath))
    Assert_AreEqual(result.href, Path_ToURL(A_ScriptFullPath))
    Assert_AreEqual(result.text, Path_GetName(A_ScriptFullPath))
  }
  Url_GetFileName_FileScheme()
  {
    Assert_AreEqual(Path_GetName(A_ScriptFullPath), Url_GetFileName(Path_ToURL(A_ScriptFullPath)))
  }
  Url_GetFileName_HttpScheme()
  {
    Assert_AreEqual("index.html", Url_GetFileName("https://www.example.com/"))
    Assert_AreEqual("1.json", Url_GetFileName("https://jsonplaceholder.typicode.com/posts/1"))
  }
  Url_GetFileName_EncodedReservedCharacter()
  {
    Assert_AreEqual("report#.pdf", Url_GetFileName("file:///C:/download/report%23.pdf"))
  }
  Url_Decode()
  {
    Assert_AreEqual("https://www.example.com/report%23.pdf", Url_Decode("https://www.example.com/report%23.pdf"))
    Assert_AreEqual("report#.pdf", Url_DecodeComponent("report%23.pdf"))
  }
  Url_GetFileNameFromContentDisposition_Extended()
  {
    Assert_AreEqual("file name.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=UTF-8''file%20name.pdf"))
    Assert_AreEqual("日本語.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=UTF-8''%E6%97%A5%E6%9C%AC%E8%AA%9E.pdf"))
    Assert_AreEqual("report#.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=UTF-8''report%23.pdf"))
    Assert_AreEqual("report#.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=UTF-8''folder%2Freport%23.pdf"))
  }
  Url_GetFileNameFromContentDisposition_ExtendedDeclaredCharset()
  {
    Assert_AreEqual("café.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=ISO-8859-1''caf%E9.pdf"))
    Assert_AreEqual("café.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=iso-8859-1'en'caf%E9.pdf"))
    Assert_AreEqual("日本語.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=Shift_JIS''%93%FA%96%7B%8C%EA.pdf"))
    Assert_AreEqual("日本語.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=EUC-JP''%C6%FC%CB%DC%B8%EC.pdf"))
  }
  Url_GetFileNameFromContentDisposition_ExtendedUnsupportedCharset()
  {
    Assert_AreEqual("file name.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=X-Unknown''file%20name.pdf"))
  }
  Url_GetFileNameFromContentDisposition_ExtendedUndecodable()
  {
    Assert_AreEqual("cafe.pdf", Url_GetFileNameFromContentDisposition("attachment; filename=`"cafe.pdf`"; filename*=ISO-8859-1''caf%E9%ZZ.pdf"))
    Assert_AreEqual("cafe.pdf", Url_GetFileNameFromContentDisposition("attachment; filename=`"cafe.pdf`"; filename*=X-Unknown''caf%E9.pdf"))
  }
  Url_GetFileNameFromContentDisposition_ExtendedDeclaredCharsetPreference()
  {
    Assert_AreEqual("café.pdf", Url_GetFileNameFromContentDisposition("attachment; filename=`"cafe.pdf`"; filename*=ISO-8859-1''caf%E9.pdf"))
    Assert_AreEqual("café.pdf", Url_GetFileNameFromContentDisposition("attachment; filename*=ISO-8859-1''caf%E9.pdf; filename=`"cafe.pdf`""))
  }
  Url_GetFileNameFromContentDisposition_Quoted()
  {
    Assert_AreEqual("file name.pdf", Url_GetFileNameFromContentDisposition('attachment; filename="file name.pdf"'))
  }
  Url_GetFileNameFromContentDisposition_Unquoted()
  {
    Assert_AreEqual("file.pdf", Url_GetFileNameFromContentDisposition("attachment; filename=file.pdf"))
  }
  Url_GetFileNameFromContentDisposition_Preference()
  {
    Assert_AreEqual("extended.pdf", Url_GetFileNameFromContentDisposition("attachment; filename=`"fallback.pdf`"; filename*=UTF-8''extended.pdf"))
  }
  Url_GetFileNameFromContentDisposition_None()
  {
    Assert_AreEqual("", Url_GetFileNameFromContentDisposition("attachment"))
    Assert_AreEqual("", Url_GetFileNameFromContentDisposition(""))
  }
  Url_GetCharsetFromContentType_None()
  {
    Assert_AreEqual("", Url_GetCharsetFromContentType("text/html"))
    Assert_AreEqual("", Url_GetCharsetFromContentType(""))
  }
  Url_GetMimeType_None()
  {
    Assert_AreEqual("", Url_GetMimeType(""))
  }
  Url_GetMimeType_Parameters()
  {
    Assert_AreEqual("text/html", Url_GetMimeType("text/html"))
    Assert_AreEqual("text/html", Url_GetMimeType("text/html; charset=utf-8"))
    Assert_AreEqual("application/json", Url_GetMimeType("application/json; charset=utf-8"))
  }
  Url_GetCharsetFromContentType_Charset()
  {
    Assert_AreEqual("utf-8", Url_GetCharsetFromContentType("text/html; charset=utf-8"))
    Assert_AreEqual("shift_jis", Url_GetCharsetFromContentType("text/html; charset=Shift_JIS"))
    Assert_AreEqual("euc-jp", Url_GetCharsetFromContentType('text/html; charset="EUC-JP"'))
    Assert_AreEqual("utf-8", Url_GetCharsetFromContentType("text/html;charset=UTF8"))
  }
  Url_GetCharsetFromMeta_CharsetAttribute()
  {
    Assert_AreEqual("shift_jis", Url_GetCharsetFromMetaElement('<meta charset="shift_jis" />'))
    Assert_AreEqual("utf-8", Url_GetCharsetFromMetaElement("<meta charset='utf-8'>"))
  }
  Url_GetCharsetFromMetaElement_HttpEquiv()
  {
    Assert_AreEqual("euc-jp", Url_GetCharsetFromMetaElement('<meta http-equiv="Content-Type" content="text/html; charset=euc-jp" />'))
  }
  Url_GetCharsetFromMetaElement_None()
  {
    Assert_AreEqual("", Url_GetCharsetFromMetaElement("<html><head></head><body></body></html>"))
  }
  Url_NormalizeCharset_Aliases()
  {
    Assert_AreEqual("utf-8", Url_NormalizeCharset("UTF8"))
    Assert_AreEqual("shift_jis", Url_NormalizeCharset("Shift-JIS"))
    Assert_AreEqual("shift_jis", Url_NormalizeCharset("cp932"))
    Assert_AreEqual("unicode", Url_NormalizeCharset("utf-16"))
    Assert_AreEqual("iso-8859-1", Url_NormalizeCharset("ISO-8859-1"))
  }
  Url_GetResponseCharset_Precedence()
  {
    Assert_AreEqual("shift_jis", Url_GetResponseCharset("text/html; charset=shift_jis", '<meta charset="euc-jp" />'))
    Assert_AreEqual("euc-jp", Url_GetResponseCharset("text/html", '<meta charset="euc-jp" />'))
    Assert_AreEqual("utf-8", Url_GetResponseCharset("text/html", "<html></html>"))
  }
}
Url_Tests()
