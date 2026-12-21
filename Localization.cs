using System;
using System.Globalization;
using Microsoft.Windows.ApplicationModel.Resources;

namespace FolderDock;

/// Loads localized strings from Strings/language-&lt;tag&gt;/Resources.resw.
/// Windows uses the user's preferred languages. If a translation is missing,
/// the resource index falls back to DefaultLanguage (en-US).
public static class Loc
{
    private static readonly ResourceLoader Loader = new();

    /// Returns the resource key when a translation is missing so the UI
    /// can show which string is missing and keep running.
    public static string Get(string key)
    {
        try
        {
            var value = Loader.GetString(key);
            return string.IsNullOrEmpty(value) ? key : value;
        }
        catch
        {
            return key;
        }
    }

    /// Formats a localized string with the current culture.
    public static string Format(string key, params object[] args) =>
        string.Format(CultureInfo.CurrentCulture, Get(key), args);
}
