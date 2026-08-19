# Task4Advanced. Bounded Contexts

Разбиение "Будущего 2.0" на домены выполнено методом Domain-Driven
Design поверх четырех подразделений компании (головной офис, клиники,
ИИ-сервисы, финтех) и целевой платформы данных. Для каждого домена
указан тип (core - создает конкурентное отличие, supporting -
обеспечивает core-домены, generic - типовая функциональность) и
подразделение-владелец.

| Bounded Context | Тип | Подразделение-владелец | Назначение |
|---|---|---|---|
| Patient Care (Пациентский поток) | Core | Клиники | Регистрация пациентов, визиты, очереди - без медкарт и историй болезни |
| Clinical AI Diagnostics (ИИ-диагностика) | Core | ИИ-сервисы | Проведение исследований ИИ и публикация их метаданных |
| Lending (Кредитование) | Core | Финтех | Кредитные договоры и лимиты |
| Billing and Payments (Биллинг и платежи) | Core | Финтех / Клиники | Счета, платежи, финансовая история клиентов |
| Self-Service Analytics Platform (Витрина данных) | Supporting | Головной офис | Портал самообслуживания, конструктор отчетов |
| Data Governance and Catalog (Каталог данных и схем) | Supporting | Головной офис (платформа) | Реестр доменных событий и схем, владельцы данных, DLQ |
| Partner Network Integration (Партнерская сеть) | Supporting | Головной офис | Интеграция фарма-партнеров и производителя оборудования |
| Workforce and Inventory (Персонал и инвентаризация) | Supporting | Головной офис / Клиники | Учет персонала больниц и инвентаризация |
| Identity and Access (Идентификация и доступ) | Generic | Головной офис (платформа) | Аутентификация и уровни доступа сотрудников к данным |
| Legacy Integration Bridge (Мост совместимости) | Generic, временный | Головной офис | ACL поверх ESB Camel и DWH на период миграции |

## Карта контекстов (Context Map)

```mermaid
flowchart TB
    classDef core fill:#2563eb,color:#ffffff,stroke:#1e3a8a
    classDef supporting fill:#0891b2,color:#ffffff,stroke:#164e63
    classDef generic fill:#6b7280,color:#ffffff,stroke:#374151

    PC["Patient Care"]:::core
    AI["Clinical AI Diagnostics"]:::core
    LEND["Lending"]:::core
    BILL["Billing and Payments"]:::core

    PLATFORM["Self-Service Analytics Platform"]:::supporting
    CATALOG["Data Governance and Catalog"]:::supporting
    PARTNER["Partner Network Integration"]:::supporting
    WORKFORCE["Workforce and Inventory"]:::supporting

    IAM["Identity and Access"]:::generic
    LEGACY["Legacy Integration Bridge (DWH + Camel ACL)"]:::generic

    PC -- "Partnership: PatientRegistered, PatientVisitCompleted" --> BILL
    PC -- "Customer/Supplier: направляет пациента на исследование" --> AI
    AI -- "Published Language: DiagnosticStudyCompleted" --> PC
    BILL -- "Customer/Supplier: запрос кредитного лимита" --> LEND
    LEND -- "Published Language: CreditAgreementCreated" --> BILL

    PC -- "события через Event Backbone" --> CATALOG
    AI -- "события через Event Backbone" --> CATALOG
    LEND -- "события через Event Backbone" --> CATALOG
    BILL -- "события через Event Backbone" --> CATALOG
    WORKFORCE -- "события через Event Backbone" --> CATALOG

    CATALOG -- "проверенные и каталогизированные события" --> PLATFORM
    PARTNER -- "Anticorruption Layer: нормализованные события фарма и IoT" --> CATALOG

    PLATFORM -- "Conformist: уровни доступа" --> IAM
    PC -- "Conformist: уровни доступа" --> IAM

    LEGACY -- "Anticorruption Layer: CDC исторических данных" --> CATALOG
    LEGACY -. "временный мост, выводится из эксплуатации к этапу 3" .-> PC
    LEGACY -. "временный мост, выводится из эксплуатации к этапу 3" .-> BILL
```

Обозначения связей соответствуют паттернам DDD Context Mapping:
*Partnership* - домены развиваются согласованно и напрямую
координируют контракты; *Customer/Supplier* - домен-потребитель
влияет на контракт домена-поставщика; *Published Language* - обмен
через опубликованный и версионируемый контракт события;
*Anticorruption Layer* - домен защищен от модели легаси-системы или
внешнего партнера транслирующим слоем; *Conformist* - домен принимает
модель домена-поставщика без адаптации (типично для generic-доменов
вроде IAM).
