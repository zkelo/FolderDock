namespace FolderDock.Core;

public interface IUpdateCheckStore
{
    DateTimeOffset? ReadLastCheckUtc();
    void WriteLastCheckUtc(DateTimeOffset checkedAtUtc);
}
