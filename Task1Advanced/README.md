# Task1Advanced. Модульная инфраструктура для нескольких сред

Переиспользуемый Terraform-модуль для развертывания виртуальной машины
в Yandex Cloud и три готовых окружения (dev, stage, prod), использующих
этот модуль с разными наборами параметров.

## Структура

```text
Task1Advanced/
  modules/
    vm/
      main.tf        - ресурсы ВМ и подключаемого диска
      variables.tf    - входные параметры модуля
      outputs.tf       - выходные значения модуля
  envs/
    dev/
      main.tf          - вызов модуля vm с провайдером
      variables.tf      - объявление переменных окружения
      outputs.tf         - проброс выходов модуля
      dev.tfvars          - значения переменных для dev
    stage/               - аналогичный набор файлов для stage
    prod/                - аналогичный набор файлов для prod
```

## Модуль vm (modules/vm)

Модуль создает одну виртуальную машину `yandex_compute_instance` и
подключаемый диск `yandex_compute_disk`. Внутри модуля нет ни одного
захардкоженного значения окружения - все параметры приходят через
переменные, поэтому модуль одинаково пригоден для dev, stage и prod.

### Входные параметры

| Переменная | Тип | Обязательный | Назначение |
|---|---|---|---|
| vm_name | string | да | Имя виртуальной машины |
| zone | string | да | Зона доступности |
| platform_id | string | нет (standard-v3) | Поколение платформы |
| cores | number | да | Количество vCPU ядер |
| core_fraction | number | нет (100) | Гарантированная доля vCPU |
| memory_gb | number | да | Объем RAM в гигабайтах |
| boot_disk_image_id | string | да | Образ ОС для загрузочного диска |
| boot_disk_size_gb | number | нет (20) | Размер загрузочного диска |
| boot_disk_type | string | нет (network-ssd) | Тип загрузочного диска |
| data_disk_size_gb | number | да | Размер подключаемого диска |
| data_disk_type | string | нет (network-ssd) | Тип подключаемого диска |
| subnet_id | string | да | Идентификатор подсети |
| security_group_ids | list(string) | нет ([]) | Группы безопасности сетевого интерфейса ВМ |
| assign_public_ip | bool | нет (false) | Назначать ли публичный IP |
| ssh_user | string | нет (ubuntu) | Пользователь ОС для SSH-ключа |
| ssh_public_key | string | да | Публичный SSH-ключ |
| labels | map(string) | нет ({}) | Метки ресурсов |

### Выходные значения

| Output | Описание |
|---|---|
| vm_id | Идентификатор ВМ |
| vm_name | Имя ВМ |
| vm_internal_ip | Внутренний IP-адрес |
| vm_external_ip | Внешний (NAT) IP-адрес, если назначен |
| data_disk_id | Идентификатор подключаемого диска |
| data_disk_name | Имя подключаемого диска |

## Окружения (envs)

Каждое окружение - отдельный корневой модуль Terraform, который
подключает `modules/vm` через относительный путь `../../modules/vm`
и задает провайдера `yandex`. Значения переменных вынесены в отдельный
файл `<env>.tfvars`, поэтому один и тот же код модуля переиспользуется
для трех разных конфигураций:

| Окружение | cores | memory_gb | data_disk_size_gb | assign_public_ip |
|---|---|---|---|---|
| dev | 2 | 4 | 20 | true |
| stage | 4 | 8 | 50 | false |
| prod | 8 | 16 | 100 | false |

Публичный IP в dev включен для удобства отладки, в stage и prod
доступ предполагается только через внутреннюю сеть или бастион,
поэтому NAT отключен.

## Как запустить

Перед запуском необходимо:

1. Иметь аккаунт Yandex Cloud с активным биллингом и созданным облаком/каталогом.
2. Экспортировать переменные окружения аутентификации провайдера
   (`YC_TOKEN` или `YC_SERVICE_ACCOUNT_KEY_FILE`, `YC_CLOUD_ID`, `YC_FOLDER_ID`)
   и выдать используемому сервис-аккаунту/пользователю права на
   каталог (минимум `compute.editor` + `vpc.user`) - без этого `apply`
   упадет с `PermissionDenied` уже на попытке создать диск.
3. Заменить плейсхолдеры `subnet_id` и `ssh_public_key` в `*.tfvars`
   на реальные идентификаторы/ключ из своего облака. `boot_disk_image_id`
   уже указывает на реальный публичный образ (`ubuntu-22-04-lts`,
   id одинаков для всех аккаунтов в регионе), но стоит свериться с
   актуальным `yc compute image list --folder-id standard-images`,
   так как публичные образы периодически обновляются/устаревают.
4. Заполнить `security_group_ids` реальным ID группы безопасности
   (по умолчанию - `default security group` вашей сети,
   `yc vpc security-group list`). Без явной привязки хотя бы одной
   группы сетевой интерфейс ВМ создается без правил доступа.
5. Сгенерировать SSH-ключ (например `ssh-keygen -t ed25519 -f ~/.ssh/future20_dev`)
   и подставить содержимое `~/.ssh/future20_dev.pub` в переменную
   `ssh_public_key` соответствующего `*.tfvars`.

Для каждого окружения выполняется одинаковый набор команд, отличается
только `-var-file`. Пример для dev:

```bash
cd Task1Advanced/envs/dev
terraform init
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

Для stage и prod - аналогично, из соответствующих директорий:

```bash
cd Task1Advanced/envs/stage
terraform init
terraform plan -var-file=stage.tfvars
terraform apply -var-file=stage.tfvars
```

```bash
cd Task1Advanced/envs/prod
terraform init
terraform plan -var-file=prod.tfvars
terraform apply -var-file=prod.tfvars
```

## Расширение на новые окружения

Чтобы добавить еще одно окружение, достаточно создать новую директорию
в `envs/`, скопировать в нее `main.tf`, `variables.tf`, `outputs.tf` и
создать собственный `*.tfvars` с нужными значениями - изменения в
модуле `modules/vm` не требуются.
