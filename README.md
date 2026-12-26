# TalerCheker · Minecraft Fast 1.7

Локальная проверка Minecraft Java для Windows с curl.exe и Windows PowerShell 5.1. Перед запуском ознакомьтесь с [кодом](t.ps1).

Откройте Minecraft до главного меню. Вставьте в CMD одну строку.

```cmd
curl.exe -fsS https://raw.githubusercontent.com/budnikartemiy2-hue/TalerCheker/6223b749ca2f1f91bf297a0824ba0c8afbd06ac9/t.ps1 -o "%TEMP%\Taler17.ps1" && powershell -NoProfile -ExecutionPolicy RemoteSigned -File "%TEMP%\Taler17.ps1"
```

Команда загружает закреплённую версию в %TEMP%\Taler17.ps1 и заменяет предыдущую копию по этому пути. RemoteSigned действует в запущенном процессе PowerShell. Введите YES для проверки или NO для отмены.

Проверяются mods, versions, logs, config, следы Baritone и доступные параметры и модули процесса игры. При совпадениях создаётся локальный отчёт в %TEMP%. Он может содержать личные пути. Чекер не отправляет результаты. Совпадение имени или упоминание в логе не доказывает использование чита. Пропущенные файлы и скрытые модули могут остаться непроверенными.
