using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

namespace FolderDock;

/// Looks up the default app for a file extension with AssocQueryString.
/// On Windows 11, Photos ignores NeighboringFilesQuery on a normal launch.
/// Opening the file through ms-photos:viewer lets Photos find its neighbors
/// so users can browse the folder with the arrow keys.
internal static class FileAssociation
{
    private const uint ASSOCF_INIT_IGNOREUNKNOWN = 0x400;
    private const int ASSOCSTR_PROGID = 20;
    private const int ASSOCSTR_APPID = 21;
    private const int S_OK = 0;

    // Identifiers used by classic and AppX registrations of Microsoft Photos.
    private static readonly string[] PhotosMarkers =
    {
        "Microsoft.Windows.Photos",
        "ms-photos",
        "AppX43hnxtbyyps62jhe9sqpdzxn1790zetc"
    };

    public static bool IsMicrosoftPhotosDefault(string? extension)
    {
        if (string.IsNullOrWhiteSpace(extension)) return false;
        if (!extension.StartsWith('.')) extension = "." + extension;

        // PROGID and APPID are inexpensive to query and cover modern associations.
        return MatchesPhotos(extension, ASSOCSTR_PROGID) ||
               MatchesPhotos(extension, ASSOCSTR_APPID);
    }

    private static bool MatchesPhotos(string extension, int association)
    {
        try
        {
            uint length = 0;
            // The first call returns the required buffer size.
            AssocQueryString(ASSOCF_INIT_IGNOREUNKNOWN, association,
                extension, null, null, ref length);
            if (length <= 1) return false;

            var buffer = new StringBuilder((int)length);
            if (AssocQueryString(ASSOCF_INIT_IGNOREUNKNOWN, association,
                    extension, null, buffer, ref length) != S_OK)
                return false;

            var value = buffer.ToString();
            foreach (var marker in PhotosMarkers)
                if (value.Contains(marker, StringComparison.OrdinalIgnoreCase))
                    return true;
            return false;
        }
        catch (Exception exception)
        {
            // If the registry is unavailable or the association is invalid, use the normal launch path.
            Debug.WriteLine($"FolderDock: file association lookup failed: {exception}");
            return false;
        }
    }

    [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)]
    private static extern int AssocQueryString(uint flags, int str,
        string pszAssoc, string? pszExtra, StringBuilder? pszOut, ref uint pcchOut);
}
