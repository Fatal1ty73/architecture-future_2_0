# Task2Advanced. Интеграция с CI/CD и удаленным хранением состояния

Terraform-код из [Task1Advanced](../Task1Advanced) дополнен удаленным
backend'ом состояния в Yandex Object Storage и конвейером CI/CD на
GitHub Actions с раздельными шагами `init / plan / apply` и ручным
подтверждением перед применением изменений.

## Структура

```text
Task2Advanced/
  infra/
    backend.tf         - конфигурация удаленного backend (Yandex Object Storage)
    main.tf              - провайдер yandex + вызов модуля vm из Task1Advanced
    variables.tf           - переменные, включая секретные (yc_token и т.д.)
    outputs.tf               - выходные значения
    terraform.tfvars           - несекретные значения переменных
  .github/workflows/terraform.yml   - пайплайн CI/CD (см. пояснение ниже)
  README.md
```

`infra/main.tf` не дублирует модуль, а переиспользует
`Task1Advanced/modules/vm` через относительный путь - конвейер CI/CD
управляет тем же самым переиспользуемым модулем, который был описан в
задании 1.

## Backend состояния (Yandex Object Storage)

`infra/backend.tf` описывает backend типа `s3`, указывающий на
Yandex Object Storage (Yandex Cloud реализует S3-совместимое API).
Endpoint (`storage.yandexcloud.net`).

Access key и secret key не хранятся ни в одном файле репозитория -
backend `s3` читает их из переменных окружения
`AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`, которые в CI/CD
приходят из отдельных секретов `TF_STATE_ACCESS_KEY` /
`TF_STATE_SECRET_KEY`. Это статический ключ доступа сервисного
аккаунта с ролью `storage.editor`, ограниченной конкретным bucket'ом
- отдельный от кредов облачного провайдера
(`TF_VAR_yc_service_account_key_file` и т.д.) секрет с собственным
blast radius: компрометация одного не дает доступа к другому.

### Подготовка bucket'а и ключа доступа

```bash
# Сервисный аккаунт для доступа к состоянию
yc iam service-account create --name tf-state-sa

# Право читать/писать объекты - ограничено ролью storage.editor
yc resource-manager folder add-access-binding \
  --id <folder-id> \
  --role storage.editor \
  --service-account-id <sa-id>

# Статический ключ доступа (аналог AWS access/secret key) - выводится
# один раз, secret нигде кроме секрета CI/переменной окружения не
# хранится
yc iam access-key create --service-account-id <sa-id>

# Сам bucket - версионирование включено, чтобы можно было
# восстановить предыдущую версию tfstate при повреждении/ошибочном apply
yc storage bucket create --name future20-terraform-state \
  --default-storage-class standard
yc storage bucket update --name future20-terraform-state \
  --versioning versioning-enabled
```

Отдельно - авторизованный ключ для самого провайдера `yandex`
(доступ к compute/vpc, тому сервисному аккаунту, что и в Task1). В CI
используется он, а не `yc_token`: IAM-токен живет ~12ч и для
автоматического пайплайна не годится, а ключ не истекает - провайдер
сам обменивает его на свежий IAM-токен при каждом запуске.

```bash
yc iam key create --service-account-id <compute-sa-id> \
  --output authorized_key.json
```

Содержимое `authorized_key.json` целиком (это JSON, не одна строка)
идет в секрет `YC_SA_KEY_JSON`. Сам файл нигде в репозитории не
хранится (`**/sa-key.json` в `.gitignore`) - в CI он пишется на диск
раннера отдельным шагом и удаляется в конце job.

### Проверка backend локально

```bash
cd Task2Advanced/infra
AWS_ACCESS_KEY_ID=<access-key> AWS_SECRET_ACCESS_KEY=<secret-key> \
  terraform init -input=false
AWS_ACCESS_KEY_ID=<access-key> AWS_SECRET_ACCESS_KEY=<secret-key> \
  terraform plan -var-file=terraform.tfvars
```

Backend инициализируется и подтверждает подключение
("Successfully configured the backend \"s3\"!"), реально обращаясь к
Yandex Object Storage. Дальнейший `plan` для `subnet_id` (все еще
плейсхолдер, см. README Task1Advanced) не пройдет без реального
идентификатора подсети - это ожидаемо, backend и провайдер облака
проверяются независимо друг от друга.

## Пайплайн CI/CD (.github/workflows/terraform.yml)

Пайплайн состоит из двух job:

**plan** (запускается на каждый push в main и на каждый pull request):

1. `actions/checkout` - получение кода.
2. `hashicorp/setup-terraform` - установка Terraform фиксированной версии.
3. `terraform init` - подключение к удаленному backend (Yandex Object
   Storage, endpoint зашит в `backend.tf`), креды доступа - из
   переменных окружения.
4. `terraform fmt -check -recursive` - проверка стиля кода.
5. `terraform validate` - проверка синтаксиса и внутренней
   согласованности конфигурации.
6. `terraform plan -var-file=terraform.tfvars -out=tfplan` - построение
   плана изменений.
7. Плана выгружается как artifact пайплайна (`actions/upload-artifact`).

**apply** (только push в main, только после успешного plan):

1. Job привязан к GitHub Environment `production`, для которого в
   Settings -> Environments настраивается обязательный Required
   reviewer - без подтверждения человеком job не стартует. Это и есть
   механизм "apply по кнопке/с флагом approval" из задания.
2. `terraform init` с тем же backend.
3. Скачивается ровно тот artifact плана, что был построен и
   заскачен на шаге `plan`.
4. `terraform apply tfplan` - применяется именно проверенный план.

### Вопросы безопасности и изоляции

- Секреты (`TF_STATE_ACCESS_KEY`, `TF_STATE_SECRET_KEY`,
  `YC_SA_KEY_JSON`, `YC_CLOUD_ID`, `YC_FOLDER_ID`) хранятся в GitHub
  Encrypted Secrets, привязанных к Environment `production`, а не в
  коде и не в обычных repository secrets, доступных любому workflow.
- В CI используется не IAM-токен (`yc_token`, живет ~12ч и для
  автоматического пайплайна не годится), а авторизованный ключ
  сервисного аккаунта (`YC_SA_KEY_JSON` -> `yc_service_account_key_file`)
  - он не истекает, а провайдер сам обновляет IAM-токен на каждый
    запуск. Ключ пишется на диск раннера отдельным шагом и удаляется
    в конце job (`if: always()`), в репозиторий не попадает
    (`**/sa-key.json` в `.gitignore`).
- Креды хранилища состояния и креды облачного провайдера разделены -
  разный blast radius при компрометации.
- Job `apply` не пересчитывает план заново, а использует artifact,
  подготовленный на шаге `plan`.
- `*.tfvars` в репозитории содержит только несекретные значения;
  секретные переменные передаются исключительно через `TF_VAR_*`
  окружения, полученные из GitHub Secrets, и никогда не попадают в
  файлы репозитория и в логи (Actions маскирует значения секретов
  в выводе).
- Bucket состояния версионируется
  (`yc storage bucket update --versioning versioning-enabled`), что
  позволяет восстановить предыдущую версию `tfstate` при повреждении
  или ошибочном apply.
- Endpoint Yandex Object Storage всегда HTTPS, ключ доступа выдан
  сервисному аккаунту с ролью `storage.editor`, ограниченной только
  этим bucket'ом - не правами на весь каталог.