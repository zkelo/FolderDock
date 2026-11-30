"""Readable video and report titles for the desktop checks."""
import re

TITLES = {
    "primary-popup-placement": "Окно папки на основном мониторе",
    "mixed-dpi-secondary-display": "Окно на втором мониторе с другим масштабом",
    "outside-click-dismisses-popup": "Закрытие щелчком вне окна",
    "grid-list": "Переключение между сеткой и списком",
    "folder-navigation": "Переход в подпапку и обратно",
    "recursive-search": "Поиск в папке и подпапках",
    "sort-order": "Сортировка по имени и дате изменения",
    "pinned-popup": "Закрепление окна папки",
    "live-folder-refresh": "Обновление списка при изменении файлов",
    "close-button-and-escape": "Закрытие кнопкой и клавишей Esc",
    "adaptive-search-header": "Положение строки поиска при смене вида",
    "sort-by-date-added": "Сортировка по дате добавления",
    "open-current-folder-in-explorer": "Открытие текущей папки в Проводнике",
    "shell-context-menu": "Контекстное меню файла",
    "explorer-drag-copy": "Копирование файла в Проводник",
    "explorer-drag-move": "Перемещение файла в Проводник",
    "explorer-drag-link": "Создание ярлыка перетаскиванием",
    "explorer-drag-cancel": "Отмена перетаскивания клавишей Esc",
    "explorer-drag-group-copy": "Выделение и копирование нескольких файлов",
    "explorer-drag-folder-copy": "Копирование папки с содержимым",
    "explorer-drag-shortcut-copy": "Копирование файла ярлыка",
    "explorer-drag-search-copy": "Копирование файла из результатов поиска",
    "manager-window": "Главное окно FolderDock",
    "automatic-update-preference": "Настройка автоматической проверки обновлений",
    "sign-in-startup-preference": "Настройка фонового запуска при входе в Windows",
    "manual-update-check": "Проверка обновлений вручную",
    "folder-picker-elevated": "Добавление папки с правами администратора",
    "create-folder-shortcut": "Создание ярлыка папки",
    "shortcut-context-menu": "Контекстное меню ярлыка",
    "reveal-shortcut-in-explorer": "Показ ярлыка в Проводнике",
    "filter-a-missing-shortcut-target": "Скрытие ярлыка после удаления папки",
    "test-environment": "Подготовка среды проверки",
    "cleanup": "Очистка после проверки",
}


def scenario_title(slug):
    secondary = re.fullmatch(r"secondary-popup-placement-(\d+)", slug)
    if secondary:
        return f"Окно папки на дополнительном мониторе №{secondary[1]}"
    return TITLES.get(slug, slug.replace("-", " ").capitalize())
