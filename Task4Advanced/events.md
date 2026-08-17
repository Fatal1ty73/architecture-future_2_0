# Task4Advanced. Каталог доменных событий

Минимальный контракт каждого события - это то, что домен-источник
гарантирует подписчикам и регистрирует в Data Governance and Catalog
(см. агрегат `EventSchema` в [aggregates.md](aggregates.md)).
Медицинские данные, истории болезни и результаты исследований
намеренно не входят ни в один контракт - в витрину данных они не
поставляются.

## Patient Care

### PatientRegistered
- Контекст-источник: Patient Care.
- Семантика: новый пациент зарегистрирован в клинике, профиль переведен
  в статус `Active`.
- Минимальный контракт: `patientId`, `clinicId`, `registeredAt`,
  `region`.

### PatientVisitScheduled
- Контекст-источник: Patient Care.
- Семантика: визит пациента назначен и привязан к врачу.
- Минимальный контракт: `visitId`, `patientId`, `clinicId`,
  `attendingClinicianId`, `scheduledAt`.

### PatientVisitCompleted
- Контекст-источник: Patient Care.
- Семантика: визит завершен, пациент покинул клинику.
- Минимальный контракт: `visitId`, `patientId`, `completedAt`,
  `outcome` (например `Completed`/`NoShow`).

## Clinical AI Diagnostics

### DiagnosticStudyCompleted
- Контекст-источник: Clinical AI Diagnostics.
- Семантика: ИИ-исследование завершено, доступны только метаданные
  результата (без диагностических данных и снимков).
- Минимальный контракт: `studyId`, `visitId`, `patientId`,
  `studyType`, `completedAt`, `confidenceScore`.

## Lending

### CreditAgreementCreated
- Контекст-источник: Lending.
- Семантика: кредитный договор создан и одобрен.
- Минимальный контракт: `agreementId`, `clientId`, `amount`,
  `currency`, `termMonths`, `createdAt`.

### CreditAgreementClosed
- Контекст-источник: Lending.
- Семантика: кредитный договор закрыт (погашен или дефолт).
- Минимальный контракт: `agreementId`, `closedAt`, `closeReason`
  (`Repaid`/`Defaulted`).

## Billing and Payments

### InvoiceIssued
- Контекст-источник: Billing and Payments.
- Семантика: клиенту выставлен счет.
- Минимальный контракт: `invoiceId`, `clientId`, `visitId`,
  `totalAmount`, `currency`, `issuedAt`, `dueDate`.

### PaymentReceived
- Контекст-источник: Billing and Payments.
- Семантика: по счету зафиксирован платеж.
- Минимальный контракт: `paymentId`, `invoiceId`, `amount`,
  `currency`, `receivedAt`.

## Data Governance and Catalog

### EventSchemaRegistered
- Контекст-источник: Data Governance and Catalog.
- Семантика: в каталоге зарегистрирована новая версия схемы события.
- Минимальный контракт: `eventType`, `version`, `ownerDomain`,
  `registeredAt`.

### EventValidationFailed
- Контекст-источник: Event Backbone (DLQ Handler).
- Семантика: входящее событие не прошло валидацию по
  зарегистрированной схеме и направлено в DLQ.
- Минимальный контракт: `eventType`, `sourceDomain`, `failedAt`,
  `validationError`.

## Partner Network Integration

### PartnerShipmentRegistered
- Контекст-источник: Partner Network Integration.
- Семантика: фарма-партнер зарегистрировал поставку или назначение.
- Минимальный контракт: `shipmentId`, `partnerId`, `clinicId`,
  `registeredAt`.

### DeviceTelemetryReceived
- Контекст-источник: Partner Network Integration.
- Семантика: получена телеметрия от медицинского оборудования
  производителя-партнера.
- Минимальный контракт: `deviceId`, `partnerId`, `clinicId`,
  `receivedAt`, `metricType`, `value`.

## Workforce and Inventory

### InventoryLevelChanged
- Контекст-источник: Workforce and Inventory.
- Семантика: изменился остаток по позиции инвентаризации клиники.
- Минимальный контракт: `itemId`, `clinicId`, `quantity`, `changedAt`.

### StaffAssigned
- Контекст-источник: Workforce and Inventory.
- Семантика: сотрудник назначен на роль/смену в клинике.
- Минимальный контракт: `assignmentId`, `staffId`, `clinicId`, `role`,
  `assignedAt`.
