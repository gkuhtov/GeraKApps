<div align="center">

# 🧩 GeraKApps

### Монорепозиторий iOS-проектов экосистемы GeraK

[![iOS](https://img.shields.io/badge/platform-iOS-111827?logo=apple)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift)](https://www.swift.org/)
[![XcodeGen](https://img.shields.io/badge/project-XcodeGen-blue)](https://github.com/yonaskolb/XcodeGen)
[![CI](https://img.shields.io/badge/CI-GitHub_Actions-2088FF?logo=githubactions)](https://github.com/gkuhtov/GeraKApps/actions)

**Один репозиторий — отдельные приложения, независимые конфигурации и сборки.**

[Профиль автора](https://github.com/gkuhtov) · [Экосистема GeraK](https://github.com/gkuhtov/GeraKProtocol)

</div>

---

## 📱 Проекты

| Проект | Описание | Состояние |
|---|---|---|
| [GeraKLab](Projects/GeraKLab/README.md) | Лаборатория интерактивных экспериментов для iPhone | Существующий проект |
| [Spectra](Projects/Spectra/README.md) | Основа iOS-приложения для обнаружения и изучения устройств умного дома | В разработке |
| [GeraKManager](Projects/GeraKManager/README.md) | Нативный iOS-клиент для GitHub и управления GeraKStore | Начальная версия |

Каждое приложение находится в собственной папке `Projects/<Имя>`, имеет свой `project.yml`, исходный код, ресурсы, конфигурацию и отдельный workflow сборки.

Настольная версия GeraKManager на Python продолжает жить в отдельном репозитории [gkuhtov/GeraKManager](https://github.com/gkuhtov/GeraKManager). iOS-клиент не заменяет и не переписывает её.

## 🧱 Структура

```text
GeraKApps/
├── Projects/
│   ├── GeraKLab/
│   ├── Spectra/
│   └── GeraKManager/
│       ├── Sources/
│       │   ├── App/
│       │   ├── Core/
│       │   ├── Features/
│       │   └── Presentation/
│       ├── project.yml
│       └── README.md
└── .github/workflows/
    ├── build-geraklab.yml
    ├── build-spectra.yml
    └── build-gerakmanager.yml
```

## 🛠️ Технологии и соглашения

- Swift, SwiftUI, XcodeGen и GitHub Actions.
- Текст документации и пользовательского интерфейса — на русском языке.
- Bundle ID приложений использует префикс `com.gerak`.
- Конфигурации, ресурсы и секреты одного приложения не должны случайно попадать в другое.
- Каждое приложение собирается отдельно; workflow одного проекта не должен ломать сборку остальных.

## 🧰 Локальная сборка

Для сборки iOS-приложений требуется macOS с совместимой версией Xcode. Установите XcodeGen:

```bash
brew install xcodegen
```

Затем выберите приложение и перейдите в его каталог. Например:

```bash
cd Projects/GeraKManager
xcodegen generate
xcodebuild -project GeraKManager.xcodeproj -scheme GeraKManager -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

Сборки в GitHub Actions запускаются отдельно для каждого проекта. Готовые артефакты публикуются в разделе Actions соответствующего workflow.

---

## 👤 Авторство

**Гера Кухтов / madebygood** · [GitHub](https://github.com/gkuhtov)

<sub>Экосистема GeraK · Документация на русском языке</sub>
