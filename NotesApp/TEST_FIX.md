# Исправление проблемы с тестами NotesImpl

## Проблема:
`Unable to find module dependency: 'FirebaseCore'` в модуле NotesImpl

## Решение:

### Шаг 1: Обновите зависимости пакетов в Xcode

1. Откройте проект в Xcode
2. Выберите проект "NotesApp" в навигаторе
3. Перейдите на вкладку **"Package Dependencies"**
4. Нажмите **"Reset Package Caches"** (если доступно)
5. Нажмите **"Update to Latest Package Versions"** или **"Resolve Package Versions"**

### Шаг 2: Очистите проект

1. **Product → Clean Build Folder** (`Shift + Cmd + K`)
2. Закройте Xcode
3. Удалите папку `DerivedData`:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData/NotesApp-*
   ```
4. Откройте проект заново

### Шаг 3: Пересоберите проект

1. **Product → Build** (`Cmd + B`)
2. Дождитесь завершения сборки

### Шаг 4: Запустите тесты

1. **Product → Test** (`Cmd + U`)

## Альтернативное решение (если проблема сохраняется):

Если ошибка все еще появляется, возможно нужно:

1. Убедиться, что Firebase SDK правильно добавлен в основное приложение
2. Проверить, что все Firebase модули добавлены в "Frameworks, Libraries, and Embedded Content" для target NotesApp
3. Убедиться, что тестовый target NotesAppTests имеет доступ к Firebase модулям

## Важно:

Модуль `NotesImpl` использует условную компиляцию `#if canImport(FirebaseCore)`, поэтому Firebase модули должны быть доступны через основное приложение `NotesApp`, а не напрямую в Package.swift модуля.
