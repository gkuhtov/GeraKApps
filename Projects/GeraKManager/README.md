# GeraKManager for iOS

Нативное iOS-приложение для управления GitHub-репозиториями и каталогом GeraKStore.

Это отдельный iOS-клиент. Существующая настольная версия на Python в репозитории [GeraKManager](https://github.com/gkuhtov/GeraKManager) сохраняется без изменений.

## Текущий этап

**0.1.0 · GitHub Core foundation**

- Подключение GitHub через Personal Access Token.
- Безопасное хранение токена в Keychain.
- Получение профиля и списка доступных репозиториев.
- Просмотр содержимого репозитория и переход по папкам.
- Открытие файлов на GitHub.
- Нативный SwiftUI-интерфейс.

Редактирование, офлайн-копии, коммиты и публикация GeraKStore будут добавляться отдельными этапами. На текущем этапе приложение работает в режиме чтения.

## Технологии

- Swift 5.9
- SwiftUI
- URLSession и Swift Concurrency
- GitHub REST API
- Keychain Services
- XcodeGen

## Требования

- iOS 18.0 или новее.
- Xcode и XcodeGen для локальной сборки.
- GitHub Personal Access Token с доступом к нужным репозиториям. Для текущего режима достаточно разрешений Metadata (read) и Contents (read).

Токен вводится непосредственно в приложении и хранится в Keychain устройства. Не добавляйте токены в исходный код, конфигурационные файлы или GitHub.

## Сборка

```bash
brew install xcodegen
cd Projects/GeraKManager
xcodegen generate
xcodebuild -project GeraKManager.xcodeproj -scheme GeraKManager -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

GitHub Actions собирает неподписанный IPA и публикует его как workflow artifact. Для установки на устройство потребуется отдельная подпись.

## Архитектурные принципы

- UI не выполняет HTTP-запросы напрямую.
- Токены не хранятся в UserDefaults и не попадают в логи.
- Все операции записи на GitHub будут требовать явного подтверждения.
- iOS-клиент не использует локальный Git и не требует собственного сервера.
- Формат GeraKStore сохраняется согласно существующему контракту GBox.
