# Task4Advanced. Event Storming

Событийная схема ключевых бизнес-процессов "Будущего 2.0": пациентский
поток с ИИ-диагностикой, биллинг и кредитование. Цветовая кодировка
соответствует классической нотации Event Storming: розовый - актор,
синий - команда, желтый - агрегат, оранжевый - доменное событие,
сиреневый - политика (реакция на событие), зеленый - внешняя система
или read model.

```mermaid
flowchart LR
    classDef actor fill:#f9a8d4,color:#111827,stroke:#9d174d
    classDef command fill:#60a5fa,color:#111827,stroke:#1e40af
    classDef aggregate fill:#fde047,color:#111827,stroke:#a16207
    classDef event fill:#fb923c,color:#111827,stroke:#c2410c
    classDef policy fill:#c4b5fd,color:#111827,stroke:#5b21b6
    classDef external fill:#86efac,color:#111827,stroke:#166534

    Operator["Актор: Оператор клиники"]:::actor
    Clinician["Актор: Врач"]:::actor
    AiSystem["Актор: ИИ-сервис"]:::actor
    Client["Актор: Клиент/Пациент"]:::actor

    CmdRegister["Команда: RegisterPatient"]:::command
    AggPatient["Агрегат: PatientProfile"]:::aggregate
    EvtRegistered["Событие: PatientRegistered"]:::event

    CmdSchedule["Команда: ScheduleVisit"]:::command
    AggVisit["Агрегат: PatientVisit"]:::aggregate
    EvtScheduled["Событие: PatientVisitScheduled"]:::event

    CmdStudy["Команда: CompleteDiagnosticStudy"]:::command
    AggStudy["Агрегат: DiagnosticStudy"]:::aggregate
    EvtStudyDone["Событие: DiagnosticStudyCompleted"]:::event
    PolicyNotify["Политика: уведомить врача о результате"]:::policy
    ExtDashboard["Read model: дашборд врача"]:::external

    EvtVisitDone["Событие: PatientVisitCompleted"]:::event
    PolicyInvoice["Политика: сформировать счет по завершении визита"]:::policy

    CmdInvoice["Команда: IssueInvoice"]:::command
    AggInvoice["Агрегат: Invoice"]:::aggregate
    EvtInvoiceIssued["Событие: InvoiceIssued"]:::event

    CmdApplyCredit["Команда: ApplyForCreditAgreement"]:::command
    AggCredit["Агрегат: CreditAgreement"]:::aggregate
    EvtCreditCreated["Событие: CreditAgreementCreated"]:::event
    PolicyLimit["Политика: активировать кредитный лимит оплаты"]:::policy

    CmdPay["Команда: RecordPayment"]:::command
    AggPayment["Агрегат: Payment"]:::aggregate
    EvtPaid["Событие: PaymentReceived"]:::event

    ExtPlatform["Read model: Self-Service Data Platform"]:::external

    Operator --> CmdRegister --> AggPatient --> EvtRegistered
    Clinician --> CmdSchedule --> AggVisit --> EvtScheduled
    EvtRegistered -.-> CmdSchedule

    AiSystem --> CmdStudy --> AggStudy --> EvtStudyDone
    EvtScheduled -.-> CmdStudy
    EvtStudyDone --> PolicyNotify --> ExtDashboard

    EvtStudyDone -.-> EvtVisitDone
    AggVisit --> EvtVisitDone
    EvtVisitDone --> PolicyInvoice --> CmdInvoice --> AggInvoice --> EvtInvoiceIssued

    Client --> CmdApplyCredit --> AggCredit --> EvtCreditCreated
    EvtInvoiceIssued -.-> CmdApplyCredit
    EvtCreditCreated --> PolicyLimit -.-> CmdPay

    Client --> CmdPay --> AggPayment --> EvtPaid

    EvtRegistered --> ExtPlatform
    EvtStudyDone --> ExtPlatform
    EvtInvoiceIssued --> ExtPlatform
    EvtCreditCreated --> ExtPlatform
    EvtPaid --> ExtPlatform
```

## Источники и подписчики событий

| Событие | Домен-источник | Домены-подписчики |
|---|---|---|
| PatientRegistered | Patient Care | Billing and Payments, Self-Service Analytics Platform |
| PatientVisitScheduled | Patient Care | Clinical AI Diagnostics |
| DiagnosticStudyCompleted | Clinical AI Diagnostics | Patient Care, Self-Service Analytics Platform |
| PatientVisitCompleted | Patient Care | Billing and Payments, Self-Service Analytics Platform |
| InvoiceIssued | Billing and Payments | Lending, Self-Service Analytics Platform |
| CreditAgreementCreated | Lending | Billing and Payments, Self-Service Analytics Platform |
| PaymentReceived | Billing and Payments | Lending, Self-Service Analytics Platform |

Полный каталог событий с контрактами - в [events.md](events.md).
